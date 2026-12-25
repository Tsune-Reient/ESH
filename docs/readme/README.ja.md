<div align="center">

# ESH

**[mpv](https://mpv.io) 向けの拡張字幕ヘルパー**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · **日本語** · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

見ながら字幕を翻訳：単語を指す、すべての行を翻訳する、お気に入りのサイトで行を開く。

<sub>AI による翻訳です。正本は英語版 README で、リンク先のドキュメントは英語です。</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="ホバー翻訳" width="720">

</div>

---

## ✨ 機能

| | |
|---|---|
| 🖱️ **ホバー翻訳** | 単語にポインターを置くと、ポップアップに訳が表示されます。読む間は動画を一時停止できます。 |
| 📖 **詳細モード** | 任意で使える詳しいポップアップ：発音記号、辞書の項目、定義、例文。単語の読み上げもできます。 |
| 💾 **単語の保存** | ワンクリックで単語・訳・字幕の行を TSV の一覧に追加し、必要なら音声とスクリーンショット付きのカードを Anki に追加します。 |
| 🔤 **Click-a-Word** | 単語をクリックすると翻訳サイトや辞書で開きます（Google、DeepL、Linguee、Wiktionary、Oxford、Cambridge など）。 |
| ✂️ **単語選択** | Ctrl を押しながら複数の単語をドラッグすると、その場で訳し、離すとブラウザで開きます。 |
| 🌐 **ブラウザで検索** | キー一つで現在の字幕を翻訳サイトに送り、読む間は動画を一時停止します。 |
| 🔁 **自動翻訳** | 再生に合わせてすべての字幕を翻訳し、原文の横に表示します。 |
| 🤖 **AI 翻訳** | ChatGPT、Claude、Gemini、DeepSeek など、または自分のパソコン上のモデル（Ollama、LM Studio）。 |
| 🎞️ **字幕スライド** | 再生バーが出ると字幕が上がり、隠れると下がります。uosc、mpv 標準の OSC、ModernZ などで動作します。 |
| 🗂️ **字幕ブラウザ** | トラックの全行を一覧する別ウィンドウ：再生に追従し、検索でき、ダブルクリックで移動し、第二言語を並べて表示します。 |
| 🎨 **設定メニュー** | すべてプレーヤー内で設定できます：複数のメニューテーマ、30 以上の配色、34 の表示言語。 |

ホバー翻訳と自動翻訳はアカウントなしでプレーヤー内で動きます。既定のサービス（MyMemory）は無料でキー不要です。

## 📸 スクリーンショット

| | |
|---|---|
| ![詳細モード](../../assets/screenshots/detailed-mode.png)<br>**詳細モード** | ![単語選択](../../assets/screenshots/word-selection.png)<br>**単語選択** |
| ![自動翻訳](../../assets/screenshots/auto-translation.png)<br>**自動翻訳** | ![字幕スライド](../../assets/screenshots/subtitle-slide.png)<br>**字幕スライド** |
| ![字幕ブラウザ](../../assets/screenshots/subtitle-browser.png)<br>**字幕ブラウザ** | ![設定メニュー](../../assets/screenshots/settings-menu.png)<br>**設定メニュー** |
| ![すべての設定がプレーヤー内に](../../assets/screenshots/settings-menu-hover.png)<br>**すべての設定がプレーヤー内に** | ![ようこそウィンドウ](../../assets/screenshots/welcome-window.png)<br>**ようこそウィンドウ** |

## 🚀 インストール

**mpv 0.41 以降**をインストールしてから、[Releases](../../../../releases) ページのインストーラーを使います：

| システム | ダウンロード | 実行 |
|---|---|---|
| Windows | `install-windows.zip` | `.bat` をダブルクリック |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

インストーラーは mpv の設定フォルダーを探し（Windows ではポータブル版も。複数あれば確認します）、最新の ESH をダウンロードして導入します。**更新するにはもう一度実行してください**。設定は保持されます（新しい項目は確認してから追加します）。不足している任意のプログラムとその入れ方も表示します。プレーヤーからも更新できます：**Alt+m、更新**。`--check`（Windows は `-Check`）を付けると更新の確認だけを行います。詳しくは [Installation](../Installation.md)。

<details>
<summary><b>手動インストール</b></summary>

<br>

このリポジトリの `scripts` と `script-opts` フォルダーを mpv の設定フォルダーにコピーします：

| システム | 設定フォルダー |
|---|---|
| Windows | `%APPDATA%\mpv\` （または `mpv.exe` の隣の `portable_config`） |
| Linux / macOS | `~/.config/mpv/` |

`scripts/esh/` フォルダーと `script-opts/esh.conf` はこの名前のままにしてください。

</details>

ESH は翻訳サービスへの接続に `curl` を使います（Windows 10/11 と macOS には同梱。Linux ではパッケージマネージャーで導入してください）。

<details>
<summary><b>任意の追加ソフト</b></summary>

<br>

| 用途 | 必要なもの |
|---|---|
| 字幕ブラウザのウィンドウ | Python 3 と `pywebview`（`pip install pywebview`。Arch: `python-pywebview`、Debian/Ubuntu: `python3-webview`） |
| 動画に埋め込まれたフォント、分割された文の結合、字幕ブラウザでの Matroska 以外のトラック | `ffmpeg` と `ffprobe` |
| 単語の読み上げ | `PATH` 上の `mpv` または `ffplay` |

各システムの詳細は [Installation](../Installation.md) にあります。

</details>

## ⚡ クイックスタート

1. mpv を起動します。小さな**ようこそウィンドウ**で**元の言語**（字幕の言語、または `auto`）と**訳す言語**を選び、**完了** を押します。
2. 字幕付きの動画を再生し、単語にポインターを置きます。
3. `Alt+m` でいつでも設定メニューを開けます。

### 既定のキー

| 操作 | キー |
|---|---|
| 字幕をウェブサイトで開く | `c` |
| 自動翻訳のオン / オフ | `Alt+t` |
| ホバー翻訳のオン / オフ | `Alt+h` |
| 詳細モードのオン / オフ | `Alt+d` |
| 設定メニュー | `Alt+m` |
| 字幕ブラウザ | `Alt+b` |
| 字幕をコピー | `Ctrl+Alt+c` |
| 翻訳をコピー | `Ctrl+Shift+c` |
| 単語をウェブサイトで開く | 単語を左クリック |
| フレーズを訳して開く | `Ctrl` + 単語をドラッグ |
| 単語を保存 | 単語を中クリック |
| 詳細モード：読み上げ | 単語を右クリック |

どのキーもメニューの **キー割り当て** で変更・無効化できます。

## 🔒 プライバシー

字幕の文章と指した単語は、選んだ翻訳サービスに送信されます（ローカル AI モデルならパソコン内に留まります）。API キーは `esh.conf` に平文で保存されるため、このファイルは共有しないでください。詳細：[Privacy and security](../Privacy-and-security.md)。

## 📚 ドキュメント

その他すべて（全設定、翻訳サービス、AI の設定、トラブル対処）は[ドキュメント](../Home.md)にあります。

## 🤖 AI の利用について

このプロジェクトは**すべて AI が書き**、**人間がテスト**しています。2024 年に無料の ChatGPT モデルで始まり、2026 年に ChatGPT（Sol 5.6）で書き直され、以後は Claude（Sonnet 5.5、Opus 5.5、Fable 5.2）で開発しています。粗い部分があるかもしれません。見つけたら issue を立ててください。

## 🙏 謝辞

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): 詳細モードの着想元（複数辞書のスクロール式ポップアップ、発音、オフライン辞書、単語の保存）。
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): 暗記カードと、ESH が保存した単語を送るアドオン。
- [**PotPlayer**](https://potplayer.daum.net/): 字幕スライドと字幕ブラウザの着想元。
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): メニューの外観とスライドの手本。
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): アイデア、意見、テスト。

## 📄 ライセンス

ESH は [GNU General Public License v3.0](../../LICENSE) で公開されるフリーソフトウェアです。
