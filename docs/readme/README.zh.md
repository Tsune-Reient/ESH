<div align="center">

# ESH

**适用于 [mpv](https://mpv.io) 的增强字幕助手**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · **简体中文** · [繁體中文](README.zh-tw.md)

边看边翻译字幕：指向单词、翻译每一句，或在喜欢的网站打开字幕。

<sub>本文由 AI 翻译，以英文版 README 为准。链接的文档为英文。</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="悬停翻译" width="720">

</div>

---

## ✨ 功能

| | |
|---|---|
| 🖱️ **悬停翻译** | 将指针停在单词上，弹窗即显示翻译。阅读时视频可暂停。 |
| 📖 **详细模式** | 可选的详细弹窗：音标、词典条目、释义、例句，还能朗读单词。 |
| 💾 **保存单词** | 点一下即可将单词、翻译和字幕行加入 TSV 列表，也可将带音频和截图的卡片加入 Anki。 |
| 🔤 **Click-a-Word** | 点击单词即可在翻译器或词典中打开（Google、DeepL、Linguee、Wiktionary、Oxford、Cambridge 等）。 |
| ✂️ **选词** | 按住 Ctrl 拖过多个单词实时翻译短语，松开后在浏览器中打开。 |
| 🌐 **在浏览器中搜索** | 一个按键将当前字幕发送到翻译网站，并在阅读时暂停视频。 |
| 🔁 **自动翻译** | 播放时翻译每一句字幕，并显示在原文旁边。 |
| 🤖 **AI 翻译** | 使用 ChatGPT、Claude、Gemini、DeepSeek 等，或自己电脑上的模型（Ollama、LM Studio）。 |
| 🎞️ **字幕滑动** | 播放栏出现时字幕上移，隐藏时下移。支持 uosc、mpv 自带 OSC、ModernZ 等。 |
| 🗂️ **字幕浏览器** | 独立窗口列出字幕轨的每一行：跟随播放、搜索、双击跳转，并可并排显示第二语言。 |
| 🎨 **设置菜单** | 一切都在播放器内设置：多种菜单主题、30 多种配色和 34 种界面语言。 |

悬停翻译和自动翻译无需账号即可使用：默认服务（MyMemory）免费且无需密钥。

## 📸 截图

| | |
|---|---|
| ![详细模式](../../assets/screenshots/detailed-mode.png)<br>**详细模式** | ![选词](../../assets/screenshots/word-selection.png)<br>**选词** |
| ![自动翻译](../../assets/screenshots/auto-translation.png)<br>**自动翻译** | ![字幕滑动](../../assets/screenshots/subtitle-slide.png)<br>**字幕滑动** |
| ![字幕浏览器](../../assets/screenshots/subtitle-browser.png)<br>**字幕浏览器** | ![设置菜单](../../assets/screenshots/settings-menu.png)<br>**设置菜单** |
| ![所有选项都在播放器内](../../assets/screenshots/settings-menu-hover.png)<br>**所有选项都在播放器内** | ![欢迎窗口](../../assets/screenshots/welcome-window.png)<br>**欢迎窗口** |

## 🚀 安装

先安装 **mpv 0.41 或更高版本**，再使用 [Releases](../../../../releases) 页面的安装程序：

| 系统 | 下载 | 运行 |
|---|---|---|
| Windows | `install-windows.zip` | 双击 `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

安装程序会找到 mpv 配置文件夹（Windows 上包括便携版 mpv；有多个时会询问），下载最新的 ESH 并安装。**再次运行即可更新**；你的设置会保留（新设置询问后才添加）。它还会指出缺少哪些可选程序及安装方法。也可在播放器中更新：**Alt+m，更新**。加上 `--check`（Windows：`-Check`）则只检查更新。详见 [Installation](../Installation.md)。

<details>
<summary><b>手动安装</b></summary>

<br>

将本仓库的 `scripts` 和 `script-opts` 文件夹复制到 mpv 配置文件夹：

| 系统 | 配置文件夹 |
|---|---|
| Windows | `%APPDATA%\mpv\` （或 `mpv.exe` 旁的 `portable_config`） |
| Linux / macOS | `~/.config/mpv/` |

`scripts/esh/` 文件夹和 `script-opts/esh.conf` 必须保持这些名称。

</details>

ESH 通过 `curl` 访问翻译服务（Windows 10/11 和 macOS 内置；Linux 请用包管理器安装）。

<details>
<summary><b>可选组件</b></summary>

<br>

| 用途 | 需要 |
|---|---|
| 字幕浏览器窗口 | Python 3 和 `pywebview`（`pip install pywebview`；Arch：`python-pywebview`；Debian/Ubuntu：`python3-webview`） |
| 视频内嵌字体、合并被拆开的句子、字幕浏览器中的非 Matroska 轨道 | `ffmpeg` 和 `ffprobe` |
| 朗读单词 | `PATH` 中的 `mpv` 或 `ffplay` |

各系统的详细说明见 [Installation](../Installation.md)。

</details>

## ⚡ 快速开始

1. 启动 mpv。小型**欢迎窗口**会询问**源语言**（字幕语言，或 `auto`）和**目标语言**，然后按 **完成**。
2. 播放带字幕的视频，将指针停在单词上。
3. 随时按 `Alt+m` 打开设置菜单。

### 默认按键

| 操作 | 按键 |
|---|---|
| 在网站中打开字幕 | `c` |
| 开启 / 关闭自动翻译 | `Alt+t` |
| 开启 / 关闭悬停翻译 | `Alt+h` |
| 开启 / 关闭详细模式 | `Alt+d` |
| 设置菜单 | `Alt+m` |
| 字幕浏览器 | `Alt+b` |
| 复制字幕 | `Ctrl+Alt+c` |
| 复制译文 | `Ctrl+Shift+c` |
| 在网站中打开单词 | 左键点击单词 |
| 翻译并打开短语 | `Ctrl` + 拖过单词 |
| 保存单词 | 中键点击单词 |
| 详细模式：朗读 | 右键点击单词 |

所有按键都可在菜单的**快捷键**中更改或关闭。

## 🔒 隐私

字幕文本和指向的单词会发送到你选择的翻译服务（使用本地模型则留在电脑上）。API 密钥以明文保存在 `esh.conf` 中，请勿分享该文件。详见：[Privacy and security](../Privacy-and-security.md)。

## 📚 文档

其他内容（所有设置、翻译服务、AI 配置、故障排除）见[文档](../Home.md)。

## 🤖 AI 使用声明

本项目**完全由 AI 编写**，并**由真人测试**。始于 2024 年的免费 ChatGPT 模型，2026 年用 ChatGPT（Sol 5.6）重写，此后用 Claude（Sonnet 5.5、Opus 5.5 和 Fable 5.2）开发。偶尔可能有瑕疵，如有发现请提交 issue。

## 🙏 致谢

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): 详细模式的灵感来源（可滚动的多词典弹窗、发音、离线词典和单词保存）。
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): 记忆卡片，以及 ESH 发送单词所用的插件。
- [**PotPlayer**](https://potplayer.daum.net/): 字幕滑动和字幕浏览器的灵感来源。
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): 菜单的外观和滑动以它为蓝本。
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): 点子、反馈和测试。

## 📄 许可证

ESH 是依据 [GNU General Public License v3.0](../../LICENSE) 发布的自由软件。
