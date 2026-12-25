<div align="center">

# ESH

**Rozšířený pomocník s titulky pro [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · **Čeština** · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Překládejte titulky při sledování: ukažte na slovo, překládejte každou repliku nebo ji otevřete na oblíbeném webu.

<sub>Přeloženo umělou inteligencí; rozhodující je anglické README. Odkazovaná dokumentace je v angličtině.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Překlad při najetí" width="720">

</div>

---

## ✨ Funkce

| | |
|---|---|
| 🖱️ **Překlad při najetí** | Podržte ukazatel na slově a ve vyskakovacím okně se zobrazí překlad. Video se může při čtení pozastavit. |
| 📖 **Podrobný režim** | Volitelné bohatší okno: výslovnost, slovníková hesla, definice, příklady. Slovo si můžete nechat přečíst. |
| 💾 **Ukládání slov** | Jedno kliknutí přidá slovo, jeho překlady a řádek titulků do seznamu TSV a podle přání i kartu se zvukem a snímkem obrazovky do Anki. |
| 🔤 **Click-a-Word** | Kliknutím na slovo ho otevřete v překladači nebo slovníku (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge a další). |
| ✂️ **Výběr slov** | Podržte Ctrl a táhněte přes několik slov: fráze se překládá průběžně a po puštění se otevře v prohlížeči. |
| 🌐 **Hledat v prohlížeči** | Jedna klávesa pošle aktuální titulek na překladatelský web a po dobu čtení video pozastaví. |
| 🔁 **Automatický překlad** | Každý titulek se překládá během přehrávání a zobrazuje vedle originálu. |
| 🤖 **Překlad pomocí AI** | ChatGPT, Claude, Gemini, DeepSeek a další, nebo model ve vašem počítači (Ollama, LM Studio). |
| 🎞️ **Posun titulků** | Titulky se zvednou, když se objeví panel přehrávání, a klesnou, když zmizí. Funguje s uosc, vlastním OSC přehrávače mpv, ModernZ a dalšími. |
| 🗂️ **Prohlížeč titulků** | Samostatné okno se všemi řádky stopy: sleduje přehrávání, vyhledává, dvojklikem přeskočí na místo a zobrazí vedle druhý jazyk. |
| 🎨 **Nabídka nastavení** | Vše se nastavuje přímo v přehrávači: několik stylů nabídky, přes 30 barevných motivů a 34 jazyků rozhraní. |

Překlad po najetí a automatický překlad fungují v přehrávači bez účtu: výchozí služba (MyMemory) je zdarma a nevyžaduje klíč.

## 📸 Snímky obrazovky

| | |
|---|---|
| ![Podrobný režim](../../assets/screenshots/detailed-mode.png)<br>**Podrobný režim** | ![Výběr slov](../../assets/screenshots/word-selection.png)<br>**Výběr slov** |
| ![Automatický překlad](../../assets/screenshots/auto-translation.png)<br>**Automatický překlad** | ![Posun titulků](../../assets/screenshots/subtitle-slide.png)<br>**Posun titulků** |
| ![Prohlížeč titulků](../../assets/screenshots/subtitle-browser.png)<br>**Prohlížeč titulků** | ![Nabídka nastavení](../../assets/screenshots/settings-menu.png)<br>**Nabídka nastavení** |
| ![Všechny volby v přehrávači](../../assets/screenshots/settings-menu-hover.png)<br>**Všechny volby v přehrávači** | ![Uvítací okno](../../assets/screenshots/welcome-window.png)<br>**Uvítací okno** |

## 🚀 Instalace

Nainstalujte **mpv 0.41 nebo novější** a pak použijte instalátor ze stránky [Releases](../../../../releases):

| Systém | Stáhnout | Spustit |
|---|---|---|
| Windows | `install-windows.zip` | poklepejte na `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Instalátor najde konfigurační složku mpv (ve Windows i přenosné mpv; je-li jich víc, zeptá se), stáhne nejnovější ESH a nainstaluje ho. **Aktualizaci provedete dalším spuštěním**; nastavení zůstanou (nová se přidají až po dotazu). Také oznámí, které volitelné programy chybí a jak je nainstalovat. Aktualizovat lze i z přehrávače: **Alt+m, Aktualizace**. S `--check` (Windows: `-Check`) instalátor jen zkontroluje aktualizace. Více v [Installation](../Installation.md).

<details>
<summary><b>Ruční instalace</b></summary>

<br>

Zkopírujte složky `scripts` a `script-opts` z tohoto repozitáře do konfigurační složky mpv:

| Systém | Konfigurační složka |
|---|---|
| Windows | `%APPDATA%\mpv\` (nebo `portable_config` vedle `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Složka `scripts/esh/` a soubor `script-opts/esh.conf` musí tyto názvy zachovat.

</details>

ESH volá překladatelské služby přes `curl` (je součástí Windows 10/11 a macOS; v Linuxu ho nainstalujte správcem balíčků).

<details>
<summary><b>Volitelné doplňky</b></summary>

<br>

| K čemu | Co je potřeba |
|---|---|
| Okno prohlížeče titulků | Python 3 a `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Písma vložená ve videu, spojování rozdělených vět, stopy mimo Matroska v prohlížeči titulků | `ffmpeg` a `ffprobe` |
| Čtení slova nahlas | `mpv` nebo `ffplay` v `PATH` |

Podrobnosti pro každý systém najdete v [Installation](../Installation.md).

</details>

## ⚡ Rychlý start

1. Spusťte mpv. Malé **uvítací okno** se zeptá na **zdrojový jazyk** (jazyk titulků, nebo `auto`) a **cílový jazyk**; pak stiskněte **Hotovo**.
2. Pusťte video s titulky a podržte ukazatel na slově.
3. Nabídku nastavení otevřete kdykoli klávesou `Alt+m`.

### Výchozí klávesy

| Akce | Klávesa |
|---|---|
| Otevřít titulek na webu | `c` |
| Automatický překlad zap. / vyp. | `Alt+t` |
| Překlad po najetí zap. / vyp. | `Alt+h` |
| Podrobný režim zap. / vyp. | `Alt+d` |
| Nabídka nastavení | `Alt+m` |
| Prohlížeč titulků | `Alt+b` |
| Kopírovat titulek | `Ctrl+Alt+c` |
| Kopírovat překlad | `Ctrl+Shift+c` |
| Otevřít slovo na webu | kliknutí levým tlačítkem na slovo |
| Přeložit a otevřít frázi | `Ctrl` + tažení přes slova |
| Uložit slovo | kliknutí prostředním tlačítkem na slovo |
| Podrobný režim: přečíst nahlas | kliknutí pravým tlačítkem na slovo |

Každou klávesu lze změnit nebo vypnout v nabídce v části **Klávesové zkratky**.

## 🔒 Soukromí

Text titulků a slova pod ukazatelem se posílají zvolené překladatelské službě (nebo s místním modelem AI zůstávají v počítači). Klíče API jsou v `esh.conf` uloženy jako prostý text, proto tento soubor nesdílejte. Podrobnosti: [Privacy and security](../Privacy-and-security.md).

## 📚 Dokumentace

Vše ostatní (všechna nastavení, překladatelské služby, nastavení AI, řešení potíží) je v [dokumentaci](../Home.md).

## 🤖 O využití AI

Tento projekt je **celý napsaný umělou inteligencí** a **testovaný lidmi**. Začal v roce 2024 s bezplatným modelem ChatGPT, v roce 2026 byl přepsán s ChatGPT (Sol 5.6) a od té doby se vyvíjí s Claude (Sonnet 5.5, Opus 5.5 a Fable 5.2). Občas můžete narazit na nedokonalost; pokud ji najdete, založte issue.

## 🙏 Poděkování

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): inspirace pro podrobný režim (posuvné okno s více slovníky, výslovnost, offline slovníky a uložená slova).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): kartičky na učení a doplněk, přes který ESH posílá uložená slova.
- [**PotPlayer**](https://potplayer.daum.net/): inspirace pro posouvání titulků a prohlížeč titulků.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): podle něj vypadají a vysouvají se nabídky.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): nápady, zpětná vazba a testování.

## 📄 Licence

ESH je svobodný software vydaný pod [GNU General Public License v3.0](../../LICENSE).
