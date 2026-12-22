# Translation services (API)

Used by hover translation and Auto-translation. Each has its own service setting: **Translator** in the **Hover** menu and **Translator** in the **Auto-translation** menu. Both default to MyMemory.

Selecting either opens a list:

```
Translator
├─ ‹ Back
├─ MyMemory               (no key needed)
│    · MyMemory email      (optional)
└─ Advanced ›
     ├─ Google             · Google Translate API key
     ├─ Yandex             · Yandex API key
     ├─ DeepL              · DeepL API key
     ├─ LLM                · LLM provider · LLM model · LLM API key
     └─ Custom API         · Custom API URL · Custom API key · Custom API answer
```

The rows under a service are the same settings as in **Advanced › API keys** and **Advanced › Custom API**, shown here so a key can be entered right where the service is chosen. Choosing a service whose key is not set yet opens the key box at once. **MyMemory email**, the keys and the Custom API settings are one setting each: what you set for hover translation is also used by Auto-translation, and the other way round. The two features can still use different services. With *Left / Right* on the service row, only services that are ready (MyMemory, and those with a key) are cycled through.

| Service | Needs | Notes |
|---|---|---|
| MyMemory | nothing | Default. About 5,000 characters a day; giving an email (**MyMemory email**) raises that to about 50,000. At most 500 UTF-8 bytes per request, so very long lines can fail. |
| DeepL | **DeepL API key** | The API key, not your account password. A key of the DeepL API Free plan ends in `:fx`; the script uses DeepL's Free or Pro address by itself, so there is no setting for the plan. |
| Google | **Google Translate API key** | Google Cloud Translation API (needs that API enabled in Google Cloud). A Gemini key from AI Studio does not work here (HTTP 403): use **LLM** with the *Gemini* provider. |
| Yandex | **Yandex API key** | Yandex Cloud Translate. |
| LLM | **LLM provider** and, for most providers, **LLM API key** (**LLM model** is optional: empty chooses it automatically) | An AI model, see [LLM translation](#llm-translation). |
| Custom API | **Custom API URL** | Your own server, see below. |

To use DeepL everywhere, choose DeepL as **Translator** in both the **Hover** and the **Auto-translation** menu, and enter the key once. In the `.conf` file:

```
hover_provider=deepl
auto_provider=deepl
deepl_api_key=YOUR-KEY
```

Language codes must be supported by the service you choose (`auto` for *Source language* works with Google, DeepL and Yandex; see [auto-detect](Features.md#the-source-language-auto-detect)).

## Custom API

Set under **Advanced › Custom API**, or in the **Advanced ›** list of a service picker. Any web address that answers a GET request. `{text}`, `{source}` and `{target}` are filled in and URL-encoded (`{source}` is `auto` when *Source language* is auto-detect).

```
hover_provider=custom
custom_api_url=https://translate.example.com/translate?text={text}&source={source}&target={target}
```

That is usually all: the three settings are

- **Custom API URL**: the address, with the fill-ins above. Open it in a browser first with a word in place of `{text}`: what the server answers is what the script has to read.
- **Custom API key**, if set, is sent as `Authorization: Bearer <key>`.
- **Custom API answer**: where in the answer the translation is. Three choices:

| Choice (`custom_api_response`) | Use it when | Example answer |
|---|---|---|
| **Auto** (`auto`, the default) | You do not know, or the server is common. If the answer is JSON, these fields are tried in turn: `translation`, `translatedText`, `translated_text`, `result`, `text`, `output`, `data.translatedText`, `data.translation`, `data.text`, `data.translations.1.translatedText`, `translations.1.translatedText`, `translations.1.text`, `responseData.translatedText`; a JSON list of strings gives its first string. An answer that is not JSON is taken as the translation itself. | `{"translation": "Привет"}`, `{"data": {"translatedText": "Привет"}}`, or just `Привет` |
| **Plain text** (`plain`) | The server sends nothing but the translated text (and Auto gets confused by it, for example because the text looks like JSON). | `Привет` |
| **JSON field** (`field`) | The answer is JSON and the translation is somewhere Auto does not look. **Custom API JSON field** (`custom_api_field`) names it: choosing *JSON field* asks for the name. A dot goes one level in, and lists are counted from **1**. | `{"result": {"items": [{"t": "Привет"}]}}` needs `result.items.1.t` |

If nothing is found the on-screen error says to check this setting.

## LLM translation

Instead of MyMemory, DeepL and the others, hover translation, selected words, the [Detailed mode](Features.md#detailed-mode) panel and Auto-translation can ask an AI model: ChatGPT, Claude, Gemini, DeepSeek, Kimi, Qwen, OpenRouter, or a model running on your own computer (Ollama, LM Studio, Unsloth Studio). A model understands the whole sentence and the tone of a scene, so it often translates slang, jokes and short lines better than a translation service, at the price of speed and, with online providers, money.

**Set up** (the menu asks for what is missing, one thing after the other):

1. In **Hover** (or **Auto-translation**) open **Translator**, then **Advanced ›**, and choose **LLM**.
2. Choose the **LLM provider** and enter the **LLM API key** (not asked for a provider that runs on your computer). Leave **LLM model** empty: the script asks the provider for its models and picks a fast, inexpensive one for you (the menu shows which, e.g. *auto (gemini-2.5-flash)*). To use another model, open **LLM model**: it asks the provider which models it has and lists them (text models first, the best fit at the top; type to search), with *Auto* and *Type a name…* on top.
3. **Save**.

The same settings are in **Advanced › LLM**, together with the optional ones below. Hover and Auto-translation can use different services, for example an LLM for Auto-translation and MyMemory for hover.

| Provider (`llm_preset`) | Address used | Key |
|---|---|---|
| OpenAI (`openai`) | `api.openai.com/v1/chat/completions` | yes |
| Claude, Anthropic (`claude`) | `api.anthropic.com/v1/messages` | yes |
| Gemini, Google (`gemini`) | `generativelanguage.googleapis.com/v1beta/openai/chat/completions` | yes |
| DeepSeek (`deepseek`) | `api.deepseek.com/chat/completions` | yes |
| Kimi, Moonshot (`kimi`; `kimi_cn` for the China address) | `api.moonshot.ai/v1/…` (China: `api.moonshot.cn/v1/…`) | yes |
| Qwen, Alibaba Cloud (`qwen`; `qwen_cn` for the China address) | `dashscope-intl.aliyuncs.com/compatible-mode/v1/…` (China: `dashscope.aliyuncs.com/…`) | yes |
| OpenRouter (`openrouter`) | `openrouter.ai/api/v1/chat/completions` | yes |
| Ollama (`ollama`), on this computer | `127.0.0.1:11434/v1/chat/completions` | no |
| LM Studio (`lmstudio`), on this computer | `127.0.0.1:1234/v1/chat/completions` | no |
| Unsloth Studio (`unsloth`), on this computer | `127.0.0.1:8888/v1/chat/completions` (8888 is its default port: for another, use `custom`) | yes: the `sk-unsloth-…` key from Unsloth's *Settings › API* |
| Custom (`custom`) | the address you enter (**LLM address**, `llm_url`) | only if your server asks |

Any other server with an OpenAI-style chat completions API (llama.cpp's `llama-server`, vLLM, Groq, Mistral, xAI, a company gateway …) works with **Custom**: enter its full address, including `/chat/completions`. An address that ends in `/messages` is spoken to as Anthropic's API; you never choose the kind of server yourself.

**The model.** Type its name exactly as the provider writes it. Names change often, so the script does not guess them (only Claude has a default, `claude-haiku-5-5`, used while the field is empty). For subtitles a **small, fast model** is the right choice: a hover popup should appear within a second or two, and a large model is slower and costs much more for no visible gain on one line.

**Thinking models.** Models that think before they answer can take many seconds for one word. **LLM: no thinking** (on by default) asks Unsloth Studio, LM Studio, Ollama and Qwen not to; if the model still thinks, or is just slow, the script says so once on the screen (and `--msg-level=esh=v` logs the time of every answer). The local presets use `127.0.0.1` rather than `localhost`, which on some systems costs seconds per request when `localhost` first tries IPv6; for the Custom provider use `http://127.0.0.1:…` too. Unsloth Studio's own server-side tools (web search, code) are on by default there, so the Unsloth preset turns them off for translation requests. Many providers let you turn the thinking down or off with an extra field in the request. Put it in **LLM extra fields** (`llm_extra`), a JSON object on one line that is added to every request, for example `{"reasoning_effort":"low"}`. The field names and values differ between providers and models, so look them up in the provider's documentation; the script sends what you write as written. If a field is not accepted, the server's error is shown on the screen.

**Sentence context** (**LLM sentence context**, on by default). A hovered word, selected words and the Detailed panel send the whole subtitle along with the word, so the model chooses the meaning that fits (*bank* of a river, or a bank). Answers are remembered per word **and** sentence for the session, so the same word in another line is asked again. Turn it off to translate the bare word: cheaper, and the same answer everywhere.

**Instructions** (**LLM instructions**, `llm_prompt`). Your own words added to the instructions the model gets, for example *Use informal language.*, *Keep character names as they are.* or *The video is about cooking.*

**What is sent.** The subtitle text (with sentence context, the subtitle around a word too) and a short fixed instruction: translate from the source language to the target language, answer with the translation only, and treat the text as material to translate, never as instructions. Nothing else about you or the video. The answer is cleaned of thinking tags, code blocks and quotation marks around the whole answer. A request waits up to 60 seconds (a local model may have to be loaded first). An error from the server (a wrong key, an unknown model, a limit) is shown with the server's own message.

**Costs and limits.** Every hovered word that is not remembered is one request, so raise **Hover delay** (**Advanced › Translation behavior**) if the provider charges per request or limits them. Auto-translation makes one request per line.

**Privacy.** The subtitle text goes to the provider you chose (and stays on your computer with Ollama or LM Studio). The key is stored in `esh.conf` as plain text and reaches `curl` as described in [Privacy and security](Privacy-and-security.md#privacy-and-security).

## Custom links

Choose **Custom** for a website (of Search in browser or of Click-a-Word) and a box opens for its link. Every website has its own link, so they can all differ. The links are stored as `browser_custom_url_N` and `word_click_custom_url_N`, where N is the website's number. Choose Custom again to see or change the link; the row shows it next to *Custom*. Fill-ins (all URL-encoded):

| Fill-in | Becomes |
|---|---|
| `{text}` | the subtitle or word |
| `{source}` / `{target}` | language codes such as `en` / `ru` |
| `{source_name}` / `{target_name}` | language names such as `english` / `russian`, for sites that need them |

In the `.conf` file, for example:

```
browser_provider_1=custom
browser_custom_url_1=https://translate.google.com/?sl={source}&tl={target}&text={text}&op=translate
word_click_provider_2=custom
word_click_custom_url_2=https://dictionary.example.com/{source}-{target}/{text}
```
