-- Anki: with "Add to Anki" on, Save the word also sends the word to Anki through the AnkiConnect add-on
-- (https://ankiweb.net/shared/info/2055492159), which listens on this computer while Anki is open. Loaded by
-- detail.lua the first time a word is sent.
--
-- A card can also get a screenshot and the sound of the subtitle line. Both are made in temporary files when the
-- word is saved, handed to Anki and deleted: the words file never mentions them.
--
-- The notes are of a note type of their own, ESH Word (Word, Translations, Sentence, Audio, Picture), created
-- when it is not there, so nothing depends on the names Anki gives its built-in types in other languages. A word that has a
-- note already (the case does not matter) gets no second one: the translations the note lacks are added to it,
-- and the sentence if it has none. What is in the note otherwise, and its review history, stay as they are.

local shared = ...
local feature, sys, options, mp, utils, trim, curl_failure = shared.feature, shared.sys, shared.options, shared.mp,
    shared.utils, shared.trim, shared.curl_failure

local base64 = shared.base64

local note_type = "ESH Word"
local front = "<div class=word>{{Word}}</div>{{#Sentence}}<div class=sentence>{{Sentence}}</div>{{/Sentence}}{{Audio}}"
local back = "{{FrontSide}}<hr id=answer><div>{{Translations}}</div>{{Picture}}"
local css = [[.card { font-family: sans-serif; font-size: 22px; text-align: center; }
.word { font-size: 34px; margin-bottom: 14px; }
.sentence { opacity: 0.75; margin-bottom: 10px; }
img { max-width: 100%; margin-top: 14px; }]]

-- The JSON of a request with every character outside ASCII written as \uXXXX: it is passed to curl as an
-- argument, and Windows would otherwise turn other alphabets into its own code page.
local function ascii(json)
    return (json:gsub("[\194-\244][\128-\191]+", function(char)
        local code = char:byte(1) % (#char == 2 and 32 or (#char == 3 and 16 or 8))
        for i = 2, #char do code = code * 64 + char:byte(i) % 64 end
        if code < 0x10000 then return string.format("\\u%04x", code) end
        code = code - 0x10000
        return string.format("\\u%04x\\u%04x", 0xD800 + math.floor(code / 1024), 0xDC00 + code % 1024)
    end))
end

-- One AnkiConnect request: done(result) or done(nil, message).
local function request(action, params, done)
    local key = trim(options.anki_api_key or "") -- only for an AnkiConnect that was given an "apiKey"
    local body = ascii(utils.format_json({action = action, version = 6, params = params, key = key ~= "" and key or nil}))
    -- the body carries the key, so it goes to curl's input, out of the process list (mpv on Windows cannot do
    -- that: there it is an argument, as with the translation services)
    mp.command_native_async({name = "subprocess", playback_only = false, capture_stdout = true, capture_stderr = true,
        args = {"curl", "--disable", "--silent", "--show-error", "--noproxy", "*", "--proto", "=http,https",
            "--connect-timeout", "2", "--max-time", "10", "--header", "Content-Type: application/json",
            "--header", "Expect:", "--data-binary", sys.windows and body or "@-", "--url", options.anki_url},
        stdin_data = not sys.windows and body or nil},
        function(success, result)
            if not success or not result then done(nil, "curl could not complete the request"); return end
            if result.status == 7 or result.status == 28 then -- nothing listens there, or no answer in time
                done(nil, feature.tr("Anki is not running, or the AnkiConnect add-on is not installed"))
                return
            end
            if result.status ~= 0 then done(nil, curl_failure(result)); return end
            local reply = utils.parse_json(result.stdout or "")
            if type(reply) ~= "table" then done(nil, "AnkiConnect sent an unexpected answer"); return end
            if type(reply.error) == "string" then done(nil, reply.error:sub(1, 160)); return end
            done(reply.result)
        end)
end

-- Anki's fields are HTML
local function escape(text) return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

-- A field as plain text, a line break in it as a divider between translations
local function plain(html)
    local text = html:gsub("<[Bb][Rr][^>]*>", ";"):gsub("</?[Dd][Ii][Vv][^>]*>", ";"):gsub("<[^>]*>", "")
    local entities = {lt = "<", gt = ">", quot = '"', nbsp = " ", amp = "&"}
    return (text:gsub("&#39;", "'"):gsub("&(%a+);", entities))
end

-- The pieces of a translation, as they are compared: "see you, bye" is there when both halves are
local function pieces(text)
    local list = {}
    for piece in text:gmatch("[^;,/|]+") do
        local key = feature.lowered(trim(piece))
        if key ~= "" then list[#list + 1] = key end
    end
    return list
end

-- The field's value with the translations it lacks added at its end; nil when it lacks none.
local function merged(value, translations)
    local have, new = {}, {}
    for _, key in ipairs(pieces(plain(value))) do have[key] = true end
    for _, translation in ipairs(translations) do
        local missing = false
        for _, key in ipairs(pieces(translation)) do
            missing = missing or not have[key]
            have[key] = true
        end
        if missing then new[#new + 1] = escape(translation) end
    end
    if #new == 0 then return nil end
    local old = trim((value:gsub(";%s*$", "")))
    return (old ~= "" and (old .. "; ") or "") .. table.concat(new, "; ")
end

-- The sentence with the word in bold (the first place where it stands as a word of its own, else the first
-- place at all: some languages put no spaces between words); "" when the word is not in it.
local function marked(sentence, word)
    local text, wanted = feature.lowered(sentence), feature.lowered(word)
    local function letter(char) -- ASCII, Latin, Greek and Cyrillic letters and digits
        if char:match("^[%w]$") then return true end
        local a, b = char:byte(1, 2)
        if not b then return false end
        local code = (a - 192) * 64 + b - 128
        return code >= 0xC0 and code <= 0x52F and code ~= 0xD7 and code ~= 0xF7
    end
    local start, finish = text:find(wanted, 1, true)
    local from = start
    while from do
        local to = from + #wanted - 1
        local before = sentence:sub(1, from - 1):match("[%z\1-\127\194-\244][\128-\191]*$") or ""
        local after = sentence:sub(to + 1):match("^[%z\1-\127\194-\244][\128-\191]*") or ""
        if not letter(before) and not letter(after) then start, finish = from, to; break end
        from = text:find(wanted, from + 1, true)
    end
    if not start then return "" end
    return escape(sentence:sub(1, start - 1)) .. "<b>" .. escape(sentence:sub(start, finish)) .. "</b>"
        .. escape(sentence:sub(finish + 1))
end

-- Screenshot and sound -----------------------------------------------------------------------

-- mpv itself cuts the sound and shrinks the picture, so nothing else has to be installed.
local function encode(args, output, done)
    local command = {"mpv", "--no-config", "--really-quiet", "--o=" .. output}
    for _, arg in ipairs(args) do command[#command + 1] = arg end
    mp.command_native_async({name = "subprocess", playback_only = false, capture_stdout = true, capture_stderr = true,
        args = command}, function(success, result)
            local info = utils.file_info(output)
            done(success and result and result.status == 0 and info ~= nil and info.size > 0)
        end)
end

local captures = 0

-- What the card can show and play, taken now: the frame on screen and where the subtitle line's sound is.
-- Returns an object; media.discard() removes its files.
function feature.anki_capture()
    captures = captures + 1
    local stem = string.format("esh_%d_%d_%d", os.time(), utils.getpid(), captures)
    local base = utils.join_path(sys.temporary_root(), stem)
    local media, files = {stem = stem}, {}
    local function file(suffix) files[#files + 1] = base .. suffix; return base .. suffix end

    local video = mp.get_property_native("current-tracks/video")
    if options.anki_screenshot and video and not video.albumart then
        local full, shot, waiting = file("_full.jpg"), nil, nil
        mp.command_native_async({"screenshot-to-file", full, "video"}, function(success)
            shot = success == true
            if media.discarded then os.remove(full) elseif waiting then waiting() end
        end)
        media.picture = function(done)
            waiting = function()
                if not shot then done(nil); return end
                local small = file(".jpg")
                encode({"--frames=1", "--vf=lavfi=[scale=w='min(854,iw)':h=-2:out_range=full]", "--ovc=mjpeg",
                    "--ofopts=update=1", "--", full}, small, function(ok) done(ok and small or full) end)
            end
            if shot ~= nil then waiting() end
        end
    end

    local track = mp.get_property_native("current-tracks/audio")
    local first, last = mp.get_property_number("sub-start/full"), mp.get_property_number("sub-end/full")
    local path = track and (track.external and track["external-filename"] or mp.get_property("path"))
    if options.anki_audio and path and first and last and last > first then
        -- (sub-start is the time in the subtitle file: the delays say when that is in the video)
        local speed = mp.get_property_number("sub-speed", 1)
        local delay = mp.get_property_number("sub-delay", 0) - mp.get_property_number("audio-delay", 0)
        local start = math.max(0, first * speed + delay - 0.1)
        local stop = math.min(last * speed + delay + 0.15, start + 30)
        local aid = not track.external and track.id
        media.audio = function(done)
            local output = file(".mp3")
            local args = {"--no-video", "--sid=no", string.format("--start=%.3f", start),
                string.format("--end=%.3f", stop), "--oac=libmp3lame"}
            if aid then args[#args + 1] = "--aid=" .. aid end
            args[#args + 1] = "--"
            args[#args + 1] = path
            encode(args, output, function(ok) done(ok and output or nil) end)
        end
    end

    function media.discard()
        media.discarded = true
        for _, name in ipairs(files) do os.remove(name) end
    end
    return media
end

-- Puts a file into Anki's media folder: done(name there) or done(nil, message). Anki is handed the content (it
-- may not see this program's temporary folder), except on Windows, where it does not fit on a command line.
local function store(path, name, done)
    local params = {filename = name}
    if sys.windows then params.path = path
    else
        local content = sys.read_file(path)
        if not content then done(nil, "cannot read " .. path); return end
        params.data = base64(content)
    end
    request("storeMediaFile", params, done)
end

-- The card fields for what `media` has and `empty` asks for: done(fields, whether something could not be made)
local function attach(media, empty, done)
    local fields, failed = {}, false
    local kinds = {{key = "picture", field = "Picture", suffix = ".jpg", value = '<img src="%s">'},
        {key = "audio", field = "Audio", suffix = ".mp3", value = "[sound:%s]"}}
    local function step(index)
        local kind = kinds[index]
        if not kind then done(fields, failed); return end
        local make = media and media[kind.key]
        if not (make and empty[kind.field]) then step(index + 1); return end
        make(function(path)
            if not path then
                failed = true
                mp.msg.warn("Anki: the " .. kind.key .. " could not be made")
                step(index + 1)
                return
            end
            store(path, media.stem .. kind.suffix, function(name, problem)
                if name then fields[kind.field] = kind.value:format(name)
                else failed = true; mp.msg.warn("Anki: " .. tostring(problem)) end
                step(index + 1)
            end)
        end)
    end
    step(1)
end

-- Notes --------------------------------------------------------------------------------------

-- Creates the note type when it is not there, or gives one without them the fields for sound and picture.
local function prepare(done)
    request("modelNames", nil, function(names, failure)
        if not names then done(failure); return end
        local found = false
        for _, name in ipairs(names) do found = found or name == note_type end
        if not found then
            request("createModel", {modelName = note_type,
                inOrderFields = {"Word", "Translations", "Sentence", "Audio", "Picture"}, css = css,
                cardTemplates = {{Name = "Card 1", Front = front, Back = back}}},
                function(model, refused) done(not model and refused or nil) end)
            return
        end
        request("modelFieldNames", {modelName = note_type}, function(fields, problem)
            if not fields then done(problem); return end
            local have, missing = {}, {}
            for _, field in ipairs(fields) do have[field] = true end
            for _, field in ipairs({"Audio", "Picture"}) do
                if not have[field] then missing[#missing + 1] = field end
            end
            local function add(index)
                if missing[index] then
                    request("modelFieldAdd", {modelName = note_type, fieldName = missing[index]}, function(_, refused)
                        if refused then done(refused) else add(index + 1) end
                    end)
                elseif index > 1 then -- the cards are told to show them
                    request("updateModelTemplates", {model = {name = note_type,
                        templates = {["Card 1"] = {Front = front, Back = back}}}}, function() done() end)
                else done() end
            end
            add(1)
        end)
    end)
end

-- Creates the deck and the note type when they are not there, then the note.
local function create(word, translations, sentence, deck, media, done)
    request("createDeck", {deck = deck}, function(_, problem)
        if problem then done(nil, problem); return end
        prepare(function(refused)
            if refused then done(nil, refused); return end
            attach(media, {Audio = true, Picture = true}, function(extra, failed)
                local list = {}
                for _, translation in ipairs(translations) do list[#list + 1] = escape(translation) end
                local fields = {Word = escape(word), Translations = table.concat(list, "; "),
                    Sentence = marked(sentence, word), Audio = extra.Audio, Picture = extra.Picture}
                request("addNote", {note = {deckName = deck, modelName = note_type, tags = {"esh"}, fields = fields}},
                    function(id, reason) done(id and "added", reason, failed) end)
            end)
        end)
    end)
end

local function update(id, word, translations, sentence, media, done, prepared)
    request("notesInfo", {notes = {id}}, function(notes, problem)
        local fields = notes and notes[1] and notes[1].fields
        if fields and not (fields.Audio and fields.Picture) and not prepared then
            prepare(function(refused)
                if refused then done(nil, refused) else update(id, word, translations, sentence, media, done, true) end
            end)
            return
        end
        if not (fields and fields.Translations and fields.Sentence and fields.Audio and fields.Picture) then
            done(nil, problem or ("a field of the note type " .. note_type .. " is missing"))
            return
        end
        local changes = {Translations = merged(fields.Translations.value, translations)}
        local example, old = marked(sentence, word), trim(fields.Sentence.value)
        if old == "" and example ~= "" then changes.Sentence = example end
        -- sound and picture only for the line the card shows
        local same = example ~= "" and (old == "" or feature.lowered(plain(old)) == feature.lowered(plain(example)))
        attach(same and media or nil, {Audio = trim(fields.Audio.value) == "", Picture = trim(fields.Picture.value) == ""},
            function(extra, failed)
                changes.Audio, changes.Picture = extra.Audio, extra.Picture
                if not next(changes) then done("same", nil, failed); return end
                request("updateNoteFields", {note = {id = id, fields = changes}}, function(_, failure)
                    done(not failure and "updated" or nil, failure, failed)
                end)
            end)
    end)
end

local function send(word, translations, sentence, media, done)
    local deck = trim(options.anki_deck)
    -- (a regular expression: Anki's plain search ignores the case of A-Z only, so "Привет" would not find
    -- "привет". Its special characters and quotes are written with a "\")
    local term = escape(word):gsub('[\\^$.*+?()%[%]{}|"]', "\\%0")
    request("findNotes", {query = '"note:' .. note_type .. '" "Word:re:^' .. term .. '$"'}, function(ids, problem)
        if not ids then done(nil, problem); return end
        if ids[1] then update(ids[1], word, translations, sentence, media, done)
        else create(word, translations, sentence, deck ~= "" and deck or "ESH", media, done) end
    end)
end

-- Words are sent one after another, so two quick presses never make two notes of one word.
-- done("added" | "updated" | "same", nil, media failed) or done(nil, message)
local queue, busy = {}, false
local function following()
    local job = table.remove(queue, 1)
    busy = job ~= nil
    if not job then return end
    send(job.word, job.translations, job.sentence, job.media, function(status, problem, failed)
        if job.media then job.media.discard() end
        job.done(status, problem, failed)
        following()
    end)
end

function feature.anki_send(word, translations, sentence, media, done)
    queue[#queue + 1] = {word = word, translations = translations, sentence = sentence, media = media, done = done}
    if not busy then following() end
end
