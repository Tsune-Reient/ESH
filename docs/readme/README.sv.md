<div align="center">

# ESH

**Utökad undertexthjälp för [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · **Svenska** · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Översätt undertexter medan du tittar: peka på ett ord, översätt varje replik eller öppna en på din favoritsajt.

<sub>Översatt av AI; den engelska README-filen gäller. Länkad dokumentation är på engelska.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Översättning vid pekning" width="720">

</div>

---

## ✨ Funktioner

| | |
|---|---|
| 🖱️ **Översättning vid pekning** | Håll pekaren över ett ord så visar en ruta översättningen. Videon kan pausas medan du läser. |
| 📖 **Detaljläge** | En valfri, fylligare ruta: ljudskrift, ordboksartiklar, definitioner, exempel. Få ordet uppläst. |
| 💾 **Spara ord** | Ett klick lägger till ett ord, dess översättningar och undertextraden i en TSV-lista och, om du vill, ett kort med ljud och skärmbild i Anki. |
| 🔤 **Click-a-Word** | Klicka på ett ord för att öppna det i en översättare eller ordbok (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge med flera). |
| ✂️ **Ordmarkering** | Håll Ctrl och dra över flera ord för att översätta en fras direkt; släpp för att öppna den i webbläsaren. |
| 🌐 **Sök i webbläsare** | En tangent skickar aktuell undertext till en översättningssajt och pausar videon medan du läser. |
| 🔁 **Automatisk översättning** | Varje undertext översätts under uppspelningen och visas bredvid originalet. |
| 🤖 **AI-översättning** | ChatGPT, Claude, Gemini, DeepSeek med flera, eller en modell på din egen dator (Ollama, LM Studio). |
| 🎞️ **Undertextglidning** | Undertexterna höjs när uppspelningsraden visas och sänks när den döljs. Fungerar med uosc, mpv:s egen OSC, ModernZ med flera. |
| 🗂️ **Undertextsbläddrare** | Ett separat fönster med alla rader i ett spår: följer uppspelningen, söker, hoppar vid dubbelklick och visar ett andra språk bredvid. |
| 🎨 **Inställningsmeny** | Allt ställs in i spelaren: flera menyteman, över 30 färgteman och 34 gränssnittsspråk. |

Hovring och automatisk översättning fungerar i spelaren utan konto: standardtjänsten (MyMemory) är gratis och kräver ingen nyckel.

## 📸 Skärmbilder

| | |
|---|---|
| ![Detaljläge](../../assets/screenshots/detailed-mode.png)<br>**Detaljläge** | ![Ordmarkering](../../assets/screenshots/word-selection.png)<br>**Ordmarkering** |
| ![Automatisk översättning](../../assets/screenshots/auto-translation.png)<br>**Automatisk översättning** | ![Undertextglidning](../../assets/screenshots/subtitle-slide.png)<br>**Undertextglidning** |
| ![Undertextsbläddrare](../../assets/screenshots/subtitle-browser.png)<br>**Undertextsbläddrare** | ![Inställningsmeny](../../assets/screenshots/settings-menu.png)<br>**Inställningsmeny** |
| ![Alla val i spelaren](../../assets/screenshots/settings-menu-hover.png)<br>**Alla val i spelaren** | ![Välkomstfönster](../../assets/screenshots/welcome-window.png)<br>**Välkomstfönster** |

## 🚀 Installation

Installera **mpv 0.41 eller senare** och använd sedan installationsprogrammet från sidan [Releases](../../../../releases):

| System | Hämta | Kör |
|---|---|---|
| Windows | `install-windows.zip` | dubbelklicka på `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Installationsprogrammet hittar din mpv-konfigurationsmapp (på Windows även en portabel mpv; finns flera frågar det), hämtar senaste ESH och installerar. **Kör det igen för att uppdatera**; dina inställningar behålls (nya läggs till först efter en fråga). Det talar också om vilka valfria program som saknas och hur de installeras. Du kan även uppdatera från spelaren: **Alt+m, Uppdatering**. Med `--check` (Windows: `-Check`) söker det bara efter uppdateringar. Mer i [Installation](../Installation.md).

<details>
<summary><b>Installera för hand</b></summary>

<br>

Kopiera mapparna `scripts` och `script-opts` från det här arkivet till din mpv-konfigurationsmapp:

| System | Konfigurationsmapp |
|---|---|
| Windows | `%APPDATA%\mpv\` (eller `portable_config` bredvid `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Mappen `scripts/esh/` och filen `script-opts/esh.conf` måste behålla dessa namn.

</details>

ESH anropar `curl` för att nå översättningstjänster (ingår i Windows 10/11 och macOS; installera via pakethanteraren på Linux).

<details>
<summary><b>Valfria tillägg</b></summary>

<br>

| Till | Du behöver |
|---|---|
| Undertextbläddrarens fönster | Python 3 och `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Typsnitt inbäddade i videon, sammanfogning av delade meningar, spår utanför Matroska i undertextbläddraren | `ffmpeg` och `ffprobe` |
| Uppläsning av ett ord | `mpv` eller `ffplay` i `PATH` |

Alla detaljer för varje system finns i [Installation](../Installation.md).

</details>

## ⚡ Snabbstart

1. Starta mpv. Ett litet **välkomstfönster** frågar efter **källspråk** (undertexternas språk, eller `auto`) och **målspråk**; tryck sedan på **Klart**.
2. Spela en video med undertexter och håll pekaren över ett ord.
3. Tryck `Alt+m` när som helst för att öppna inställningsmenyn.

### Standardtangenter

| Åtgärd | Tangent |
|---|---|
| Öppna undertexten på en webbplats | `c` |
| Automatisk översättning på / av | `Alt+t` |
| Hovringsöversättning på / av | `Alt+h` |
| Detaljerat läge på / av | `Alt+d` |
| Inställningsmeny | `Alt+m` |
| Undertextsbläddrare | `Alt+b` |
| Kopiera undertexten | `Ctrl+Alt+c` |
| Kopiera översättningen | `Ctrl+Shift+c` |
| Öppna ett ord på en webbplats | vänsterklick på ordet |
| Översätt och öppna en fras | `Ctrl` + dra över orden |
| Spara ordet | mittenklick på ordet |
| Detaljerat läge: läs upp | högerklick på ordet |

Alla tangenter kan ändras eller stängas av i menyn under **Kortkommandon**.

## 🔒 Integritet

Undertexttext och utpekade ord skickas till den valda översättningstjänsten (eller stannar på datorn med en lokal modell). API-nycklar sparas som klartext i `esh.conf`, så dela inte den filen. Detaljer: [Privacy and security](../Privacy-and-security.md).

## 📚 Dokumentation

Allt övrigt (alla inställningar, översättningstjänster, AI-konfiguration, felsökning) finns i [dokumentationen](../Home.md).

## 🤖 Om AI

Projektet är **helt skrivet av AI** och **testat av människor**. Det började 2024 med en gratis ChatGPT-modell, skrevs om 2026 med ChatGPT (Sol 5.6) och har sedan utvecklats med Claude (Sonnet 5.5, Opus 5.5 och Fable 5.2). Räkna med en och annan skavank och öppna gärna en issue om du hittar någon.

## 🙏 Tack till

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): inspirationen till detaljerat läge (den rullbara rutan med flera ordböcker, uttal, offlineordböcker och sparade ord).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): glosekort och tillägget som ESH skickar sparade ord genom.
- [**PotPlayer**](https://potplayer.daum.net/): inspirationen till undertextglidningen och undertextbläddraren.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): menyernas utseende och glidning har den som förebild.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): idéer, återkoppling och testning.

## 📄 Licens

ESH är fri programvara under [GNU General Public License v3.0](../../LICENSE).
