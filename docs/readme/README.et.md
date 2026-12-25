<div align="center">

# ESH

**Laiendatud subtiitriabiline [mpv](https://mpv.io) jaoks**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · **Eesti** · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Tõlgi subtiitreid vaatamise ajal: näita sõnale, tõlgi iga repliik või ava see oma lemmiklehel.

<sub>Tõlkinud tehisaru; aluseks on ingliskeelne README. Lingitud dokumentatsioon on inglise keeles.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Hõljutamise tõlge" width="720">

</div>

---

## ✨ Võimalused

| | |
|---|---|
| 🖱️ **Hõljutamise tõlge** | Hoia kursorit sõnal ja hüpikaken näitab tõlget. Video võib lugemise ajaks pausile jääda. |
| 📖 **Üksikasjalik režiim** | Valikuline põhjalikum aken: hääldus, sõnaraamatukirjed, definitsioonid, näited. Lase sõna ette lugeda. |
| 💾 **Sõnade salvestamine** | Üks klõps lisab sõna, selle tõlked ja subtiitrirea TSV-loendisse ning soovi korral heli ja kuvatõmmisega kaardi Ankisse. |
| 🔤 **Click-a-Word** | Klõpsa sõnal, et avada see tõlkijas või sõnaraamatus (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge jt). |
| ✂️ **Sõnavalik** | Hoia Ctrl all ja lohista üle mitme sõna, et fraasi kohe tõlkida; lahti lastes avaneb see brauseris. |
| 🌐 **Otsi brauseris** | Üks klahv saadab praeguse subtiitri tõlkelehele ja peatab video lugemise ajaks. |
| 🔁 **Automaattõlge** | Iga subtiiter tõlgitakse esituse ajal ja näidatakse originaali kõrval. |
| 🤖 **Tehisarutõlge** | ChatGPT, Claude, Gemini, DeepSeek jt või mudel sinu enda arvutis (Ollama, LM Studio). |
| 🎞️ **Subtiitrite libisemine** | Subtiitrid tõusevad, kui ilmub esitusriba, ja laskuvad, kui see peidetakse. Töötab uosc-i, mpv enda OSC, ModernZ jt-ga. |
| 🗂️ **Subtiitrite brauser** | Eraldi aken raja kõigi ridadega: järgib esitust, otsib, hüppab topeltklõpsuga ja näitab kõrval teist keelt. |
| 🎨 **Seadete menüü** | Kõike seadistatakse pleieris: mitu menüükujundust, üle 30 värviteema ja 34 liidese keelt. |

Hõljutustõlge ja automaattõlge töötavad pleieris ilma kontota: vaikimisi teenus (MyMemory) on tasuta ja võtmeta.

## 📸 Kuvatõmmised

| | |
|---|---|
| ![Üksikasjalik režiim](../../assets/screenshots/detailed-mode.png)<br>**Üksikasjalik režiim** | ![Sõnavalik](../../assets/screenshots/word-selection.png)<br>**Sõnavalik** |
| ![Automaattõlge](../../assets/screenshots/auto-translation.png)<br>**Automaattõlge** | ![Subtiitrite libisemine](../../assets/screenshots/subtitle-slide.png)<br>**Subtiitrite libisemine** |
| ![Subtiitrite brauser](../../assets/screenshots/subtitle-browser.png)<br>**Subtiitrite brauser** | ![Seadete menüü](../../assets/screenshots/settings-menu.png)<br>**Seadete menüü** |
| ![Kõik valikud pleieris](../../assets/screenshots/settings-menu-hover.png)<br>**Kõik valikud pleieris** | ![Tervitusaken](../../assets/screenshots/welcome-window.png)<br>**Tervitusaken** |

## 🚀 Paigaldamine

Paigalda **mpv 0.41 või uuem** ja kasuta siis paigaldajat lehelt [Releases](../../../../releases):

| Süsteem | Allalaadimine | Käivitamine |
|---|---|---|
| Windows | `install-windows.zip` | topeltklõps failil `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Paigaldaja leiab mpv seadete kausta (Windowsis ka kaasaskantava mpv; mitme korral küsib), laadib alla uusima ESH ja paigaldab selle. **Uuendamiseks käivita see uuesti**; seaded jäävad alles (uued lisatakse alles pärast küsimist). Samuti ütleb see, millised valikulised programmid puuduvad ja kuidas neid paigaldada. Uuendada saab ka pleierist: **Alt+m, Uuendamine**. Võtmega `--check` (Windows: `-Check`) otsitakse ainult uuendusi. Lähemalt: [Installation](../Installation.md).

<details>
<summary><b>Käsitsi paigaldamine</b></summary>

<br>

Kopeeri selle hoidla kaustad `scripts` ja `script-opts` oma mpv seadete kausta:

| Süsteem | Seadete kaust |
|---|---|
| Windows | `%APPDATA%\mpv\` (või `portable_config` faili `mpv.exe` kõrval) |
| Linux / macOS | `~/.config/mpv/` |

Kaust `scripts/esh/` ja fail `script-opts/esh.conf` peavad need nimed säilitama.

</details>

ESH kasutab tõlketeenusteni jõudmiseks `curl`-i (olemas Windows 10/11-s ja macOS-is; Linuxis paigalda paketihalduriga).

<details>
<summary><b>Valikulised lisad</b></summary>

<br>

| Milleks | Vaja on |
|---|---|
| Subtiitribrauseri aken | Python 3 ja `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Videosse põimitud fondid, poolitatud lausete liitmine, mitte-Matroska rajad subtiitribrauseris | `ffmpeg` ja `ffprobe` |
| Sõna ettelugemine | `mpv` või `ffplay` `PATH`-is |

Üksikasjad iga süsteemi kohta on lehel [Installation](../Installation.md).

</details>

## ⚡ Kiire algus

1. Käivita mpv. Väike **tervitusaken** küsib **lähtekeelt** (subtiitrite keel või `auto`) ja **sihtkeelt**; seejärel vajuta **Valmis**.
2. Esita subtiitritega video ja hoia kursorit sõnal.
3. Seadete menüü avad igal ajal klahviga `Alt+m`.

### Vaikeklahvid

| Tegevus | Klahv |
|---|---|
| Ava subtiiter veebilehel | `c` |
| Automaattõlge sisse / välja | `Alt+t` |
| Hõljutustõlge sisse / välja | `Alt+h` |
| Üksikasjalik režiim sisse / välja | `Alt+d` |
| Seadete menüü | `Alt+m` |
| Subtiitrite brauser | `Alt+b` |
| Kopeeri subtiiter | `Ctrl+Alt+c` |
| Kopeeri tõlge | `Ctrl+Shift+c` |
| Ava sõna veebilehel | vasakklõps sõnal |
| Tõlgi ja ava fraas | `Ctrl` + lohista üle sõnade |
| Salvesta sõna | keskklõps sõnal |
| Üksikasjalik režiim: loe ette | paremklõps sõnal |

Iga klahvi saab menüüs jaotises **Klahvisidumised** muuta või välja lülitada.

## 🔒 Privaatsus

Subtiitritekst ja näidatud sõnad saadetakse valitud tõlketeenusele (või jäävad kohaliku mudeliga sinu arvutisse). API-võtmed on failis `esh.conf` lihttekstina, ära seda faili jaga. Lähemalt: [Privacy and security](../Privacy-and-security.md).

## 📚 Dokumentatsioon

Kõik muu (seaded, tõlketeenused, tehisaru seadistamine, tõrkeotsing) on [dokumentatsioonis](../Home.md).

## 🤖 Tehisaru kasutamisest

Projekt on **täielikult tehisaru kirjutatud** ja **inimeste testitud**. See algas 2024. aastal tasuta ChatGPT mudeliga, kirjutati 2026. aastal ChatGPT-ga (Sol 5.6) ümber ja seda on sealt alates arendatud Claude'iga (Sonnet 5.5, Opus 5.5 ja Fable 5.2). Ette võib tulla konarusi; leides ava issue.

## 🙏 Tänud

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): üksikasjaliku režiimi eeskuju (keritav mitme sõnaraamatuga aken, hääldus, võrguühenduseta sõnaraamatud ja salvestatud sõnad).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): õppekaardid ja lisa, mille kaudu ESH saadab salvestatud sõnad.
- [**PotPlayer**](https://potplayer.daum.net/): subtiitrite liuglemise ja subtiitribrauseri eeskuju.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): menüüde välimus ja liikumine on tehtud selle järgi.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): ideed, tagasiside ja testimine.

## 📄 Litsents

ESH on vaba tarkvara litsentsiga [GNU General Public License v3.0](../../LICENSE).
