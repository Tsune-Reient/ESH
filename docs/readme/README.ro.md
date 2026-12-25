<div align="center">

# ESH

**Asistent extins de subtitrări pentru [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · **Română** · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Traduceți subtitrările în timp ce vizionați: indicați un cuvânt, traduceți fiecare replică sau deschideți una pe site-ul preferat.

<sub>Tradus de IA; README-ul în engleză este cel de referință. Documentația legată este în engleză.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Traducere la trecerea cursorului" width="720">

</div>

---

## ✨ Funcții

| | |
|---|---|
| 🖱️ **Traducere la trecerea cursorului** | Țineți cursorul pe un cuvânt și o fereastră arată traducerea. Videoclipul se poate opri cât citiți. |
| 📖 **Mod detaliat** | O fereastră opțională mai bogată: fonetică, articole de dicționar, definiții, exemple. Ascultați cuvântul. |
| 💾 **Salvarea cuvintelor** | Un clic adaugă un cuvânt, traducerile și replica într-o listă TSV și, dacă doriți, un card cu sunet și captură în Anki. |
| 🔤 **Click-a-Word** | Faceți clic pe un cuvânt pentru a-l deschide într-un traducător sau dicționar (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge și altele). |
| ✂️ **Selectarea cuvintelor** | Țineți Ctrl și trageți peste mai multe cuvinte pentru a traduce expresia pe loc; eliberați pentru a o deschide în browser. |
| 🌐 **Caută în browser** | O tastă trimite subtitrarea curentă la un site de traducere și oprește videoclipul cât citiți. |
| 🔁 **Traducere automată** | Fiecare subtitrare este tradusă în timpul redării și afișată lângă original. |
| 🤖 **Traducere cu IA** | ChatGPT, Claude, Gemini, DeepSeek și altele sau un model pe calculatorul dumneavoastră (Ollama, LM Studio). |
| 🎞️ **Glisarea subtitrărilor** | Subtitrările urcă atunci când apare bara de redare și coboară când se ascunde. Funcționează cu uosc, OSC-ul mpv, ModernZ și altele. |
| 🗂️ **Browser de subtitrări** | O fereastră separată cu toate replicile unei piste: urmărește redarea, caută, sare la dublu clic și arată alături a doua limbă. |
| 🎨 **Meniul de setări** | Totul se configurează în player: mai multe teme de meniu, peste 30 de teme de culori și 34 de limbi de interfață. |

Traducerea la trecerea cursorului și cea automată merg fără cont: serviciul implicit (MyMemory) este gratuit și nu cere cheie.

## 📸 Capturi de ecran

| | |
|---|---|
| ![Mod detaliat](../../assets/screenshots/detailed-mode.png)<br>**Mod detaliat** | ![Selectarea cuvintelor](../../assets/screenshots/word-selection.png)<br>**Selectarea cuvintelor** |
| ![Traducere automată](../../assets/screenshots/auto-translation.png)<br>**Traducere automată** | ![Glisarea subtitrărilor](../../assets/screenshots/subtitle-slide.png)<br>**Glisarea subtitrărilor** |
| ![Browser de subtitrări](../../assets/screenshots/subtitle-browser.png)<br>**Browser de subtitrări** | ![Meniul de setări](../../assets/screenshots/settings-menu.png)<br>**Meniul de setări** |
| ![Toate opțiunile în player](../../assets/screenshots/settings-menu-hover.png)<br>**Toate opțiunile în player** | ![Fereastra de bun venit](../../assets/screenshots/welcome-window.png)<br>**Fereastra de bun venit** |

## 🚀 Instalare

Instalați **mpv 0.41 sau mai nou**, apoi folosiți programul de instalare de pe pagina [Releases](../../../../releases):

| Sistem | Descărcare | Rulare |
|---|---|---|
| Windows | `install-windows.zip` | dublu clic pe `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Programul de instalare găsește dosarul de configurare mpv (pe Windows și un mpv portabil; dacă sunt mai multe, întreabă), descarcă cel mai nou ESH și îl instalează. **Rulați-l din nou pentru actualizare**; setările se păstrează (cele noi se adaugă doar după întrebare). Spune și ce programe opționale lipsesc și cum se instalează. Puteți actualiza și din player: **Alt+m, Actualizare**. Cu `--check` (Windows: `-Check`) doar caută actualizări. Detalii în [Installation](../Installation.md).

<details>
<summary><b>Instalare manuală</b></summary>

<br>

Copiați dosarele `scripts` și `script-opts` din acest depozit în dosarul de configurare mpv:

| Sistem | Dosar de configurare |
|---|---|
| Windows | `%APPDATA%\mpv\` (sau `portable_config` lângă `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Dosarul `scripts/esh/` și fișierul `script-opts/esh.conf` trebuie să păstreze aceste nume.

</details>

ESH apelează `curl` pentru serviciile de traducere (inclus în Windows 10/11 și macOS; pe Linux instalați-l cu managerul de pachete).

<details>
<summary><b>Suplimente opționale</b></summary>

<br>

| Pentru | Aveți nevoie de |
|---|---|
| Fereastra browserului de subtitrări | Python 3 și `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Fonturi incluse în video, unirea propozițiilor rupte, piste non-Matroska în browserul de subtitrări | `ffmpeg` și `ffprobe` |
| Citirea unui cuvânt | `mpv` sau `ffplay` în `PATH` |

Toate detaliile pentru fiecare sistem sunt în [Installation](../Installation.md).

</details>

## ⚡ Început rapid

1. Porniți mpv. O mică **fereastră de bun venit** cere **limba sursă** (a subtitrărilor sau `auto`) și **limba țintă**; apoi apăsați **Gata**.
2. Redați un videoclip cu subtitrări și țineți cursorul pe un cuvânt.
3. Apăsați `Alt+m` oricând pentru a deschide meniul de setări.

### Taste implicite

| Acțiune | Tastă |
|---|---|
| Deschide subtitrarea pe un site | `c` |
| Traducere automată pornit / oprit | `Alt+t` |
| Traducere la trecere pornit / oprit | `Alt+h` |
| Mod detaliat pornit / oprit | `Alt+d` |
| Meniul de setări | `Alt+m` |
| Browser de subtitrări | `Alt+b` |
| Copiază subtitrarea | `Ctrl+Alt+c` |
| Copiază traducerea | `Ctrl+Shift+c` |
| Deschide un cuvânt pe un site | clic stânga pe cuvânt |
| Traduce și deschide o expresie | `Ctrl` + tragere peste cuvinte |
| Salvează cuvântul | clic pe mijloc pe cuvânt |
| Mod detaliat: citește cu voce tare | clic dreapta pe cuvânt |

Orice tastă poate fi schimbată sau dezactivată din meniu, la **Comenzi rapide**.

## 🔒 Confidențialitate

Textul subtitrărilor și cuvintele indicate sunt trimise serviciului ales (sau rămân pe calculator cu un model local). Cheile API sunt păstrate ca text simplu în `esh.conf`, deci nu distribuiți acel fișier. Detalii: [Privacy and security](../Privacy-and-security.md).

## 📚 Documentație

Restul (toate setările, serviciile de traducere, configurarea IA, depanarea) este în [documentație](../Home.md).

## 🤖 Declarație privind IA

Acest proiect a fost **scris integral de IA** și **testat de oameni**. A început în 2024 cu un model ChatGPT gratuit, a fost rescris în 2026 cu ChatGPT (Sol 5.6) și de atunci este dezvoltat cu Claude (Sonnet 5.5, Opus 5.5 și Fable 5.2). Pot apărea mici asperități; deschideți un issue dacă găsiți una.

## 🙏 Mulțumiri

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): inspirația pentru modul detaliat (fereastra derulabilă cu mai multe dicționare, pronunție, dicționare offline și cuvinte salvate).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): cartonașe de învățare și extensia prin care ESH trimite cuvintele salvate.
- [**PotPlayer**](https://potplayer.daum.net/): inspirația pentru glisarea subtitrărilor și browserul de subtitrări.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): aspectul și glisarea meniurilor îl au ca model.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): idei, păreri și testare.

## 📄 Licență

ESH este software liber sub [GNU General Public License v3.0](../../LICENSE).
