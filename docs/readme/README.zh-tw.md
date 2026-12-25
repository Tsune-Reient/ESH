<div align="center">

# ESH

**適用於 [mpv](https://mpv.io) 的進階字幕助手**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · **繁體中文**

邊看邊翻譯字幕：指向單字、翻譯每一句，或在喜愛的網站開啟字幕。

<sub>本文由 AI 翻譯，以英文版 README 為準。連結的文件為英文。</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="懸停翻譯" width="720">

</div>

---

## ✨ 功能

| | |
|---|---|
| 🖱️ **懸停翻譯** | 將游標停在單字上，彈出視窗即顯示翻譯。閱讀時影片可暫停。 |
| 📖 **詳細模式** | 可選的詳細視窗：音標、詞典條目、釋義、例句，還能朗讀單字。 |
| 💾 **儲存單字** | 按一下即可將單字、翻譯和字幕行加入 TSV 清單，也可將附音訊和截圖的卡片加入 Anki。 |
| 🔤 **Click-a-Word** | 點按單字即可在翻譯器或詞典中開啟（Google、DeepL、Linguee、Wiktionary、Oxford、Cambridge 等）。 |
| ✂️ **選詞** | 按住 Ctrl 拖過多個單字即時翻譯片語，放開後在瀏覽器中開啟。 |
| 🌐 **在瀏覽器中搜尋** | 一個按鍵將目前字幕送到翻譯網站，並在閱讀時暫停影片。 |
| 🔁 **自動翻譯** | 播放時翻譯每一句字幕，並顯示在原文旁。 |
| 🤖 **AI 翻譯** | 使用 ChatGPT、Claude、Gemini、DeepSeek 等，或自己電腦上的模型（Ollama、LM Studio）。 |
| 🎞️ **字幕滑動** | 播放列出現時字幕上移，隱藏時下移。支援 uosc、mpv 內建 OSC、ModernZ 等。 |
| 🗂️ **字幕瀏覽器** | 獨立視窗列出字幕軌的每一行：跟隨播放、搜尋、按兩下跳轉，並可並排顯示第二語言。 |
| 🎨 **設定選單** | 一切都在播放器內設定：多種選單主題、30 多種配色和 34 種介面語言。 |

懸停翻譯和自動翻譯無需帳號即可使用：預設服務（MyMemory）免費且不需金鑰。

## 📸 螢幕截圖

| | |
|---|---|
| ![詳細模式](../../assets/screenshots/detailed-mode.png)<br>**詳細模式** | ![選詞](../../assets/screenshots/word-selection.png)<br>**選詞** |
| ![自動翻譯](../../assets/screenshots/auto-translation.png)<br>**自動翻譯** | ![字幕滑動](../../assets/screenshots/subtitle-slide.png)<br>**字幕滑動** |
| ![字幕瀏覽器](../../assets/screenshots/subtitle-browser.png)<br>**字幕瀏覽器** | ![設定選單](../../assets/screenshots/settings-menu.png)<br>**設定選單** |
| ![所有選項都在播放器內](../../assets/screenshots/settings-menu-hover.png)<br>**所有選項都在播放器內** | ![歡迎視窗](../../assets/screenshots/welcome-window.png)<br>**歡迎視窗** |

## 🚀 安裝

先安裝 **mpv 0.41 或更新版本**，再使用 [Releases](../../../../releases) 頁面的安裝程式：

| 系統 | 下載 | 執行 |
|---|---|---|
| Windows | `install-windows.zip` | 按兩下 `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

安裝程式會找到 mpv 設定資料夾（Windows 上包含可攜版 mpv；有多個時會詢問），下載最新的 ESH 並安裝。**再次執行即可更新**；你的設定會保留（新設定詢問後才加入）。它也會指出缺少哪些選用程式及安裝方法。也可在播放器中更新：**Alt+m，更新**。加上 `--check`（Windows：`-Check`）則只檢查更新。詳見 [Installation](../Installation.md)。

<details>
<summary><b>手動安裝</b></summary>

<br>

將本儲存庫的 `scripts` 和 `script-opts` 資料夾複製到 mpv 設定資料夾：

| 系統 | 設定資料夾 |
|---|---|
| Windows | `%APPDATA%\mpv\` （或 `mpv.exe` 旁的 `portable_config`） |
| Linux / macOS | `~/.config/mpv/` |

`scripts/esh/` 資料夾和 `script-opts/esh.conf` 必須保持這些名稱。

</details>

ESH 透過 `curl` 連線翻譯服務（Windows 10/11 和 macOS 內建；Linux 請用套件管理器安裝）。

<details>
<summary><b>選用元件</b></summary>

<br>

| 用途 | 需要 |
|---|---|
| 字幕瀏覽器視窗 | Python 3 和 `pywebview`（`pip install pywebview`；Arch：`python-pywebview`；Debian/Ubuntu：`python3-webview`） |
| 影片內嵌字型、合併被拆開的句子、字幕瀏覽器中的非 Matroska 軌道 | `ffmpeg` 和 `ffprobe` |
| 朗讀單字 | `PATH` 中的 `mpv` 或 `ffplay` |

各系統的詳細說明見 [Installation](../Installation.md)。

</details>

## ⚡ 快速開始

1. 啟動 mpv。小型**歡迎視窗**會詢問**來源語言**（字幕語言，或 `auto`）和**目標語言**，然後按 **完成**。
2. 播放有字幕的影片，將游標停在單字上。
3. 隨時按 `Alt+m` 開啟設定選單。

### 預設按鍵

| 操作 | 按鍵 |
|---|---|
| 在網站中開啟字幕 | `c` |
| 開啟 / 關閉自動翻譯 | `Alt+t` |
| 開啟 / 關閉懸停翻譯 | `Alt+h` |
| 開啟 / 關閉詳細模式 | `Alt+d` |
| 設定選單 | `Alt+m` |
| 字幕瀏覽器 | `Alt+b` |
| 複製字幕 | `Ctrl+Alt+c` |
| 複製譯文 | `Ctrl+Shift+c` |
| 在網站中開啟單字 | 左鍵點按單字 |
| 翻譯並開啟片語 | `Ctrl` + 拖過單字 |
| 儲存單字 | 中鍵點按單字 |
| 詳細模式：朗讀 | 右鍵點按單字 |

所有按鍵都可在選單的**快捷鍵**中變更或停用。

## 🔒 隱私

字幕文字和指向的單字會傳送到你選擇的翻譯服務（使用本機模型則留在電腦上）。API 金鑰以純文字存在 `esh.conf` 中，請勿分享該檔案。詳見：[Privacy and security](../Privacy-and-security.md)。

## 📚 文件

其他內容（所有設定、翻譯服務、AI 設定、疑難排解）見[文件](../Home.md)。

## 🤖 AI 使用聲明

本專案**完全由 AI 撰寫**，並**由真人測試**。始於 2024 年的免費 ChatGPT 模型，2026 年以 ChatGPT（Sol 5.6）重寫，之後以 Claude（Sonnet 5.5、Opus 5.5 和 Fable 5.2）開發。偶爾可能有瑕疵，如有發現請開 issue。

## 🙏 致謝

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): 詳細模式的靈感來源（可捲動的多詞典視窗、發音、離線詞典和單字儲存）。
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): 記憶卡片，以及 ESH 傳送單字所用的附加元件。
- [**PotPlayer**](https://potplayer.daum.net/): 字幕滑動和字幕瀏覽器的靈感來源。
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): 選單的外觀和滑動以它為藍本。
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): 點子、回饋與測試。

## 📄 授權

ESH 是依 [GNU General Public License v3.0](../../LICENSE) 發布的自由軟體。
