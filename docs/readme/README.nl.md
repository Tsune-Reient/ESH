<div align="center">

# ESH

**Uitgebreide ondertitelhulp voor [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · **Nederlands** · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Vertaal ondertitels terwijl je kijkt: wijs een woord aan, vertaal elke regel of open er een op je favoriete website.

<sub>Vertaald door AI; de Engelse README is leidend. De gelinkte documentatie is in het Engels.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Vertaling bij aanwijzen" width="720">

</div>

---

## ✨ Functies

| | |
|---|---|
| 🖱️ **Vertaling bij aanwijzen** | Laat de aanwijzer op een woord rusten en een pop-up toont de vertaling. De video kan pauzeren terwijl je leest. |
| 📖 **Gedetailleerde modus** | Een optionele uitgebreidere pop-up: fonetiek, woordenboeklemma’s, definities, voorbeelden. Laat het woord uitspreken. |
| 💾 **Woorden opslaan** | Eén klik voegt een woord, de vertalingen en de ondertitelregel toe aan een TSV-lijst en desgewenst een kaart met geluid en schermafbeelding aan Anki. |
| 🔤 **Click-a-Word** | Klik op een woord om het te openen in een vertaler of woordenboek (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge en meer). |
| ✂️ **Woordselectie** | Houd Ctrl ingedrukt en sleep over meerdere woorden om een zinsdeel direct te vertalen; loslaten opent het in de browser. |
| 🌐 **Zoeken in browser** | Eén toets stuurt de huidige ondertitel naar een vertaalsite en pauzeert de video terwijl je leest. |
| 🔁 **Automatische vertaling** | Elke ondertitel wordt tijdens het afspelen vertaald en naast het origineel getoond. |
| 🤖 **AI-vertaling** | ChatGPT, Claude, Gemini, DeepSeek en anderen, of een model op je eigen computer (Ollama, LM Studio). |
| 🎞️ **Ondertitelschuif** | Ondertitels schuiven omhoog als de afspeelbalk verschijnt en omlaag als die verdwijnt. Werkt met uosc, de eigen OSC van mpv, ModernZ en meer. |
| 🗂️ **Ondertitelbrowser** | Een apart venster met alle regels van een spoor: volgt het afspelen, zoekt, springt bij dubbelklik en toont een tweede taal ernaast. |
| 🎨 **Instellingenmenu** | Alles stel je in de speler in: meerdere menuthema’s, meer dan 30 kleurthema’s en 34 interfacetalen. |

Hover en automatische vertaling werken in de speler zonder account: de standaarddienst (MyMemory) is gratis en zonder sleutel.

## 📸 Schermafbeeldingen

| | |
|---|---|
| ![Gedetailleerde modus](../../assets/screenshots/detailed-mode.png)<br>**Gedetailleerde modus** | ![Woordselectie](../../assets/screenshots/word-selection.png)<br>**Woordselectie** |
| ![Automatische vertaling](../../assets/screenshots/auto-translation.png)<br>**Automatische vertaling** | ![Ondertitelschuif](../../assets/screenshots/subtitle-slide.png)<br>**Ondertitelschuif** |
| ![Ondertitelbrowser](../../assets/screenshots/subtitle-browser.png)<br>**Ondertitelbrowser** | ![Instellingenmenu](../../assets/screenshots/settings-menu.png)<br>**Instellingenmenu** |
| ![Alle opties in de speler](../../assets/screenshots/settings-menu-hover.png)<br>**Alle opties in de speler** | ![Welkomstvenster](../../assets/screenshots/welcome-window.png)<br>**Welkomstvenster** |

## 🚀 Installeren

Installeer **mpv 0.41 of nieuwer** en gebruik dan het installatieprogramma van de pagina [Releases](../../../../releases):

| Systeem | Downloaden | Uitvoeren |
|---|---|---|
| Windows | `install-windows.zip` | dubbelklik op de `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Het installatieprogramma vindt je mpv-configuratiemap (op Windows ook een draagbare mpv; bij meerdere vraagt het), downloadt de nieuwste ESH en installeert die. **Voer het opnieuw uit om bij te werken**; je instellingen blijven behouden (nieuwe worden pas na een vraag toegevoegd). Het meldt ook welke optionele programma’s ontbreken en hoe je ze installeert. Bijwerken kan ook vanuit de speler: **Alt+m, Bijwerken**. Met `--check` (Windows: `-Check`) wordt alleen op updates gecontroleerd. Meer in [Installation](../Installation.md).

<details>
<summary><b>Handmatig installeren</b></summary>

<br>

Kopieer de mappen `scripts` en `script-opts` uit deze repository naar je mpv-configuratiemap:

| Systeem | Configuratiemap |
|---|---|
| Windows | `%APPDATA%\mpv\` (of `portable_config` naast `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

De map `scripts/esh/` en `script-opts/esh.conf` moeten deze namen houden.

</details>

ESH bereikt vertaaldiensten via `curl` (ingebouwd in Windows 10/11 en macOS; installeer het op Linux met je pakketbeheerder).

<details>
<summary><b>Optionele extra’s</b></summary>

<br>

| Waarvoor | Nodig |
|---|---|
| Venster van de ondertitelbrowser | Python 3 en `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Lettertypen in de video, gesplitste zinnen samenvoegen, niet-Matroska-sporen in de ondertitelbrowser | `ffmpeg` en `ffprobe` |
| Een woord voorlezen | `mpv` of `ffplay` in je `PATH` |

Alle details per systeem staan in [Installation](../Installation.md).

</details>

## ⚡ Snel aan de slag

1. Start mpv. Een klein **welkomstvenster** vraagt de **brontaal** (de taal van de ondertitels, of `auto`) en de **doeltaal**; druk daarna op **Klaar**.
2. Speel een video met ondertitels af en laat de aanwijzer op een woord rusten.
3. Druk op elk moment op `Alt+m` om het instellingenmenu te openen.

### Standaardtoetsen

| Actie | Toets |
|---|---|
| De ondertitel op een website openen | `c` |
| Automatische vertaling aan / uit | `Alt+t` |
| Hover-vertaling aan / uit | `Alt+h` |
| Detailmodus aan / uit | `Alt+d` |
| Instellingenmenu | `Alt+m` |
| Ondertitelbrowser | `Alt+b` |
| De ondertitel kopiëren | `Ctrl+Alt+c` |
| Vertaling kopiëren | `Ctrl+Shift+c` |
| Een woord op een website openen | linksklik op het woord |
| Een zinsdeel vertalen en openen | `Ctrl` + over de woorden slepen |
| Het woord opslaan | middelklik op het woord |
| Detailmodus: voorlezen | rechtsklik op het woord |

Elke toets kun je wijzigen of uitzetten in het menu onder **Sneltoetsen**.

## 🔒 Privacy

Ondertiteltekst en aangewezen woorden gaan naar de gekozen vertaaldienst (of blijven met een lokaal model op je computer). API-sleutels staan als leesbare tekst in `esh.conf`, deel dat bestand dus niet. Details: [Privacy and security](../Privacy-and-security.md).

## 📚 Documentatie

Al het overige (alle instellingen, vertaaldiensten, AI instellen, problemen oplossen) staat in de [documentatie](../Home.md).

## 🤖 Over AI

Dit project is **volledig door AI geschreven** en **door mensen getest**. Het begon in 2024 met een gratis ChatGPT-model, werd in 2026 herschreven met ChatGPT (Sol 5.6) en sindsdien ontwikkeld met Claude (Sonnet 5.5, Opus 5.5 en Fable 5.2). Reken op af en toe een ruw randje en open een issue als je er een vindt.

## 🙏 Met dank aan

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): de inspiratie voor de detailmodus (de schuifbare pop-up met meerdere woordenboeken, uitspraak, offline woordenboeken en opgeslagen woorden).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): flashcards en de add-on waarmee ESH opgeslagen woorden verstuurt.
- [**PotPlayer**](https://potplayer.daum.net/): de inspiratie voor het schuiven van ondertitels en de ondertitelbrowser.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): het uiterlijk en schuiven van de menu’s is hierop gebaseerd.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): ideeën, feedback en testen.

## 📄 Licentie

ESH is vrije software onder de [GNU General Public License v3.0](../../LICENSE).
