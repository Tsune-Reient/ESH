-- Detailed mode: the hover panel with dictionaries, phonetics, pronunciation and saved words.
-- Loaded by main.lua the first time Detailed mode is used (see `need` there).
local shared = ...
local runtime = shared.state
shared.need("ui") -- the panel is drawn in the look of the menu
local feature, sys, options, mp, curl_failure, utils = shared.feature, shared.sys, shared.options, shared.mp, shared.curl_failure, shared.utils
local url_text, needs_helper, trim, probe_bounds, hover_overlay, languages = shared.url_text, shared.needs_helper, shared.trim, shared.probe_bounds, shared.hover_overlay, shared.languages
local base_language, show_hover, cache_key, translate, remember, clear_hover = shared.base_language, shared.show_hover, shared.cache_key, shared.translate, shared.remember, shared.clear_hover
local current, word_at_mouse, report, expand_url, service_for = shared.current, shared.word_at_mouse, shared.report, shared.expand_url, shared.service_for

-- Text helpers -------------------------------------------------------------------------------

function feature.utf8_char(code)
    if code < 0x80 then return string.char(code) end
    if code < 0x800 then return string.char(0xC0 + math.floor(code / 64), 0x80 + code % 64) end
    if code < 0x10000 then
        return string.char(0xE0 + math.floor(code / 4096), 0x80 + math.floor(code / 64) % 64, 0x80 + code % 64)
    end
    return string.char(0xF0 + math.floor(code / 262144), 0x80 + math.floor(code / 4096) % 64,
        0x80 + math.floor(code / 64) % 64, 0x80 + code % 64)
end

feature.entities = {amp = "&", lt = "<", gt = ">", quot = '"', apos = "'", nbsp = " ", ndash = "–", mdash = "—",
    hellip = "…", rsquo = "’", lsquo = "‘", ldquo = "“", rdquo = "”", laquo = "«", raquo = "»"}

function feature.decode_entities(text)
    return (text:gsub("&(#?%w+);", function(name)
        if name:sub(1, 1) == "#" then
            local hex = name:sub(2, 2):lower() == "x"
            local code = tonumber(name:sub(hex and 3 or 2), hex and 16 or 10)
            if code and code > 0 and code < 0x110000 then return feature.utf8_char(code) end
            return nil
        end
        return feature.entities[name] -- nil leaves the text as it was
    end))
end

-- HTML (or Google's light markup) -> runs {t = text, s = style, b = bold, i = italic}. Only <b>/<strong> and
-- <i>/<em> are kept, every other tag is dropped. `word`, if given, is shown bold wherever it occurs.
function feature.html_runs(html, style, word)
    local runs, bold, italic = {}, false, false
    html = tostring(html or ""):gsub("<br%s*/?>", " "):gsub("<!%-%-.-%-%->", "")
    for _, block in ipairs({"div", "p", "li", "dt", "dd"}) do -- the words of two blocks are not one word
        html = html:gsub("</?" .. block .. "%f[%s>][^>]*>", " ")
    end
    local function add(text)
        text = feature.decode_entities(text):gsub("%s+", " ")
        if text == "" then return end
        local last = runs[#runs]
        if last and last.s == style and (last.b or false) == bold and (last.i or false) == italic then
            last.t = last.t .. text
        else
            runs[#runs + 1] = {t = text, s = style, b = bold or nil, i = italic or nil}
        end
    end
    local position = 1
    while true do
        local first, last, closing, name = html:find("<(/?)(%a[%w]*)[^>]*>", position)
        if not first then add(html:sub(position)); break end
        add(html:sub(position, first - 1))
        name = name:lower()
        if name == "b" or name == "strong" then bold = closing == ""
        elseif name == "i" or name == "em" then italic = closing == "" end
        position = last + 1
    end
    if runs[1] then runs[1].t = runs[1].t:gsub("^ ", "") end
    if runs[#runs] then runs[#runs].t = runs[#runs].t:gsub(" $", "") end
    if runs[1] and runs[1].t == "" then table.remove(runs, 1) end
    if runs[#runs] and runs[#runs].t == "" then runs[#runs] = nil end
    if word and word ~= "" then runs = feature.emphasize(runs, word) end
    return runs
end

-- Splits the runs so that every whole-word occurrence of `word` (any case, ASCII-folded) is bold.
function feature.emphasize(runs, word)
    local needle, out = word:lower(), {}
    for _, run in ipairs(runs) do
        -- (`search` moves past every find, `emitted` only past what is copied out: a find inside a longer word
        -- must not drop the text before it)
        local text, lower, search, emitted = run.t, run.t:lower(), 1, 1
        while true do
            local first, last = lower:find(needle, search, true)
            if not first then break end
            local before, after = text:sub(first - 1, first - 1), text:sub(last + 1, last + 1)
            if not ((before ~= "" and before:find("[%w\128-\255]")) or (after ~= "" and after:find("[%w\128-\255]"))) then
                if first > emitted then out[#out + 1] = {t = text:sub(emitted, first - 1), s = run.s, b = run.b, i = run.i} end
                out[#out + 1] = {t = text:sub(first, last), s = run.s, b = true, i = run.i}
                emitted = last + 1
            end
            search = last + 1
        end
        if emitted <= #text then out[#out + 1] = {t = text:sub(emitted), s = run.s, b = run.b, i = run.i} end
    end
    return out
end


-- The strings of a JSON array (a hole, which JSON's null leaves, ends the walk: only used on lists).
function feature.strings(list, count)
    local out = {}
    if type(list) ~= "table" then return out end
    for _, value in ipairs(list) do
        if type(value) == "string" and value ~= "" then out[#out + 1] = value end
        if count and #out >= count then break end
    end
    return out
end

-- A paragraph of the panel: runs, an optional lead ("1."), an indent (in letter heights), a rule above it
-- (section title), and `ex` for example sentences (hidden when "Show examples" is off).
function feature.para(runs, lead, indent, flags)
    local paragraph = {runs = runs, lead = lead, indent = indent}
    for key, value in pairs(flags or {}) do paragraph[key] = value end
    return paragraph
end

-- HTTP ---------------------------------------------------------------------------------------

feature.user_agent = "Mozilla/5.0 (compatible; ESH for mpv)"

-- GET `url` with curl; callback(body, error_message, http_status) is called once. Returns the id of the
-- async command (mp.abort_async_command stops it).
function feature.http_get(url, callback)
    local args = {"curl", "--disable", "--silent", "--show-error", "--location", "--max-redirs", "3",
        "--connect-timeout", "5", "--max-time", "12", "--proto", "=http,https",
        "--header", "User-Agent: " .. feature.user_agent, "--header", "Accept: application/json, */*",
        "--write-out", sys.windows and "\\n%{http_code}" or "\n%{http_code}"}
    if options.curl_ssl_no_revoke then table.insert(args, 3, "--ssl-no-revoke") end
    args[#args + 1] = "--url"; args[#args + 1] = url
    return mp.command_native_async({name = "subprocess", playback_only = true, capture_stdout = true,
        capture_stderr = true, args = args}, function(success, result)
        if not success or not result then callback(nil, "curl could not complete the request"); return end
        if result.status ~= 0 then callback(nil, curl_failure(result)); return end
        local body, status = (result.stdout or ""):match("^(.*)\n(%d%d%d)$")
        callback(body or "", nil, tonumber(status))
    end)
end

-- Google writes a few languages differently from the codes used here.
feature.google_codes = {["pt-br"] = "pt", zh = "zh-CN", he = "iw"}
function feature.google_code(code)
    code = (code or ""):lower()
    return feature.google_codes[code] or code
end

-- Sources -------------------------------------------------------------------------------------
-- A source is {id, title, option (the setting that switches it), need_lang (needs the language of the word),
-- applies(ctx), url(ctx), parse(body, ctx) -> {meta = {...}, paras = {...}} | nil, problem}. `ctx` has the
-- word (`text`), the languages (`from` may be nil while unknown, `to`) and the base code `lang` of `from`.

feature.sources = {}

-- Google's dictionary view of a word: translations by part of speech, definitions, synonyms, examples.
-- It is not an official service (no key, no promises): it limits requests per connection and may change.
-- Two of Google's own endpoints are used, whichever answers: the one translate.google.com's pages use (answers
-- in arrays) and the one Google's dictionary browser extension uses (answers as named fields, dj=1). When one
-- says "too many requests" it is left alone for a while (see detail_fetch) and the other is asked.

-- The paragraphs of an answer, from one shape whichever format it came in:
-- groups {{pos, entries = {{word, back = {...}, score}}}}, definitions {{pos, items = {{text, example}}}},
-- synonyms {{pos, words = {...}}}, examples {html...}.
function feature.google_paras(ctx, groups, definitions, synonyms, examples)
    local paras = {}
    for _, group in ipairs(feature.limited(groups, 5)) do
        if #group.entries > 0 then
            if group.pos ~= "" then paras[#paras + 1] = feature.para({{t = group.pos, s = "pos"}}) end
            for index, entry in ipairs(feature.limited(group.entries, 6)) do
                local runs = {{t = entry.word, s = (entry.score and entry.score < 0.05) and "text" or "word"}}
                if #entry.back > 0 then runs[2] = {t = " — " .. table.concat(entry.back, ", "), s = "dim"} end
                paras[#paras + 1] = feature.para(runs, index .. ".", 0.2)
            end
        end
    end
    if #definitions > 0 then
        paras[#paras + 1] = feature.para({{t = "Definitions", s = "sub"}})
        for _, group in ipairs(feature.limited(definitions, 4)) do
            if group.pos ~= "" then paras[#paras + 1] = feature.para({{t = group.pos, s = "pos"}}) end
            for index, definition in ipairs(feature.limited(group.items, 3)) do
                paras[#paras + 1] = feature.para(feature.html_runs(definition.text, "text"), index .. ".", 0.2)
                if index <= 2 and definition.example and definition.example ~= "" then
                    paras[#paras + 1] = feature.para(feature.html_runs(definition.example, "example", ctx.text), nil, 1.2, {ex = true})
                end
            end
        end
    end
    local lines = {}
    for _, group in ipairs(feature.limited(synonyms, 4)) do
        if #group.words > 0 then
            lines[#lines + 1] = feature.para({{t = group.pos .. "  ", s = "pos"}, {t = table.concat(feature.limited(group.words, 8), ", "), s = "text"}})
        end
    end
    if #lines > 0 then
        paras[#paras + 1] = feature.para({{t = "Synonyms", s = "sub"}})
        for _, line in ipairs(lines) do paras[#paras + 1] = line end
    end
    for index, example in ipairs(feature.limited(examples, 3)) do
        if index == 1 then paras[#paras + 1] = feature.para({{t = "Examples", s = "sub"}}, nil, nil, {ex = true}) end
        paras[#paras + 1] = feature.para(feature.html_runs(example, "example"), "•", 0.2, {ex = true})
    end
    return paras
end

-- The answer of translate_a/single?client=gtx: arrays. [1] sentences ({translation, original ...} and, last,
-- {nil, nil, transliteration of the translation, of the word}), [2] translations by part of speech,
-- [3] the language of the word, [12] synonyms, [13] definitions, [14] examples.
function feature.parse_google_array(body, ctx)
    local data = utils.parse_json(body)
    if type(data) ~= "table" then return nil, "unexpected answer" end
    local meta, groups, definitions, synonyms, examples = {}, {}, {}, {}, {}
    if type(data[1]) == "table" then
        local translation = {}
        for _, row in ipairs(data[1]) do
            if type(row) == "table" then
                if type(row[1]) == "string" then translation[#translation + 1] = row[1] end
                if type(row[3]) == "string" and row[3] ~= "" then meta.translit = row[3] end
                if type(row[4]) == "string" and row[4] ~= "" then meta.source_translit = row[4] end
            end
        end
        meta.translation = table.concat(translation)
    end
    if type(data[3]) == "string" then meta.lang = data[3] end
    if type(data[2]) == "table" then
        for index, group in ipairs(feature.limited(data[2], 5)) do
            if type(group) == "table" then
                local entries = {}
                for _, entry in ipairs(type(group[3]) == "table" and group[3] or {}) do
                    if type(entry) == "table" and type(entry[1]) == "string" then
                        entries[#entries + 1] = {word = entry[1], back = feature.strings(entry[2], 4), score = tonumber(entry[4])}
                    end
                end
                groups[#groups + 1] = {pos = type(group[1]) == "string" and group[1] or "", entries = entries}
                if index == 1 and type(group[4]) == "string" and group[4]:lower() ~= ctx.text:lower() then meta.base = group[4] end
            end
        end
    end
    if type(data[13]) == "table" then
        for _, group in ipairs(feature.limited(data[13], 4)) do
            if type(group) == "table" and type(group[2]) == "table" then
                local items = {}
                for _, definition in ipairs(feature.limited(group[2], 3)) do
                    if type(definition) == "table" and type(definition[1]) == "string" then
                        items[#items + 1] = {text = definition[1], example = type(definition[3]) == "string" and definition[3] or nil}
                    end
                end
                if #items > 0 then definitions[#definitions + 1] = {pos = type(group[1]) == "string" and group[1] or "", items = items} end
            end
        end
    end
    if type(data[12]) == "table" then
        for _, group in ipairs(feature.limited(data[12], 4)) do
            local words = {}
            if type(group) == "table" and type(group[2]) == "table" then
                for _, set in ipairs(group[2]) do
                    if type(set) == "table" then for _, word in ipairs(feature.strings(set[1], 8)) do words[#words + 1] = word end end
                end
            end
            synonyms[#synonyms + 1] = {pos = type(group) == "table" and type(group[1]) == "string" and group[1] or "", words = words}
        end
    end
    if type(data[14]) == "table" and type(data[14][1]) == "table" then
        for _, example in ipairs(data[14][1]) do
            if type(example) == "table" and type(example[1]) == "string" then examples[#examples + 1] = example[1] end
        end
    end
    return {meta = meta, paras = feature.google_paras(ctx, groups, definitions, synonyms, examples)}
end

-- The answer of the extension endpoint (dj=1): {sentences = {{trans, orig, translit, src_translit}},
-- dict = {{pos, base_form, entry = {{word, reverse_translation, score}}}}, src, definitions = {{pos,
-- entry = {{gloss, example}}}}, synonyms = {{pos, entry = {{synonym = {...}}}}}, examples = {example = {{text}}}}.
function feature.parse_google_object(body, ctx)
    local data = utils.parse_json(body)
    if type(data) ~= "table" or type(data.sentences) ~= "table" then return nil, "unexpected answer" end
    local meta, groups, definitions, synonyms, examples = {}, {}, {}, {}, {}
    local translation = {}
    for _, row in ipairs(data.sentences) do
        if type(row) == "table" then
            if type(row.trans) == "string" then translation[#translation + 1] = row.trans end
            if type(row.translit) == "string" and row.translit ~= "" then meta.translit = row.translit end
            if type(row.src_translit) == "string" and row.src_translit ~= "" then meta.source_translit = row.src_translit end
        end
    end
    meta.translation = table.concat(translation)
    if type(data.src) == "string" then meta.lang = data.src end
    for index, group in ipairs(feature.limited(type(data.dict) == "table" and data.dict or {}, 5)) do
        if type(group) == "table" then
            local entries = {}
            for _, entry in ipairs(type(group.entry) == "table" and group.entry or {}) do
                if type(entry) == "table" and type(entry.word) == "string" then
                    entries[#entries + 1] = {word = entry.word, back = feature.strings(entry.reverse_translation, 4), score = tonumber(entry.score)}
                end
            end
            groups[#groups + 1] = {pos = type(group.pos) == "string" and group.pos or "", entries = entries}
            if index == 1 and type(group.base_form) == "string" and group.base_form:lower() ~= ctx.text:lower() then meta.base = group.base_form end
        end
    end
    for _, group in ipairs(feature.limited(type(data.definitions) == "table" and data.definitions or {}, 4)) do
        if type(group) == "table" and type(group.entry) == "table" then
            local items = {}
            for _, entry in ipairs(feature.limited(group.entry, 3)) do
                if type(entry) == "table" and type(entry.gloss) == "string" then
                    items[#items + 1] = {text = entry.gloss, example = type(entry.example) == "string" and entry.example or nil}
                end
            end
            if #items > 0 then definitions[#definitions + 1] = {pos = type(group.pos) == "string" and group.pos or "", items = items} end
        end
    end
    for _, group in ipairs(feature.limited(type(data.synonyms) == "table" and data.synonyms or {}, 4)) do
        local words = {}
        if type(group) == "table" and type(group.entry) == "table" then
            for _, entry in ipairs(group.entry) do
                if type(entry) == "table" then for _, word in ipairs(feature.strings(entry.synonym, 8)) do words[#words + 1] = word end end
            end
        end
        synonyms[#synonyms + 1] = {pos = type(group) == "table" and type(group.pos) == "string" and group.pos or "", words = words}
    end
    if type(data.examples) == "table" and type(data.examples.example) == "table" then
        for _, example in ipairs(data.examples.example) do
            if type(example) == "table" and type(example.text) == "string" then examples[#examples + 1] = example.text end
        end
    end
    return {meta = meta, paras = feature.google_paras(ctx, groups, definitions, synonyms, examples)}
end

function feature.google_url(base, ctx, named)
    return base .. "&sl=" .. (ctx.from and feature.google_code(ctx.from) or "auto") .. "&tl=" .. feature.google_code(ctx.to)
        .. "&hl=" .. feature.google_code(ctx.to) .. "&dt=t&dt=bd&dt=md&dt=rm&dt=ss&dt=ex&ie=UTF-8&oe=UTF-8"
        .. (named and "&dj=1" or "") .. "&q=" .. url_text(ctx.text)
end

-- `interval`: the least time between two requests to the same endpoint, in seconds.
feature.sources[1] = {
    id = "google", title = "Google dictionary", option = "detail_google", interval = 0.5,
    endpoints = {
        {name = "web", parse = feature.parse_google_array,
         url = function(ctx) return feature.google_url("https://translate.googleapis.com/translate_a/single?client=gtx", ctx, false) end},
        {name = "extension", parse = feature.parse_google_object,
         url = function(ctx) return feature.google_url("https://clients5.google.com/translate_a/single?client=dict-chrome-ex", ctx, true) end},
    },
}

-- English definitions, phonetics and a recording (dictionaryapi.dev, no key). English words only.
feature.sources[2] = {
    id = "freedict", title = "English dictionary", option = "detail_freedict", need_lang = true, interval = 0.7,
    applies = function(ctx) return ctx.lang == "en" end,
    url = function(ctx) return "https://api.dictionaryapi.dev/api/v2/entries/en/" .. url_text(ctx.text:lower()) end,
    parse = function(body, ctx)
        local data = utils.parse_json(body)
        if type(data) ~= "table" then return nil, "unexpected answer" end
        if data[1] == nil then return {meta = {}, paras = {}} end -- {"title": "No Definitions Found"}
        local meta, paras = {}, {}
        for _, entry in ipairs(feature.limited(data, 2)) do
            if type(entry) == "table" then
                if not meta.ipa then
                    meta.ipa = type(entry.phonetic) == "string" and entry.phonetic ~= "" and entry.phonetic or nil
                end
                for _, phonetic in ipairs(type(entry.phonetics) == "table" and entry.phonetics or {}) do
                    if type(phonetic) == "table" then
                        if not meta.ipa and type(phonetic.text) == "string" and phonetic.text ~= "" then meta.ipa = phonetic.text end
                        local audio = type(phonetic.audio) == "string" and phonetic.audio or ""
                        if not meta.audio and audio ~= "" then
                            if audio:sub(1, 2) == "//" then audio = "https:" .. audio end
                            if audio:find("^https?://") then meta.audio = audio end
                        end
                    end
                end
                for _, meaning in ipairs(feature.limited(type(entry.meanings) == "table" and entry.meanings or {}, 4)) do
                    if type(meaning) == "table" then
                        if type(meaning.partOfSpeech) == "string" then paras[#paras + 1] = feature.para({{t = meaning.partOfSpeech, s = "pos"}}) end
                        for index, definition in ipairs(feature.limited(type(meaning.definitions) == "table" and meaning.definitions or {}, 3)) do
                            if type(definition) == "table" and type(definition.definition) == "string" then
                                paras[#paras + 1] = feature.para(feature.html_runs(definition.definition, "text"), index .. ".", 0.2)
                                if index <= 2 and type(definition.example) == "string" and definition.example ~= "" then
                                    paras[#paras + 1] = feature.para(feature.html_runs(definition.example, "example", ctx.text), nil, 1.2, {ex = true})
                                end
                            end
                        end
                        local synonyms = feature.strings(meaning.synonyms, 6)
                        if #synonyms > 0 then
                            paras[#paras + 1] = feature.para({{t = "syn  ", s = "dim"}, {t = table.concat(synonyms, ", "), s = "dim"}}, nil, 0.2)
                        end
                    end
                end
            end
        end
        return {meta = meta, paras = paras}
    end,
}

-- Definitions for words of every other language (English Wiktionary, no key). Written in English.
feature.sources[3] = {
    id = "wiktionary", title = "Wiktionary", option = "detail_wiktionary", need_lang = true, retry_lower = true,
    applies = function(ctx) return ctx.lang ~= nil and (ctx.lang ~= "en" or not feature.option_on("detail_freedict")) end,
    url = function(ctx) return "https://en.wiktionary.org/api/rest_v1/page/definition/" .. url_text(ctx.word_form or ctx.text) end,
    parse = function(body, ctx)
        local data = utils.parse_json(body)
        if type(data) ~= "table" then return nil, "unexpected answer" end
        local entries = data[ctx.lang] or data[(ctx.lang or ""):upper()]
        if type(entries) ~= "table" then return {meta = {}, paras = {}} end -- not found, or not in this language
        local paras = {}
        for _, entry in ipairs(feature.limited(entries, 4)) do
            if type(entry) == "table" and type(entry.definitions) == "table" then
                if type(entry.partOfSpeech) == "string" then paras[#paras + 1] = feature.para({{t = entry.partOfSpeech:lower(), s = "pos"}}) end
                for index, definition in ipairs(feature.limited(entry.definitions, 4)) do
                    if type(definition) == "table" and type(definition.definition) == "string" then
                        local runs = feature.html_runs(definition.definition, "text")
                        if #runs > 0 then
                            paras[#paras + 1] = feature.para(runs, index .. ".", 0.2)
                            local example = type(definition.parsedExamples) == "table" and type(definition.parsedExamples[1]) == "table"
                                and definition.parsedExamples[1].example
                                or (type(definition.examples) == "table" and definition.examples[1])
                            if index <= 2 and type(example) == "string" and example ~= "" then
                                paras[#paras + 1] = feature.para(feature.html_runs(example, "example"), nil, 1.2, {ex = true})
                            end
                        end
                    end
                end
            end
        end
        return {meta = {}, paras = paras}
    end,
}

function feature.option_on(name) return options[name] == true end

-- Cache ---------------------------------------------------------------------------------------
-- The processed result of every source and word is kept: in memory while mpv runs and, with "Remember
-- looked-up words" on, in a file (mpv's cache folder), so a word seen before shows at once and costs no
-- request, even in another session. Only successful answers are kept. The file holds at most
-- feature.cache_limit entries; the least recently used are dropped.

feature.cache_limit = 1500
feature.cache_version = 2
feature.dcache = nil -- key -> {t = last use, r = result}; loaded from the file on first use

function feature.cache_path()
    if feature.cache_file == nil then
        local directory = sys.expand_path("~~cache/") or sys.expand_path("~~/") or sys.temporary_root()
        feature.cache_file = utils.join_path(directory, "esh_cache.json")
        -- a path that needs the PowerShell helper (non-ASCII, Windows) can only be written in small pieces
        if needs_helper(feature.cache_file) then
            feature.cache_file = utils.join_path(sys.temporary_root(), "esh_cache.json")
        end
    end
    return feature.cache_file
end

function feature.cache_load()
    if feature.dcache then return end
    feature.dcache, feature.dcache_count = {}, 0
    if not options.detail_cache then return end
    -- the folder is made now, while mpv plays: at shutdown it may no longer start programs
    sys.make_dir((feature.cache_path():gsub("[/\\][^/\\]*$", "")))
    local content = sys.read_file(feature.cache_path())
    local data = content and utils.parse_json(content)
    -- (version 2: entries of version 1 may hold examples cut short by an old feature.emphasize)
    if type(data) == "table" and data.version == feature.cache_version and type(data.entries) == "table" then
        for key, item in pairs(data.entries) do
            if type(item) == "table" and type(item.r) == "table" then
                feature.dcache[key] = {t = tonumber(item.t) or 0, r = item.r}
                feature.dcache_count = feature.dcache_count + 1
            end
        end
    end
end

function feature.cache_get(key)
    feature.cache_load()
    local item = feature.dcache[key]
    if not item then return nil end
    item.t = os.time()
    return item.r
end

function feature.cache_put(key, result)
    feature.cache_load()
    if not feature.dcache[key] then feature.dcache_count = feature.dcache_count + 1 end
    feature.dcache[key] = {t = os.time(), r = result}
    if feature.dcache_count > feature.cache_limit then
        local list = {}
        for name, item in pairs(feature.dcache) do list[#list + 1] = {name, item.t} end
        table.sort(list, function(a, b) return a[2] < b[2] end)
        for index = 1, math.floor(feature.cache_limit / 4) do -- the oldest quarter
            feature.dcache[list[index][1]] = nil
            feature.dcache_count = feature.dcache_count - 1
        end
    end
    if options.detail_cache and not feature.cache_timer then
        -- one write for a burst of new words
        feature.cache_timer = mp.add_timeout(20, function() feature.cache_timer = nil; feature.cache_save() end)
    end
end

function feature.cache_save()
    if feature.cache_timer then feature.cache_timer:kill(); feature.cache_timer = nil end
    if not options.detail_cache or not feature.dcache or feature.dcache_count == 0 then return end
    local ok, err = sys.write_file(feature.cache_path(), utils.format_json({version = feature.cache_version, entries = feature.dcache}))
    if not ok then mp.msg.warn("Could not save the word cache: " .. tostring(err)) end
end

-- Offline dictionary --------------------------------------------------------------------------
-- A text file, one entry per line: word, a tab, the entry (\n inside it is a line break; <tags> are removed).
-- Words are matched without regard to case. The file is read once, in slices of a few milliseconds, into
-- an index of byte offsets (not the text), so even a big dictionary does not hold mpv up or fill memory;
-- the lookups then read just one line.

feature.offline = {path = nil, state = "idle", index = {}, loaded = 0, size = 0, waiting = {}}

function feature.offline_reset()
    local offline = feature.offline
    if offline.timer then offline.timer:kill() end
    if offline.handle then offline.handle:close() end
    feature.offline = {path = nil, state = "idle", index = {}, loaded = 0, size = 0, waiting = {}}
end

-- Starts reading the index. Returns false and a message when the file cannot be used.
function feature.offline_start()
    local offline = feature.offline
    local setting = trim(options.detail_offline_file)
    if setting == "" then return false, "no file chosen (Advanced > Detailed mode > Offline dictionary file)" end
    local path = sys.expand_path(setting) or setting
    if offline.path == path and offline.state ~= "idle" then return offline.state ~= "error", offline.problem end
    feature.offline_reset()
    offline = feature.offline
    offline.path = path
    local handle, err = io.open(path, "rb")
    if not handle then
        offline.state, offline.problem = "error", "cannot open " .. setting .. " (" .. tostring(err) .. ")"
        return false, offline.problem
    end
    offline.handle, offline.state = handle, "loading"
    offline.size = handle:seek("end") or 0
    handle:seek("set", 0)
    local tail, position = "", 0 -- the unfinished last line of the slice, and where the slice starts
    local function slice()
        offline.timer = nil
        local chunk = handle:read(2097152)
        if not chunk and tail ~= "" then chunk = "\n" end -- (a last line without a line break is indexed too)
        if not chunk then
            handle:close(); offline.handle, offline.state = nil, "ready"
            local waiting = offline.waiting; offline.waiting = {}
            for _, callback in ipairs(waiting) do callback() end
            return
        end
        local text = tail .. chunk
        local base = position - #tail
        local last = 1
        for start, line_end in text:gmatch("()[^\n]*()\n") do
            local tab = text:find("\t", start, true)
            if tab and tab < line_end then
                local key = text:sub(start, tab - 1):lower():gsub("^%s+", ""):gsub("%s+$", "")
                if key ~= "" then
                    local known = offline.index[key]
                    if known == nil then offline.index[key] = base + start - 1
                    elseif type(known) == "table" then known[#known + 1] = base + start - 1
                    else offline.index[key] = {known, base + start - 1} end
                end
            end
            last = line_end + 1
        end
        tail = text:sub(last)
        position = position + #chunk
        offline.loaded = position
        offline.timer = mp.add_timeout(0.01, slice)
    end
    offline.timer = mp.add_timeout(0, slice)
    return true
end

-- Calls callback(text) with the entry (or nil when there is none) once the index is ready.
function feature.offline_lookup(word, callback)
    local ok, problem = feature.offline_start()
    if not ok then callback(nil, problem); return end
    local offline = feature.offline
    local function find()
        local offsets = offline.index[word:lower()]
        if offsets == nil then callback(nil); return end
        if type(offsets) == "number" then offsets = {offsets} end
        local handle = io.open(offline.path, "rb")
        if not handle then callback(nil, "cannot read the offline dictionary"); return end
        local entries = {}
        for _, offset in ipairs(offsets) do
            handle:seek("set", offset)
            local line = (handle:read("*l") or ""):gsub("\r$", "")
            local tab = line:find("\t", 1, true)
            if tab then entries[#entries + 1] = line:sub(tab + 1) end
        end
        handle:close()
        callback(#entries > 0 and entries or nil)
    end
    if offline.state == "ready" then find(); return end
    callback(nil, nil, math.floor(100 * offline.loaded / math.max(offline.size, 1)))
    offline.waiting[#offline.waiting + 1] = find
end

-- The paragraphs of an offline entry.
function feature.offline_paras(entries, word)
    local paras = {}
    for _, entry in ipairs(feature.limited(entries, 4)) do
        for line in (entry:gsub("\\n", "\n"):gsub("\\~", "~") .. "\n"):gmatch("(.-)\n") do
            local runs = feature.html_runs(line, "text", word)
            if #runs > 0 then paras[#paras + 1] = feature.para(runs) end
            if #paras >= 24 then return paras end
        end
    end
    return paras
end

-- Layout and drawing --------------------------------------------------------------------------
-- Every paragraph is cut into words ("tokens", each with its own style), and lines are made by asking
-- libass how wide a line is (the same overlay measuring that finds the subtitle words), so the panel
-- wraps correctly for any font and script. Lines are drawn one by one: the header (word, phonetics,
-- translation) stays, the body scrolls.

-- {size factor, bold, italic, colour}
feature.styles = {
    title = {1.3, 1, 0, "FFFFFF"}, trans = {1.15, 1, 0, "FFB454"}, ipa = {0.95, 0, 0, "9FB4CC"},
    word = {1, 1, 0, "FFFFFF"}, text = {1, 0, 0, "E6E9EE"}, dim = {0.86, 0, 0, "A3ADBA"},
    lead = {1, 0, 0, "7B8594"}, pos = {0.9, 1, 0, "7EC8FF"}, sub = {0.82, 1, 0, "FFB454"}, head = {0.78, 1, 0, "FFB454"},
    example = {0.92, 0, 1, "C4CBD6"}, err = {0.9, 0, 0, "FF7B72"}, hint = {0.72, 0, 0, "7B8594"},
}
feature.widths, feature.width_count = {}, 0
-- Which colour of the menu theme a style takes (the others keep their own: they do not depend on the theme)
feature.style_roles = {trans = "accent", sub = "accent", head = "accent", text = "text", dim = "dim", lead = "faint",
    hint = "faint", err = "bad"}
-- The other styles have colors made for a dark panel (white, pale blues). On a light panel (a color chosen in
-- General > Menu appearance) they cannot be read, so these (RRGGBB; "text" is the theme's text color) take their place.
feature.style_light = {title = "text", word = "text", ipa = "4B6A8A", pos = "0B6BCB", example = "3B4450"}
-- (a colour as ASS wants it: blue, green, red)
function feature.style_colour(name)
    local look = feature.ui and feature.ui.theme
    local role = feature.style_roles[name]
    if look and role and look[role] then return look[role] end
    if look and look.panel and feature.ui.lightness(look.panel) > 0.4 then
        local light = feature.style_light[name]
        if light then return light == "text" and look.text or feature.bgr(light) end
    end
    return feature.bgr((feature.styles[name] or feature.styles.text)[4])
end


function feature.style_tag(name, size, bold, italic)
    local style = feature.styles[name] or feature.styles.text
    return string.format("{\\fs%.1f\\b%d\\i%d\\1c&H%s&}", size * style[1] * (feature.font_factor or 1),
        (bold or (bold == nil and style[2] == 1)) and 1 or 0, (italic or (italic == nil and style[3] == 1)) and 1 or 0,
        feature.style_colour(name))
end

-- The runs of a paragraph as tokens: words (or single CJK letters, which have no spaces), each with its
-- ASS style tag; `sp` says that a space follows.
function feature.tokens(runs, size)
    local tokens = {}
    for _, run in ipairs(runs) do
        local tag = feature.style_tag(run.s, size, run.b, run.i)
        local buffer = ""
        local function push(text, space)
            if text ~= "" then tokens[#tokens + 1] = {s = feature.ass_escape(text), tag = tag, sp = space} end
        end
        for char in (run.t or ""):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
            local lead = char:byte()
            if char == " " then
                if buffer == "" and #tokens > 0 then tokens[#tokens].sp = true else push(buffer, true) end
                buffer = ""
            elseif lead >= 0xE3 and lead <= 0xED then -- kana, CJK, hangul
                push(buffer, false); buffer = ""; push(char, false)
            else
                buffer = buffer .. char
            end
        end
        push(buffer, false)
    end
    return tokens
end

function feature.compose(tokens, first, last)
    local parts, current = {}, nil
    for index = first, last do
        local token = tokens[index]
        if token.tag ~= current then parts[#parts + 1] = token.tag; current = token.tag end
        parts[#parts + 1] = token.s
        if token.sp and index < last then parts[#parts + 1] = " " end
    end
    return table.concat(parts)
end

-- Builds everything that does not depend on the scroll position (lines and their widths) for a window of
-- `width` x `height`. `view` carries the measuring helpers and settings; the result is kept in state.built.
local function detail_build(state, width, height)
    -- The panel's own size (Panel font size, 24 at normal size) and the font of the menu, which also brings the menu's
    -- Font size (%); or, when Match menu size is on, the text size and scale of the menu itself
    -- (Detailed mode settings > Appearance)
    local ui = feature.ui
    ui.apply_look()
    local match_size = options.detail_size_inherit
    local scale = match_size and ui.interface_scale() or ui.display_scale()
    local size = match_size and ui.menu_text_size()
        or options.detail_font_size * scale * (options.detail_font_inherit and ui.F() or 1)
    local font = ((options.detail_font_inherit and (options.menu_font or "") or options.detail_font):gsub("[{}\\]", ""))
    -- (text is drawn at the size that gives the font's capitals the height they have in Noto Sans; see ui.font_factor)
    local font_factor = ui.font_factor(font)
    feature.font_factor = font_factor
    local signature = table.concat({width, height, size, font, font_factor, options.detail_width, tostring(options.detail_examples),
        tostring(ui.theme.panel), tostring(ui.theme.text), tostring(ui.theme.accent), tostring(ui.theme.dim)}, "|")
    local built = state.built
    if built and built.signature == signature and not state.dirty then return built end
    state.dirty = false

    -- measured widths are kept while the font and size stay the same (they do not depend on the window)
    local width_key = font .. "|" .. string.format("%.1f|%.3f", size, font_factor)
    if feature.width_key ~= width_key or feature.width_count > 5000 then
        feature.widths, feature.width_count, feature.width_key = {}, 0, width_key
    end
    local base = string.format("{\\an7\\q2\\bord0\\shad0\\fn%s}", font)
    local function measure(ass)
        local key = ass
        local cached = feature.widths[key]
        if cached then return cached end
        local box = probe_bounds(width, height, base .. "{\\pos(0,0)}" .. ass)
        cached = box and box.x1 or 0
        feature.widths[key] = cached
        feature.width_count = feature.width_count + 1
        return cached
    end
    local function pitch_of()
        local one = probe_bounds(width, height, base .. string.format("{\\pos(0,0)\\fs%.1f}Hg", size))
        local two = probe_bounds(width, height, base .. string.format("{\\pos(0,0)\\fs%.1f}Hg\\NHg", size))
        if one and one.y1 and two and two.y1 and two.y1 > one.y1 then return two.y1 - one.y1 end
        return size * 1.25
    end
    local pad = size * 0.7
    local max_w = math.max(160 * scale, width * options.detail_width / 100) - 2 * pad
    local pitch = pitch_of()
    local widest = 0
    local lead_width = measure(feature.style_tag("lead", size) .. "8.")

    local function wrap(tokens, available)
        local lines, first, count = {}, 1, #tokens
        while first <= count do
            local last = count
            if measure(feature.compose(tokens, first, count)) > available then
                local low, high = first, count - 1
                while low < high do
                    local middle = math.ceil((low + high) / 2)
                    if measure(feature.compose(tokens, first, middle)) <= available then low = middle else high = middle - 1 end
                end
                last = low
            end
            local ass = feature.compose(tokens, first, last)
            lines[#lines + 1] = {ass = ass, w = measure(ass)}
            first = last + 1
        end
        return lines
    end

    local function add(list, para)
        if para.ex and not options.detail_examples then return end
        local tokens = feature.tokens(para.runs, size)
        if #tokens == 0 then return end
        local lead_x = (para.indent or 0) * size
        local indent, lead_ass = lead_x, nil
        if para.lead then
            lead_ass = feature.style_tag("lead", size) .. feature.ass_escape(para.lead)
            indent = lead_x + lead_width + size * 0.35
        end
        -- a line is as tall as its biggest letters
        local factor = 0
        for _, run in ipairs(para.runs) do factor = math.max(factor, (feature.styles[run.s] or feature.styles.text)[1]) end
        if factor == 0 then factor = 1 end
        for index, line in ipairs(wrap(tokens, max_w - indent)) do
            list[#list + 1] = {ass = line.ass, x = indent, lead = index == 1 and lead_ass or nil, lead_x = lead_x,
                rule = para.rule and index == 1, factor = factor}
            widest = math.max(widest, indent + line.w)
        end
    end

    -- header: the word, its phonetics, the translation (and other translations)
    local entry, header, body = state.entry, {}, {}
    local meta = entry.meta
    local title = {{t = state.text, s = "title"}}
    local phonetics = meta.ipa and (meta.ipa:find("^[/%[]") and meta.ipa or "/" .. meta.ipa .. "/")
        or (meta.source_translit and "[" .. meta.source_translit .. "]")
    if phonetics then title[#title + 1] = {t = "   " .. phonetics, s = "ipa"} end
    if meta.base then title[#title + 1] = {t = "   ← " .. meta.base, s = "dim"} end
    add(header, feature.para(title))
    if state.main then
        local runs = {{t = state.main, s = "trans"}}
        -- the reading of the translation that is shown: Google's answer about the word has one only for Google's own
        -- translation, which is often another word than the one the chosen service gave
        local translit = meta.translation == state.main and meta.translit
            or (meta.romanized and meta.romanized.of == state.main and meta.romanized.text)
        translit = translit and translit:lower() ~= state.main:lower() and translit
        if translit then runs[2] = {t = "   " .. translit, s = "dim"} end
        add(header, feature.para(runs))
    elseif state.main_error then
        add(header, feature.para({{t = state.main_error, s = "err"}}))
    else
        add(header, feature.para({{t = feature.tr("Searching…"), s = "dim"}}))
    end
    if entry.alternatives and #entry.alternatives > 0 then
        add(header, feature.para({{t = feature.tr("also  "), s = "dim"}, {t = table.concat(entry.alternatives, ", "), s = "text"}}))
    end

    -- body: one block per source, in a fixed order
    for _, id in ipairs(entry.order) do
        local section = entry.sections[id]
        if section and (#section.paras > 0 or section.problem) then
            add(body, feature.para({{t = feature.tr(section.title), s = "head"}}, nil, nil, {rule = true}))
            if section.problem then add(body, feature.para({{t = section.problem, s = "err"}})) end
            for _, para in ipairs(section.paras) do add(body, para) end
        end
    end
    if #body == 0 then
        add(body, feature.para({{t = feature.tr(state.waiting > 0 and "Looking up…" or "No dictionary entries found"), s = "dim"}}))
    end

    local hints = feature.detail_hints()
    local hints_ass = feature.style_tag("hint", size) .. feature.ass_escape(hints)
    -- the scroll position is only shown when the body is longer than the lines asked for
    local scrolls = #body > math.floor(options.detail_lines)
    local indicator_w = scrolls and measure(feature.style_tag("hint", size)
        .. feature.ass_escape(string.format("▲▼ %d–%d / %d", #body, #body, #body))) or 0
    local hints_w = measure(hints_ass)
    -- the hints share the footer line with the scroll position when both fit, else they get a line of their own
    local together = hints_w + indicator_w + (scrolls and 2 * size or 0) <= max_w
    local show_hints = hints_w <= max_w
    widest = math.max(widest, show_hints and (together and (hints_w + indicator_w + (scrolls and 2 * size or 0)) or hints_w) or indicator_w)
    built = {signature = signature, size = size, pitch = pitch, pad = pad, header = header, body = body, base = base,
        hints = show_hints and hints_ass or nil, font = font, footer_lines = (show_hints and scrolls and not together) and 2 or 1,
        scrolls = scrolls,
        -- (the preview of the Width setting is as wide as the setting allows: its short sample would not show it)
        width = (state.full_width and max_w or math.min(max_w, math.max(widest, 140 * scale))) + 2 * pad, scale = scale}
    state.built = built
    return built
end

-- The names of the buttons that do something in the panel, for its footer.
function feature.button_label(key)
    local modifiers, base = "", key
    while true do
        local modifier, rest = base:match("^(%a+)%+(.+)$")
        if not modifier then break end
        modifiers, base = modifiers .. modifier .. "+", rest
    end
    local names = {MBTN_LEFT = "left click", MBTN_RIGHT = "right click", MBTN_MID = "middle click",
        MBTN_BACK = "back button", MBTN_FORWARD = "forward button"}
    return modifiers .. feature.tr(names[base] or base)
end

function feature.detail_hints()
    local hints = {feature.tr("wheel: scroll")}
    local function first(option)
        for key_raw in (options[option] or ""):gmatch("[^|]+") do
            local key = trim(key_raw)
            if key ~= "" then return feature.button_label(key) end
        end
    end
    local listen, save = first("key_word_pronounce"), first("key_word_save")
    if listen then hints[#hints + 1] = feature.trf("%s: listen", listen) end
    if save then hints[#hints + 1] = feature.trf("%s: save", save) end
    return table.concat(hints, "  ·  ")
end

-- Draws the panel for `state` (builds it first when needed).
-- `layout` and `target` are given only by the menu's preview: a sample panel is drawn on `target` (an overlay
-- of its own) for the layout of the preview, and nothing is published.
local function detail_draw(state, layout, target)
    local screen = layout or (runtime.active and runtime.active.layout)
    if not screen or (not layout and feature.detail ~= state) then return end
    feature.ui.apply_look() -- the look of the menu (General > Menu theme): the text colours are taken from it too
    local width, height = screen.width, screen.height
    local built = feature.detail_build(state, width, height) -- (this has the panel's own look already: see below)
    local word = state.word
    local event = word.event
    if not event or not event.box then return end
    local size, pitch, pad = built.size, built.pitch, built.pad
    local gap = math.max(8, size * 0.5)
    local margin = 6

    local header_h = 0
    for _, line in ipairs(built.header) do header_h = header_h + pitch * line.factor end
    local rule_h = size * 0.5
    local total = #built.body
    local footer_h = pitch * 0.85 * built.footer_lines
    local function panel_height(visible) return pad + header_h + rule_h + visible * pitch + footer_h + pad end

    -- which side of the subtitle, and how many lines fit there
    local subtitle_top, subtitle_bottom = event.top or event.box.y0, event.bottom or event.box.y1
    local below_room = height - margin - (subtitle_bottom + gap)
    local above_room = subtitle_top - gap - margin
    local at_top = (event.an and event.an >= 7) or (event.box.y0 + event.box.y1) / 2 <= height / 2
    local wanted = math.min(total, math.floor(options.detail_lines))
    local function fits(room) return math.floor((room - panel_height(0)) / pitch) end
    local below = at_top
    if below and fits(below_room) < wanted and fits(above_room) > fits(below_room) then below = false end
    if not below and fits(above_room) < wanted and fits(below_room) > fits(above_room) then below = true end
    local visible = math.max(1, math.min(wanted, fits(below and below_room or above_room)))
    local panel_h = panel_height(visible)
    local panel_w = built.width
    state.visible = visible
    state.scroll = math.max(0, math.min(state.scroll, total - visible))

    local centre = (word.x0 + word.x1) / 2
    local x0 = math.max(margin, math.min(width - margin - panel_w, centre - panel_w / 2))
    local y0 = below and (subtitle_bottom + gap) or (subtitle_top - gap - panel_h)
    y0 = math.max(margin, math.min(height - margin - panel_h, y0))
    local x1, y1 = x0 + panel_w, y0 + panel_h

    local data = {}
    feature.ui.panel_box(data, x0, y0, x1, y1, built.scale) -- the same shape, fill, border and corners as the menu
    local rule_colour = feature.ui.theme.outline or feature.ui.theme.button
    local function rule(y)
        data[#data + 1] = string.format("{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H00&\\p1}m %.1f %.1f l %.1f %.1f %.1f %.1f %.1f %.1f{\\p0}",
            rule_colour, x0 + pad, y, x1 - pad, y, x1 - pad, y + math.max(1, built.scale), x0 + pad, y + math.max(1, built.scale))
    end
    -- (a text drawn smaller than its slot, see ui.font_factor, is moved down to keep its middle where it was)
    local function text(x, y, ass, share)
        y = y + feature.ui.font_shift(7, size * (share or 1), built.font)
        data[#data + 1] = string.format("%s{\\pos(%.1f,%.1f)}%s", built.base, x, y, ass)
    end

    local y = y0 + pad
    for _, line in ipairs(built.header) do
        if line.lead then text(x0 + pad + line.lead_x, y, line.lead, line.factor) end
        text(x0 + pad + line.x, y, line.ass, line.factor)
        y = y + pitch * line.factor
    end
    rule(y + rule_h * 0.3)
    y = y + rule_h
    for index = state.scroll + 1, state.scroll + visible do
        local line = built.body[index]
        if line.rule and index > state.scroll + 1 then rule(y - pitch * 0.12) end
        if line.lead then text(x0 + pad + line.lead_x, y, line.lead, line.factor) end
        text(x0 + pad + line.x, y, line.ass, line.factor)
        y = y + pitch
    end
    local footer_y = y + pitch * 0.1
    -- (a panel that had to be cut short by lack of room shows its scroll position and no hints when they do not fit together)
    if built.hints and (built.footer_lines == 2 or built.scrolls or total <= visible) then
        text(x0 + pad, built.footer_lines == 2 and footer_y + pitch * 0.85 or footer_y, built.hints, feature.styles.hint[1])
    end
    if total > visible then
        data[#data + 1] = string.format("{\\an9\\q2\\bord0\\shad0\\fn%s\\pos(%.1f,%.1f)}%s", built.font, x1 - pad,
            footer_y + feature.ui.font_shift(9, size * feature.styles.hint[1], built.font),
            feature.style_tag("hint", size) .. feature.ass_escape(string.format("▲▼ %d–%d / %d", state.scroll + 1,
                state.scroll + visible, total)))
    end

    local overlay = target or hover_overlay
    overlay.res_x, overlay.res_y = width, height
    overlay.data = table.concat(data, "\n")
    overlay:update()
    feature.detail_underline(word, event, size, screen)
    if not layout then feature.detail_publish(state, total, visible) end
end

-- The panel is drawn in the look of the menu, or in a look of its own (Hover > Detailed mode settings > Appearance): the
-- menu's `theme` is replaced by that look while it is built and drawn (the colors of its text are taken from it too).
local function in_own_look(fn)
    return function(...)
        local ui = feature.ui
        if not ui then return fn(...) end
        ui.apply_look()
        local leave = ui.enter_look("detail")
        local ok, result = pcall(fn, ...)
        leave()
        if not ok then error(result, 0) end
        return result
    end
end
feature.detail_build = in_own_look(detail_build)
feature.detail_draw = in_own_look(detail_draw)

-- A thin line under the word the panel is about (the same colour as the translation).
function feature.detail_underline(word, event, size, layout)
    local screen = layout or (runtime.active and runtime.active.layout)
    if not screen then return end
    local thickness = math.max(2, size * 0.09)
    local y = word.y1 - thickness * 1.5
    feature.underline_overlay.res_x, feature.underline_overlay.res_y = screen.width, screen.height
    feature.underline_overlay.data = string.format(
        "{\\an7\\pos(0,0)\\bord0\\shad0\\1c&H%s&\\1a&H20&\\p1}m %.1f %.1f l %.1f %.1f %.1f %.1f %.1f %.1f{\\p0}",
        feature.ui.theme.accent, word.x0 + 1, y, word.x1 - 1, y, word.x1 - 1, y + thickness, word.x0 + 1, y + thickness)
    feature.underline_overlay:update()
end

-- What an outside observer (a script, a test) can read about the panel.
function feature.detail_publish(state, total, visible)
    local sections = {}
    for _, id in ipairs(state.entry.order) do
        local section = state.entry.sections[id]
        if section then sections[#sections + 1] = id .. ":" .. #section.paras end
    end
    mp.set_property_native("user-data/esh/detail", {
        word = state.text, lines = total, visible = visible, scroll = state.scroll, sections = table.concat(sections, ","),
        translation = state.main or "", audio = state.entry.meta.audio or "", waiting = state.waiting})
end

-- Hover flow ----------------------------------------------------------------------------------

-- Ends the panel: stops its requests and takes it (and the underline) off the screen. A pronunciation that
-- is playing is left to finish.
function feature.detail_stop()
    feature.underline_overlay:remove()
    local state = feature.detail
    if not state then return end
    feature.detail = nil
    for _, id in ipairs(state.pending) do mp.abort_async_command(id) end
    for _, timer in ipairs(state.timers) do timer:kill() end
    mp.del_property("user-data/esh/detail")
end

-- The languages for a word: where it comes from, where it goes to. `from` is nil while it is not known
-- (Source language: auto, and no subtitle track tag); Google then finds it out and the others wait for it.
function feature.detail_context(text)
    local source, target, _, tag = languages()
    local from = base_language(source) ~= "auto" and source or tag
    if not from then from = feature.guess_language(mp.get_property("sub-text", "")) or nil end
    return {text = text, from = from, to = target, lang = from and base_language(from) or nil}
end

function feature.detail_render(state)
    if feature.detail ~= state or runtime.hovered ~= state.request then return end
    local ok, err = pcall(function()
        feature.detail_romanize(state)
        feature.detail_draw(state)
    end)
    if not ok then
        -- never leave the word without any answer: fall back to the one-line popup
        mp.msg.error("Detailed mode: " .. tostring(err))
        feature.underline_overlay:remove()
        show_hover(state.main or state.main_error or "")
    end
end

-- Starts a source if it has a dictionary for the languages of the word; a source that was asked for but has none
-- says so (the one-line reason it gives) instead of leaving a gap.
function feature.detail_launch(state, source)
    local ok, why = true, nil
    if source.applies then ok, why = source.applies(state.ctx) end
    if ok then
        feature.detail_fetch(state, source)
    elseif why then
        feature.detail_apply(state, source, nil, why)
    end
end

-- A source answered (`result`) or failed (`problem`).
function feature.detail_apply(state, source, result, problem)
    local entry = state.entry
    if source.apply then -- (not a dictionary with a block of its own in the panel)
        source.apply(result)
        state.dirty = true
        feature.detail_render(state)
        return
    end
    if result then
        entry.sections[source.id] = {title = source.title, paras = result.paras or {}}
        for _, name in ipairs({"ipa", "audio", "translation", "translit", "source_translit", "base", "lang"}) do
            local value = result.meta and result.meta[name]
            if value and not entry.meta[name] then entry.meta[name] = value end
        end
    else
        entry.sections[source.id] = {title = source.title, paras = {}, problem = problem or "no answer"}
    end
    -- Google tells which language the word is in: the sources that were waiting for it start now
    local ctx = state.ctx
    if source.id == "google" and not ctx.lang and entry.meta.lang then
        ctx.lang = base_language(entry.meta.lang)
        for _, waiting in ipairs(state.deferred or {}) do feature.detail_launch(state, waiting) end
        state.deferred = {}
    end
    if source.id == "freedict" and state.speak_pending then
        state.speak_pending, state.spoken = false, true
        feature.pronounce(state.text, entry.meta.audio)
    end
    state.dirty = true
    feature.detail_render(state)
end

-- Being polite to the services -------------------------------------------------------------------------
-- The free services limit how fast one connection may ask. Three rules keep this script from being cut off,
-- and from making a cut-off last longer by asking again and again:
--  * requests to one endpoint are spaced (`interval` of the source);
--  * an endpoint that answers "too many requests" (429, 403 or 503) is left alone for a while, longer every
--    time it happens (feature.pause_steps), and the source's other endpoint, if it has one, is asked instead;
--  * what was answered once is not asked again (the cache).
feature.pause_steps = {60, 120, 300, 600} -- seconds
-- A server that fails (HTTP 500, 502, 503, 504) is asked once more a moment later, since such errors usually clear
-- at once; if it fails again it rests for a short time, longer each time:
feature.retry_delay = 1.0 -- seconds
feature.rest_steps = {20, 60, 180} -- seconds
feature.pauses, feature.next_slot, feature.preferred = {}, {}, {}

function feature.endpoint_key(source, endpoint) return source.id .. ":" .. (endpoint.name or "main") end

-- Seconds an endpoint still has to rest, or nil.
function feature.paused_for(source, endpoint)
    local pause = feature.pauses[feature.endpoint_key(source, endpoint)]
    local left = pause and pause.ends - mp.get_time()
    return left and left > 0 and left or nil
end

function feature.pause(source, endpoint, status, steps)
    local key = feature.endpoint_key(source, endpoint)
    local pause = feature.pauses[key] or {strikes = 0}
    steps = steps or feature.pause_steps
    pause.strikes, pause.status = pause.strikes + 1, status
    pause.ends = mp.get_time() + steps[math.min(pause.strikes, #steps)]
    feature.pauses[key] = pause
    mp.msg.warn(string.format("%s answered HTTP %s: not asking it for %d s", key, tostring(status), pause.ends - mp.get_time()))
end

-- The endpoints of a source, the one that answered last first.
function feature.endpoints_of(source)
    local list = {}
    for _, endpoint in ipairs(source.endpoints or {source}) do list[#list + 1] = endpoint end
    local preferred = feature.preferred[source.id]
    for index, endpoint in ipairs(list) do
        if preferred and endpoint.name == preferred and index > 1 then
            table.remove(list, index)
            table.insert(list, 1, endpoint)
            break
        end
    end
    return list
end

-- How long to wait before an endpoint may be asked again, and books the slot.
function feature.reserve(source, endpoint)
    local key, now = feature.endpoint_key(source, endpoint), mp.get_time()
    local at = math.max(now, feature.next_slot[key] or 0)
    feature.next_slot[key] = at + (source.interval or 0)
    return at - now
end

-- Asks one source about the word (or takes the answer from the cache).
function feature.detail_fetch(state, source)
    local ctx = source.ctx or state.ctx
    local text = ctx.text
    local key = table.concat({source.id, ctx.from or "?", ctx.to, source.retry_lower and text or text:lower()}, "\1")
    local hit = feature.cache_get(key)
    if hit then feature.detail_apply(state, source, hit); return end
    state.waiting = state.waiting + 1
    local endpoints = feature.endpoints_of(source)
    local function done(result, problem)
        state.waiting = state.waiting - 1
        if result then feature.cache_put(key, result) end
        feature.detail_apply(state, source, result, problem)
    end
    -- asks the endpoint at `position` (the next ones if it is resting); `word_form` is the retry in lower case,
    -- `retried` that this is the second try after a server error
    local function attempt(position, word_form, retried)
        if feature.detail ~= state then return end
        local endpoint = endpoints[position]
        while endpoint and feature.paused_for(source, endpoint) do
            position = position + 1
            endpoint = endpoints[position]
        end
        if not endpoint then
            local shortest, status
            for _, other in ipairs(endpoints) do
                local left = feature.paused_for(source, other)
                if left and (not shortest or left < shortest) then
                    shortest, status = left, feature.pauses[feature.endpoint_key(source, other)].status
                end
            end
            -- 429 is "too many requests", 403 the site turning the request away, 5xx a server that is not well
            local said = status == 429 and "is limiting requests from this connection"
                or status == 403 and "refused the request (HTTP 403)"
                or "is not answering right now (HTTP " .. tostring(status) .. ")"
            local when = shortest and (shortest < 90 and string.format("trying again in %d s", math.ceil(shortest))
                or string.format("resting for about %d min", math.ceil(shortest / 60)))
            done(nil, shortest and string.format("%s %s; %s", source.title, said, when) or "no answer")
            return
        end
        local sent = word_form and setmetatable({word_form = word_form}, {__index = ctx}) or ctx
        local function send()
            if feature.detail ~= state then return end
            local id = feature.http_get(endpoint.url(sent), function(body, err, status)
                if feature.detail ~= state then return end
                if status == 429 or status == 403 then
                    feature.pause(source, endpoint, status)
                    attempt(position + 1, word_form) -- the next endpoint, if there is one
                    return
                end
                if status == 500 or status == 502 or status == 503 or status == 504 then
                    if not retried then
                        -- usually gone a moment later: one more try (the timer stops with the panel)
                        state.timers[#state.timers + 1] = mp.add_timeout(feature.retry_delay, function()
                            attempt(position, word_form, true)
                        end)
                        return
                    end
                    feature.pause(source, endpoint, status, feature.rest_steps)
                    attempt(position + 1, word_form)
                    return
                end
                -- Wiktionary's titles keep their capitals: "Garden" at the start of a sentence is asked again as "garden"
                if status == 404 and source.retry_lower and not word_form and text ~= text:lower() then
                    attempt(position, text:lower())
                    return
                end
                local result, problem
                if err then problem = err
                elseif status == 404 then result = {meta = {}, paras = {}} -- the service has no entry
                elseif status and status >= 400 then problem = "HTTP " .. status
                else
                    local ok, parsed, why = pcall((endpoint.parse or source.parse), body, sent)
                    if ok then result, problem = parsed, why else problem = "unexpected answer"; mp.msg.warn(source.id .. ": " .. tostring(parsed)) end
                end
                if result then
                    feature.pauses[feature.endpoint_key(source, endpoint)] = nil -- it works again
                    if endpoint.name then feature.preferred[source.id] = endpoint.name end
                end
                done(result, problem)
            end)
            if id then state.pending[#state.pending + 1] = id end
        end
        local wait = feature.reserve(source, endpoint)
        if wait > 0.01 then state.timers[#state.timers + 1] = mp.add_timeout(wait, send) else send() end
    end
    attempt(1)
end

-- Whether a text has letters that are not Latin ones (so that a reading in Latin letters helps).
function feature.needs_reading(text)
    for char in text:gmatch("[\194-\244][\128-\191]*") do
        local code = char:byte(1) % (#char == 2 and 32 or #char == 3 and 16 or 8)
        for index = 2, #char do code = code * 64 + char:byte(index) % 64 end
        -- (not the accented letters of Latin, nor punctuation and symbols)
        if code >= 0x370 and not (code >= 0x1E00 and code < 0x1F00) and not (code >= 0x2000 and code < 0x2C00) then
            return true
        end
    end
    return false
end

-- Asks Google how the shown translation is read, when its answer about the word was about another translation.
-- Once per panel and translation; only while the Google dictionary is on.
function feature.detail_romanize(state)
    local main, entry = state.main, state.entry
    if not main or state.romanize_asked == main or not options.detail_google or not entry.sections.google then return end
    if entry.meta.translation == main and entry.meta.translit then return end
    if entry.meta.romanized and entry.meta.romanized.of == main then return end
    if not feature.needs_reading(main) then return end
    state.romanize_asked = main
    feature.detail_fetch(state, {id = "romanize", title = "Google", interval = 0.5,
        endpoints = feature.sources[1].endpoints,
        ctx = {text = main, from = state.ctx.to, to = "en"},
        apply = function(result)
            local reading = result and result.meta.source_translit
            if reading then entry.meta.romanized = {of = main, text = reading} end
        end})
end

-- Other translations of a word that MyMemory sent along with the one it was asked for (no extra request).
function feature.detail_alternatives(key)
    return feature.alternatives and feature.alternatives[key] or nil
end

function feature.detail_start(state)
    local entry, ctx, text, service = state.entry, state.ctx, state.text, state.service
    entry.order = {"offline", "google", "freedict", "wiktionary"}
    local main_key = cache_key(service, text)
    local cached = runtime.cache[main_key]
    if cached then
        state.main, entry.alternatives = cached, feature.detail_alternatives(main_key)
    else
        state.waiting = state.waiting + 1
        runtime.hover_pending = translate(service, text, function(translation, error_message, source, target)
            if feature.detail ~= state then return end
            runtime.hover_pending = nil
            state.waiting = state.waiting - 1
            if translation then
                remember(service, text, translation, source, target)
                state.main = translation
                entry.alternatives = feature.detail_alternatives(cache_key(service, text, source, target))
            elseif not error_message then
                -- already in the target language: no panel for this subtitle (as the one-line popup)
                feature.same_language_cue, feature.same_language_service = state.request.cue, service
                clear_hover()
                feature.release_pause()
                return
            else
                state.main_error = error_message
            end
            state.dirty = true
            feature.detail_render(state)
        end)
    end
    -- reading the word on hover waits for the English dictionary, which may have a recording (set before the
    -- sources start: an answer that is already cached is applied at once)
    if options.pronounce_on_hover and ctx.lang == "en" and options.detail_freedict and options.pronounce_source == "auto" then
        state.speak_pending = true
    end
    -- the dictionaries, all at once; the ones that need the language wait for Google when it is not known
    state.deferred = {}
    for _, source in ipairs(feature.sources) do
        if options[source.option] then
            if source.need_lang and not ctx.lang then
                state.deferred[#state.deferred + 1] = source
            else
                feature.detail_launch(state, source)
            end
        end
    end
    if feature.detail ~= state then return end -- (a cached answer may have ended the panel)
    if options.detail_offline and trim(options.detail_offline_file) ~= "" then
        state.waiting = state.waiting + 1
        feature.offline_lookup(text, function(entries, problem, progress)
            if feature.detail ~= state then return end
            local source = {id = "offline", title = "Offline dictionary"}
            if progress then -- still reading the file: say so, the answer follows
                entry.sections.offline = {title = source.title, paras = {feature.para({{t = feature.tr("Reading the dictionary…") .. " " .. progress .. "%", s = "dim"}})}}
                state.dirty = true
                feature.detail_render(state)
                return
            end
            state.waiting = state.waiting - 1
            feature.detail_apply(state, source, not problem and {meta = {}, paras = entries and feature.offline_paras(entries, text) or {}} or nil, problem)
        end)
    end
    if feature.detail ~= state then return end
    if options.pronounce_on_hover and not state.speak_pending and not state.spoken then
        state.spoken = true
        feature.pronounce(text)
    end
    state.dirty = true
    feature.detail_render(state)
end

-- Called by update_hover for a word the pointer has just reached (Detailed mode on).
function feature.detail_hover(request, service)
    local word = request.word
    local function begin()
        if runtime.hovered ~= request or not current(request.cue) or word_at_mouse() ~= word then return end
        feature.hover_pause(true)
        feature.detail = {request = request, word = word, text = word.text, service = service, scroll = 0, dirty = true,
            waiting = 0, pending = {}, timers = {}, entry = {meta = {}, sections = {}, order = {}}, ctx = feature.detail_context(word.text)}
        feature.detail_start(feature.detail)
    end
    if runtime.cache[cache_key(service, word.text)] then begin(); return end
    runtime.hover_timer = mp.add_timeout(math.max(options.hover_delay, feature.detail_min_delay), function()
        runtime.hover_timer = nil
        begin()
    end)
end

-- The wheel over a word: scrolls the panel two lines.
function feature.detail_scroll(direction)
    local state = feature.detail
    if not state or not state.built then return end
    state.scroll = math.max(0, state.scroll + direction * 2)
    feature.detail_render(state)
end

-- Pronunciation -------------------------------------------------------------------------------
-- The word is read by a short-lived player started apart from mpv (mpv itself, as the sound goes where the
-- player's sound goes; ffplay when mpv cannot be started). The recording is the dictionary's when it has one
-- (English, through the Free Dictionary), else Google's voice; or the link of Pronunciation > Custom link.

function feature.speak_stop()
    if feature.speaking then mp.abort_async_command(feature.speaking); feature.speaking = nil end
end

function feature.tts_url(text, lang)
    return "https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&tl=" .. feature.google_code(lang)
        .. "&q=" .. url_text(text:sub(1, 200))
end

function feature.pronounce(text, audio)
    local ctx = feature.detail_context(text)
    local state = feature.detail
    local meta = state and state.text == text and state.entry.meta or {}
    audio = audio or meta.audio
    local lang = ctx.lang or (meta.lang and base_language(meta.lang)) or "en"
    local fallback = feature.tts_url(text, lang)
    local address
    if options.pronounce_source == "custom" then
        if trim(options.pronounce_custom_url) == "" then
            report("Choose Custom for Pronunciation source to enter the link (Hover > Detailed mode settings > Pronunciation)")
            return
        end
        address = expand_url(options.pronounce_custom_url, text, ctx.from or "auto", ctx.to)
    elseif options.pronounce_source == "auto" and audio then
        address = audio
    end
    address = address or fallback
    feature.speak_stop()
    local volume = math.floor(math.min(130, options.pronounce_volume))
    local function attempt(index, url)
        local args
        if index == 1 then
            args = {"mpv", "--no-config", "--no-video", "--no-terminal", "--really-quiet", "--force-window=no",
                "--idle=no", "--keep-open=no", "--load-scripts=no", "--ytdl=no", "--volume=" .. volume}
            local device = mp.get_property("audio-device", "auto")
            if device ~= "" and device ~= "auto" then args[#args + 1] = "--audio-device=" .. device end
            local output = mp.get_property("current-ao", "")
            if output ~= "" then args[#args + 1] = "--ao=" .. output end
            args[#args + 1] = url
        elseif index == 2 then
            args = {"ffplay", "-nodisp", "-autoexit", "-loglevel", "quiet", "-volume", tostring(math.min(100, volume)), url}
        else
            report("Pronunciation needs mpv or ffplay: neither could be started")
            return
        end
        feature.speaking = mp.command_native_async({name = "subprocess", args = args, playback_only = false,
            capture_stdout = true, capture_stderr = true}, function(success, result)
            feature.speaking = nil
            if success and result and result.status == 0 then return end
            if result and result.killed_by_us then return end -- a newer word took over
            if not success or not result or result.error_string == "init" or (result.status or 0) < 0 then
                attempt(index + 1, url) -- this player is not installed: the next one
            elseif url ~= fallback then
                attempt(1, fallback) -- the recording could not be played: Google's voice instead
            else
                report("Could not play the pronunciation (is the internet reachable?)")
            end
        end)
    end
    attempt(1, address)
end

-- The pronunciation key, pressed over a word.
function feature.pronounce_hovered()
    local word = word_at_mouse()
    if word then feature.pronounce(word.text) end
end

-- Saving words ----------------------------------------------------------------------------------
-- The key Save the word (the middle button by default) adds one line to esh_words.tsv, in the folder that
-- Save words to names: the word, a tab, and its translations divided by "; ". The line has the translation the
-- translator gave; with Detailed mode on, and its panel showing this word, also the other translations of the
-- dictionary. A word that is in the file already (the case does not matter) is not added a second time: what its
-- line does not have yet is added to it, and when there is nothing new the message says it is saved already.
-- With "Add to Anki" on, the word also goes to Anki (modules/anki.lua).

feature.words_file = "esh_words.tsv"

-- Where Save the word writes: esh_words.tsv in the folder that Save words to names (Documents unless it is
-- changed). Returns nil and the reason when there is no such folder.
function feature.words_path()
    local name = feature.words_file
    if options.save_words_directory == "config" then
        local path = sys.expand_path("~~/" .. name)
        if not path then return nil, "Cannot find the mpv configuration folder to save words in: choose another folder (Save words to)" end
        return path
    elseif options.save_words_directory == "documents" or options.save_words_directory == "home" then
        local directory = sys.known_directory(options.save_words_directory)
        if not directory or directory == "" then return nil, "Cannot find a folder to save words in (Save words to)" end
        return utils.join_path(directory, name)
    end
    local directory = trim(options.save_words_custom_directory) ~= "" and sys.expand_path(options.save_words_custom_directory) or nil
    if not directory or directory == "" then
        return nil, "Choose a custom folder first (settings menu > Saving words)"
    end
    return utils.join_path(directory, name)
end

local function one_line(text) return trim((tostring(text or ""):gsub("%s+", " "))) end

-- The text in small letters, the accents kept ("año" and "ano" are two words): Latin, Greek and Cyrillic.
local function lower_code(c)
    if c >= 0xC0 and c <= 0xDE then return c ~= 0xD7 and c + 32 or c end -- À-Þ (not ×)
    if (c >= 0x100 and c <= 0x12F) or (c >= 0x132 and c <= 0x137) or (c >= 0x14A and c <= 0x177) or (c >= 0x218 and c <= 0x21B)
        or (c >= 0x460 and c <= 0x481) or (c >= 0x48A and c <= 0x4BF) or (c >= 0x4D0 and c <= 0x4FF) then
        return c % 2 == 0 and c + 1 or c                                       -- (the capitals are the even ones)
    end
    if (c >= 0x139 and c <= 0x148) or (c >= 0x179 and c <= 0x17E) or (c >= 0x4C1 and c <= 0x4CD) then
        return c % 2 == 1 and c + 1 or c                                       -- (the capitals are the odd ones)
    end
    if c == 0x178 then return 0xFF end
    if c >= 0x410 and c <= 0x42F then return c + 32 end                        -- А-Я
    if c >= 0x400 and c <= 0x40F then return c + 80 end                        -- Ѐ-Џ
    if c >= 0x391 and c <= 0x3A9 and c ~= 0x3A2 then return c + 32 end         -- Α-Ω
    if c == 0x386 then return 0x3AC elseif c >= 0x388 and c <= 0x38A then return c + 37 elseif c == 0x38C then return 0x3CC
    elseif c == 0x38E or c == 0x38F then return c + 63 end
    return c
end

function feature.lowered(text)
    text = text:gsub("[A-Z]", function(letter) return string.char(letter:byte() + 32) end)
    return (text:gsub("[\195-\211][\128-\191]", function(char)
        local code = (char:byte(1) - 192) * 64 + char:byte(2) - 128
        local small = lower_code(code)
        return small == code and char or string.char(192 + math.floor(small / 64), 128 + small % 64)
    end))
end
local lowered = feature.lowered

-- The line of the file (without its line break): the word, a tab, the translations divided by "; ". The ones given
-- first stay first; an empty one, and one that was there already (the case does not matter), is left out. A ";"
-- inside a translation would be taken for a divider, so it becomes ",". Then a tab and the subtitle line, when there is one.
function feature.words_line(word, translations, sentence)
    local seen, parts = {}, {}
    for _, translation in ipairs(translations or {}) do
        local text = one_line((tostring(translation or ""):gsub(";", ",")))
        local key = lowered(text)
        if text ~= "" and not seen[key] then seen[key] = true; parts[#parts + 1] = text end
    end
    local line = one_line(word) .. "\t" .. table.concat(parts, "; ")
    return sentence and sentence ~= "" and (line .. "\t" .. sentence) or line
end

-- The subtitle line as the third column: "" when the word is not in it (a translated or second subtitle was
-- hovered). Spreadsheets take a column that starts with a " for a quoted one, and Excel one that starts with
-- "-" for a formula, so those are written as their typographic forms.
function feature.words_sentence(sentence, word)
    sentence = one_line(sentence)
    if not lowered(sentence):find(lowered(one_line(word)), 1, true) then return "" end
    if sentence:sub(1, 1) == '"' then
        local open = false
        sentence = sentence:gsub('"', function() open = not open; return open and "“" or "”" end)
    end
    return (sentence:gsub("^%-", "–"))
end

-- Puts the word into the text of the file. Returns the new text, what happened and the line concerned:
--   "added"  the word was not there: a line was added at the end
--   "merged" the word was there (the first column of a line, the case does not matter): the translations its line
--            did not have yet were added to its second column, and the subtitle line became its third if it had none
--   "same"   the word was there and nothing is new (the text is returned as it was)
-- The line breaks of the file (\n or \r\n) are kept.
function feature.words_merge(content, word, translations, sentence)
    local eol = content:find("\r\n", 1, true) and "\r\n" or "\n"
    local lines, position = {}, 1
    while position <= #content do
        local stop = content:find("\n", position, true)
        lines[#lines + 1] = (content:sub(position, (stop or #content + 1) - 1):gsub("\r$", ""))
        position = (stop or #content) + 1
    end
    local wanted = lowered(one_line(word))
    for number, line in ipairs(lines) do
        local first, rest = line:match("^([^\t]*)(.*)$")
        if lowered(one_line(first)) == wanted then
            local cell, tail = rest:match("^\t?([^\t]*)(.*)$")
            local have = {}
            for item in cell:gmatch("[^;,/|]+") do have[lowered(one_line(item))] = true end
            local new = {}
            for _, translation in ipairs(translations or {}) do
                local text = one_line((tostring(translation or ""):gsub(";", ",")))
                if text ~= "" and not have[lowered(text)] then have[lowered(text)] = true; new[#new + 1] = text end
            end
            local third, after = tail:match("^\t([^\t]*)(.*)$")
            local fill = sentence and sentence ~= "" and trim(third or "") == ""
            if fill then tail = "\t" .. sentence .. (after or "") end
            if #new == 0 and not fill then return content, "same", line end
            if #new > 0 then
                cell = trim(cell)
                cell = (cell ~= "" and (cell .. "; ") or "") .. table.concat(new, "; ")
            end
            lines[number] = first .. "\t" .. cell .. tail
            return table.concat(lines, eol) .. eol, "merged", lines[number]
        end
    end
    local line = feature.words_line(word, translations, sentence)
    lines[#lines + 1] = line
    return table.concat(lines, eol) .. eol, "added", line
end

function feature.save_word()
    local word = word_at_mouse()
    -- (a save still waiting for its translation is not started twice; one that never ended is forgotten after 20 s)
    if not word or (feature.saving and mp.get_time() - feature.saving < 20) then return end
    local text = word.text
    local service = service_for("hover")
    local state = options.detail_mode and feature.detail or nil
    if state and state.text ~= text then state = nil end
    -- (read now: the subtitle may be gone by the time the translation arrives)
    local sentence = feature.words_sentence(mp.get_property("sub-text", ""), text)
    feature.saving = mp.get_time()
    -- the picture and the sound for the card, of this moment
    local media
    if options.anki and sentence ~= "" then
        shared.need("anki")
        media = feature.anki_capture()
    end
    local function give_up(message)
        if media then media.discard() end
        report(message)
    end

    local function finish(translation)
        feature.saving = false
        local translations = {translation or ""}
        for _, other in ipairs(state and state.entry and state.entry.alternatives or {}) do translations[#translations + 1] = other end
        local path, problem = feature.words_path()
        if not path then give_up(problem); return end
        local content, read_error, missing = sys.read_file(path)
        if content == nil then
            -- (a file that cannot be read must not be written over: it may hold all the words)
            if not missing then give_up("Could not read the saved words: " .. tostring(read_error)); return end
            content = ""
        end
        local changed, what, line = feature.words_merge(content, text, translations, sentence)
        local message
        if what == "same" then
            message = feature.tr("Already saved") .. ": " .. one_line(text)
        else
            -- (written next to the file, then moved over it: a write cut short leaves the saved words as they were)
            local temporary = path .. ".esh-tmp"
            local ok, err = sys.write_file(temporary, changed)
            if ok then ok, err = sys.replace_file(temporary, path) end
            if not ok then
                sys.remove_file(temporary)
                give_up("Could not save the word: " .. tostring(err))
                return
            end
            message = feature.tr("Saved") .. ": " .. (line:match("^[^\t]*\t?[^\t]*"):gsub("\t", " — "))
        end
        mp.osd_message(message)
        if not options.anki then return end
        -- the card gets every translation of the word's line, so a word saved while Anki was closed catches up
        local all = {}
        for item in (line:match("\t([^\t]*)") or ""):gmatch("[^;]+") do all[#all + 1] = trim(item) end
        shared.need("anki")
        local example = sentence ~= "" and sentence or line:match("^[^\t]*\t[^\t]*\t([^\t]+)") or ""
        feature.anki_send(one_line(text), all, example, media, function(status, problem, without)
            if status == "same" and not without then return end
            if status then
                local news = status ~= "same" and ("\n" .. feature.tr(status == "added" and "Added to Anki" or "Updated in Anki")) or ""
                if without then news = news .. "\n" .. feature.tr("Screenshot or audio not added") end
                mp.osd_message(message .. news, 3)
            else
                mp.msg.warn("Anki: " .. tostring(problem))
                mp.osd_message(message .. "\n" .. feature.tr("Not added to Anki:") .. " " .. tostring(problem), 5)
            end
        end)
    end

    -- the translation: the panel's, else one already asked for, else it is asked for now
    local function translated()
        local known = state and state.main or runtime.cache[cache_key(service, text)]
        if known then finish(known); return end
        if feature.languages_unset() then finish(""); return end
        mp.osd_message(feature.tr("Searching…"), 5)
        translate(service, text, function(translation, error_message, source, target)
            if translation then remember(service, text, translation, source, target) end
            if not translation and error_message then
                feature.saving = false
                give_up(error_message)
                return
            end
            finish(translation or "") -- (none: the word is in the target language already)
        end)
    end
    -- Detailed mode: the dictionaries still looking are waited for a moment, so the line has all they bring
    if state and (state.waiting or 0) > 0 then
        local waited = 0
        local function wait()
            waited = waited + 1
            if state.waiting <= 0 or feature.detail ~= state or waited > 16 then translated() else mp.add_timeout(0.25, wait) end
        end
        mp.osd_message(feature.tr("Searching…"), 4)
        mp.add_timeout(0.25, wait)
    else
        translated()
    end
end
