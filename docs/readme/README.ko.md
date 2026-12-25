<div align="center">

# ESH

**[mpv](https://mpv.io)용 확장 자막 도우미**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · **한국어** · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

보면서 자막 번역: 단어를 가리키거나, 모든 줄을 번역하거나, 좋아하는 사이트에서 자막을 열어 보세요.

<sub>AI가 번역했습니다. 기준은 영어 README이며 연결된 문서는 영어입니다.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="호버 번역" width="720">

</div>

---

## ✨ 기능

| | |
|---|---|
| 🖱️ **호버 번역** | 단어 위에 포인터를 올려 두면 팝업에 번역이 나타납니다. 읽는 동안 영상을 멈출 수 있습니다. |
| 📖 **상세 모드** | 선택 가능한 더 자세한 팝업: 발음 기호, 사전 항목, 정의, 예문. 단어를 소리로 들을 수 있습니다. |
| 💾 **단어 저장** | 한 번 클릭하면 단어, 번역, 자막 줄이 TSV 목록에 추가되고, 원하면 오디오와 스크린샷이 있는 카드가 Anki에 추가됩니다. |
| 🔤 **Click-a-Word** | 단어를 클릭해 번역기나 사전에서 엽니다(Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge 등). |
| ✂️ **단어 선택** | Ctrl을 누른 채 여러 단어를 끌면 바로 번역되고, 놓으면 브라우저에서 열립니다. |
| 🌐 **브라우저에서 검색** | 키 하나로 현재 자막을 번역 사이트로 보내고, 읽는 동안 영상을 멈춥니다. |
| 🔁 **자동 번역** | 재생되는 모든 자막을 번역해 원문 옆에 표시합니다. |
| 🤖 **AI 번역** | ChatGPT, Claude, Gemini, DeepSeek 등 또는 내 컴퓨터의 모델(Ollama, LM Studio). |
| 🎞️ **자막 슬라이드** | 재생 막대가 나타나면 자막이 올라가고 사라지면 내려옵니다. uosc, mpv 기본 OSC, ModernZ 등과 작동합니다. |
| 🗂️ **자막 브라우저** | 트랙의 모든 줄을 보여 주는 별도 창: 재생을 따라가고, 검색하고, 두 번 클릭해 이동하며, 두 번째 언어를 나란히 보여 줍니다. |
| 🎨 **설정 메뉴** | 모든 설정을 플레이어 안에서: 여러 메뉴 테마, 30개 이상의 색상 테마, 34개 인터페이스 언어. |

호버 번역과 자동 번역은 계정 없이 작동합니다. 기본 서비스(MyMemory)는 무료이며 키가 필요 없습니다.

## 📸 스크린샷

| | |
|---|---|
| ![상세 모드](../../assets/screenshots/detailed-mode.png)<br>**상세 모드** | ![단어 선택](../../assets/screenshots/word-selection.png)<br>**단어 선택** |
| ![자동 번역](../../assets/screenshots/auto-translation.png)<br>**자동 번역** | ![자막 슬라이드](../../assets/screenshots/subtitle-slide.png)<br>**자막 슬라이드** |
| ![자막 브라우저](../../assets/screenshots/subtitle-browser.png)<br>**자막 브라우저** | ![설정 메뉴](../../assets/screenshots/settings-menu.png)<br>**설정 메뉴** |
| ![모든 옵션을 플레이어에서](../../assets/screenshots/settings-menu-hover.png)<br>**모든 옵션을 플레이어에서** | ![환영 창](../../assets/screenshots/welcome-window.png)<br>**환영 창** |

## 🚀 설치

**mpv 0.41 이상**을 설치한 뒤 [Releases](../../../../releases) 페이지의 설치 프로그램을 사용하세요:

| 시스템 | 다운로드 | 실행 |
|---|---|---|
| Windows | `install-windows.zip` | `.bat` 두 번 클릭 |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

설치 프로그램은 mpv 설정 폴더를 찾고(Windows에서는 휴대용 mpv도. 여러 개면 물어봅니다) 최신 ESH를 받아 설치합니다. **업데이트하려면 다시 실행하세요**. 설정은 유지됩니다(새 설정은 물어본 뒤에만 추가). 없는 선택 프로그램과 설치 방법도 알려 줍니다. 플레이어에서도 업데이트할 수 있습니다: **Alt+m, 업데이트**. `--check`(Windows: `-Check`)를 붙이면 업데이트 확인만 합니다. 자세한 내용은 [Installation](../Installation.md).

<details>
<summary><b>직접 설치</b></summary>

<br>

이 저장소의 `scripts`와 `script-opts` 폴더를 mpv 설정 폴더에 복사하세요:

| 시스템 | 설정 폴더 |
|---|---|
| Windows | `%APPDATA%\mpv\` (또는 `mpv.exe` 옆의 `portable_config`) |
| Linux / macOS | `~/.config/mpv/` |

`scripts/esh/` 폴더와 `script-opts/esh.conf`는 이 이름을 유지해야 합니다.

</details>

ESH는 번역 서비스에 `curl`로 접속합니다(Windows 10/11과 macOS에 내장, Linux에서는 패키지 관리자로 설치).

<details>
<summary><b>선택 추가 프로그램</b></summary>

<br>

| 용도 | 필요한 것 |
|---|---|
| 자막 브라우저 창 | Python 3과 `pywebview`(`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| 영상에 포함된 글꼴, 나뉜 문장 잇기, 자막 브라우저의 비 Matroska 트랙 | `ffmpeg`와 `ffprobe` |
| 단어 소리 내어 읽기 | `PATH`의 `mpv` 또는 `ffplay` |

시스템별 자세한 내용은 [Installation](../Installation.md)에 있습니다.

</details>

## ⚡ 빠른 시작

1. mpv를 실행하세요. 작은 **환영 창**이 **원본 언어**(자막 언어 또는 `auto`)와 **대상 언어**를 묻습니다. 그런 다음 **완료**를 누르세요.
2. 자막이 있는 영상을 재생하고 단어 위에 포인터를 올려 두세요.
3. 언제든 `Alt+m`을 눌러 설정 메뉴를 여세요.

### 기본 키

| 동작 | 키 |
|---|---|
| 자막을 웹사이트에서 열기 | `c` |
| 자동 번역 켜기 / 끄기 | `Alt+t` |
| 호버 번역 켜기 / 끄기 | `Alt+h` |
| 상세 모드 켜기 / 끄기 | `Alt+d` |
| 설정 메뉴 | `Alt+m` |
| 자막 브라우저 | `Alt+b` |
| 자막 복사 | `Ctrl+Alt+c` |
| 번역 복사 | `Ctrl+Shift+c` |
| 단어를 웹사이트에서 열기 | 단어 왼쪽 클릭 |
| 구절 번역 후 열기 | `Ctrl` + 단어 위로 끌기 |
| 단어 저장 | 단어 가운데 클릭 |
| 상세 모드: 읽어 주기 | 단어 오른쪽 클릭 |

모든 키는 메뉴의 **단축키**에서 바꾸거나 끌 수 있습니다.

## 🔒 개인정보

자막 텍스트와 가리킨 단어는 선택한 번역 서비스로 전송됩니다(로컬 AI 모델이면 컴퓨터에 남습니다). API 키는 `esh.conf`에 평문으로 저장되므로 이 파일을 공유하지 마세요. 자세히: [Privacy and security](../Privacy-and-security.md).

## 📚 문서

그 밖의 모든 내용(모든 설정, 번역 서비스, AI 설정, 문제 해결)은 [문서](../Home.md)에 있습니다.

## 🤖 AI 사용 고지

이 프로젝트는 **전부 AI가 작성**했고 **사람이 테스트**했습니다. 2024년 무료 ChatGPT 모델로 시작해 2026년 ChatGPT(Sol 5.6)로 다시 작성했고, 이후 Claude(Sonnet 5.5, Opus 5.5, Fable 5.2)로 개발하고 있습니다. 가끔 거친 부분이 있을 수 있으니 발견하면 issue를 남겨 주세요.

## 🙏 감사의 말

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): 상세 모드의 영감(여러 사전이 있는 스크롤 팝업, 발음, 오프라인 사전, 저장한 단어).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): 암기 카드와, ESH가 저장한 단어를 보내는 부가 기능.
- [**PotPlayer**](https://potplayer.daum.net/): 자막 슬라이드와 자막 브라우저의 영감.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): 메뉴의 모양과 미끄러짐은 이를 본떴습니다.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): 아이디어, 의견, 테스트.

## 📄 라이선스

ESH는 [GNU General Public License v3.0](../../LICENSE)으로 배포되는 자유 소프트웨어입니다.
