<div align="center">

# ESH

**Udvidet undertekstassistent til [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · **Dansk** · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Oversæt undertekster, mens du ser: peg på et ord, oversæt hver replik, eller åbn den på din yndlingsside.

<sub>Oversat af AI; den engelske README er den gældende. Den linkede dokumentation er på engelsk.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Oversættelse ved peg" width="720">

</div>

---

## ✨ Funktioner

| | |
|---|---|
| 🖱️ **Oversættelse ved peg** | Hold markøren over et ord, og en boble viser oversættelsen. Videoen kan holde pause, mens du læser. |
| 📖 **Detaljetilstand** | Et valgfrit, mere udførligt vindue: lydskrift, ordbogsopslag, definitioner, eksempler. Få ordet læst op. |
| 💾 **Gem ord** | Ét klik føjer et ord, dets oversættelser og underteksten til en TSV-liste og, hvis du vil, et kort med lyd og skærmbillede til Anki. |
| 🔤 **Click-a-Word** | Klik på et ord for at åbne det i en oversætter eller ordbog (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge m.fl.). |
| ✂️ **Ordmarkering** | Hold Ctrl nede, og træk hen over flere ord for at oversætte en vending løbende; slip for at åbne den i en browser. |
| 🌐 **Søg i browser** | Én tast sender den aktuelle undertekst til et oversættelsessite og sætter videoen på pause, mens du læser. |
| 🔁 **Automatisk oversættelse** | Hver undertekst oversættes under afspilningen og vises ved siden af originalen. |
| 🤖 **AI-oversættelse** | ChatGPT, Claude, Gemini, DeepSeek m.fl. eller en model på din egen computer (Ollama, LM Studio). |
| 🎞️ **Undertekstglidning** | Underteksterne løftes, når afspilningslinjen vises, og sænkes, når den skjules. Virker med uosc, mpv's egen OSC, ModernZ m.fl. |
| 🗂️ **Undertekstbrowser** | Et separat vindue med alle replikker i et spor: følger afspilningen, søger, springer ved dobbeltklik og viser et andet sprog ved siden af. |
| 🎨 **Indstillingsmenu** | Alt indstilles inde i afspilleren: flere menutemaer, over 30 farvetemaer og 34 grænsefladesprog. |

Hover og automatisk oversættelse virker i afspilleren uden konto: standardtjenesten (MyMemory) er gratis og kræver ingen nøgle.

## 📸 Skærmbilleder

| | |
|---|---|
| ![Detaljetilstand](../../assets/screenshots/detailed-mode.png)<br>**Detaljetilstand** | ![Ordmarkering](../../assets/screenshots/word-selection.png)<br>**Ordmarkering** |
| ![Automatisk oversættelse](../../assets/screenshots/auto-translation.png)<br>**Automatisk oversættelse** | ![Undertekstglidning](../../assets/screenshots/subtitle-slide.png)<br>**Undertekstglidning** |
| ![Undertekstbrowser](../../assets/screenshots/subtitle-browser.png)<br>**Undertekstbrowser** | ![Indstillingsmenu](../../assets/screenshots/settings-menu.png)<br>**Indstillingsmenu** |
| ![Alle indstillinger i afspilleren](../../assets/screenshots/settings-menu-hover.png)<br>**Alle indstillinger i afspilleren** | ![Velkomstvindue](../../assets/screenshots/welcome-window.png)<br>**Velkomstvindue** |

## 🚀 Installation

Installer **mpv 0.41 eller nyere**, og brug derefter installationsprogrammet fra siden [Releases](../../../../releases):

| System | Hent | Kør |
|---|---|---|
| Windows | `install-windows.zip` | dobbeltklik på `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Installationsprogrammet finder din mpv-konfigurationsmappe (på Windows også en bærbar mpv; er der flere, spørger det), henter den nyeste ESH og installerer den. **Kør det igen for at opdatere**; dine indstillinger bevares (nye tilføjes kun efter at have spurgt). Det fortæller også, hvilke valgfrie programmer der mangler, og hvordan de installeres. Du kan også opdatere fra afspilleren: **Alt+m, Opdatering**. Med `--check` (Windows: `-Check`) søges kun efter opdateringer. Mere i [Installation](../Installation.md).

<details>
<summary><b>Manuel installation</b></summary>

<br>

Kopiér mapperne `scripts` og `script-opts` fra dette repository til din mpv-konfigurationsmappe:

| System | Konfigurationsmappe |
|---|---|
| Windows | `%APPDATA%\mpv\` (eller `portable_config` ved siden af `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Mappen `scripts/esh/` og filen `script-opts/esh.conf` skal beholde disse navne.

</details>

ESH kalder `curl` for at nå oversættelsestjenester (indbygget i Windows 10/11 og macOS; på Linux installeres det med pakkehåndteringen).

<details>
<summary><b>Valgfrie tilføjelser</b></summary>

<br>

| Til | Du skal bruge |
|---|---|
| Undertekstbrowserens vindue | Python 3 og `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Skrifttyper indlejret i videoen, samling af delte sætninger, ikke-Matroska-spor i undertekstbrowseren | `ffmpeg` og `ffprobe` |
| Oplæsning af et ord | `mpv` eller `ffplay` i din `PATH` |

Alle detaljer for hvert system står i [Installation](../Installation.md).

</details>

## ⚡ Kom hurtigt i gang

1. Start mpv. Et lille **velkomstvindue** spørger om **kildesprog** (underteksternes sprog, eller `auto`) og **målsprog**; tryk så på **Færdig**.
2. Afspil en video med undertekster, og hold markøren over et ord.
3. Tryk på `Alt+m` når som helst for at åbne indstillingsmenuen.

### Standardtaster

| Handling | Tast |
|---|---|
| Åbn underteksten på et website | `c` |
| Automatisk oversættelse til / fra | `Alt+t` |
| Hover-oversættelse til / fra | `Alt+h` |
| Detaljeret tilstand til / fra | `Alt+d` |
| Indstillingsmenu | `Alt+m` |
| Undertekstbrowser | `Alt+b` |
| Kopiér underteksten | `Ctrl+Alt+c` |
| Kopiér oversættelsen | `Ctrl+Shift+c` |
| Åbn et ord på et website | venstreklik på ordet |
| Oversæt og åbn en vending | `Ctrl` + træk hen over ordene |
| Gem ordet | midterklik på ordet |
| Detaljeret tilstand: læs op | højreklik på ordet |

Alle taster kan ændres eller slås fra i menuen under **Genvejstaster**.

## 🔒 Privatliv

Underteksttekst og ord, du peger på, sendes til den valgte oversættelsestjeneste (eller bliver på din computer med en lokal AI-model). API-nøgler gemmes som ren tekst i `esh.conf`, så del ikke den fil. Detaljer: [Privacy and security](../Privacy-and-security.md).

## 📚 Dokumentation

Alt andet (alle indstillinger, oversættelsestjenester, AI-opsætning, fejlfinding) står i [dokumentationen](../Home.md).

## 🤖 Oplysning om AI

Projektet er **skrevet udelukkende af AI** og **testet af mennesker**. Det begyndte i 2024 med en gratis ChatGPT-model, blev omskrevet i 2026 med ChatGPT (Sol 5.6) og er siden udviklet med Claude (Sonnet 5.5, Opus 5.5 og Fable 5.2). Forvent lejlighedsvise skønhedsfejl, og opret gerne en issue, hvis du finder en.

## 🙏 Tak til

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): inspirationen til detaljeret tilstand (det rullende vindue med flere ordbøger, udtale, offlineordbøger og gemte ord).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): huskekort og tilføjelsen, som ESH sender gemte ord igennem.
- [**PotPlayer**](https://potplayer.daum.net/): inspirationen til undertekstglidningen og undertekstbrowseren.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): menuernes udseende og glidning er bygget efter den.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): idéer, feedback og test.

## 📄 Licens

ESH er fri software udgivet under [GNU General Public License v3.0](../../LICENSE).
