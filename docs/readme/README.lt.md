<div align="center">

# ESH

**Išplėstinis subtitrų pagalbininkas, skirtas [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · **Lietuvių** · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Verskite subtitrus žiūrėdami: nukreipkite žymeklį į žodį, verskite kiekvieną eilutę arba atverkite ją mėgstamoje svetainėje.

<sub>Išversta DI; pagrindinis yra angliškas README. Susieta dokumentacija yra anglų kalba.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Vertimas užvedus" width="720">

</div>

---

## ✨ Galimybės

| | |
|---|---|
| 🖱️ **Vertimas užvedus** | Palaikykite žymeklį ant žodžio ir iššokantis langelis parodys vertimą. Skaitant vaizdo įrašas gali būti pristabdytas. |
| 📖 **Išsamus režimas** | Pasirenkamas išsamesnis langelis: tarimas, žodyno straipsniai, apibrėžimai, pavyzdžiai. Žodį galima išklausyti. |
| 💾 **Žodžių išsaugojimas** | Vienas spustelėjimas prideda žodį, jo vertimus ir subtitrų eilutę į TSV sąrašą, o panorėjus – kortelę su garsu ir ekrano kopija į Anki. |
| 🔤 **Click-a-Word** | Spustelėkite žodį, kad atvertumėte jį vertėjuje ar žodyne (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge ir kt.). |
| ✂️ **Žodžių pasirinkimas** | Laikydami Ctrl vilkite per kelis žodžius: frazė verčiama iškart, o atleidus atveriama naršyklėje. |
| 🌐 **Ieškoti naršyklėje** | Vienas klavišas išsiunčia dabartinį subtitrą į vertimo svetainę ir pristabdo vaizdą, kol skaitote. |
| 🔁 **Automatinis vertimas** | Kiekvienas subtitras verčiamas atkūrimo metu ir rodomas šalia originalo. |
| 🤖 **DI vertimas** | ChatGPT, Claude, Gemini, DeepSeek ir kiti arba modelis jūsų kompiuteryje (Ollama, LM Studio). |
| 🎞️ **Subtitrų slydimas** | Subtitrai pakyla, kai atsiranda atkūrimo juosta, ir nusileidžia, kai ji pasislepia. Veikia su uosc, paties mpv OSC, ModernZ ir kt. |
| 🗂️ **Subtitrų naršyklė** | Atskiras langas su visomis takelio eilutėmis: seka atkūrimą, ieško, peršoka dukart spustelėjus ir šalia rodo antrą kalbą. |
| 🎨 **Nustatymų meniu** | Viskas nustatoma grotuve: kelios meniu temos, daugiau kaip 30 spalvų temų ir 34 sąsajos kalbos. |

Vertimas užvedus ir automatinis vertimas veikia be paskyros: numatytoji paslauga (MyMemory) nemokama ir nereikalauja rakto.

## 📸 Ekrano kopijos

| | |
|---|---|
| ![Išsamus režimas](../../assets/screenshots/detailed-mode.png)<br>**Išsamus režimas** | ![Žodžių pasirinkimas](../../assets/screenshots/word-selection.png)<br>**Žodžių pasirinkimas** |
| ![Automatinis vertimas](../../assets/screenshots/auto-translation.png)<br>**Automatinis vertimas** | ![Subtitrų slydimas](../../assets/screenshots/subtitle-slide.png)<br>**Subtitrų slydimas** |
| ![Subtitrų naršyklė](../../assets/screenshots/subtitle-browser.png)<br>**Subtitrų naršyklė** | ![Nustatymų meniu](../../assets/screenshots/settings-menu.png)<br>**Nustatymų meniu** |
| ![Visos parinktys grotuve](../../assets/screenshots/settings-menu-hover.png)<br>**Visos parinktys grotuve** | ![Pasveikinimo langas](../../assets/screenshots/welcome-window.png)<br>**Pasveikinimo langas** |

## 🚀 Diegimas

Įdiekite **mpv 0.41 ar naujesnę** versiją ir naudokite diegimo programą iš puslapio [Releases](../../../../releases):

| Sistema | Atsisiųsti | Paleisti |
|---|---|---|
| Windows | `install-windows.zip` | dukart spustelėkite `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Diegimo programa randa mpv nustatymų aplanką (Windows sistemoje ir nešiojamąjį mpv; jei jų keli, paklausia), atsisiunčia naujausią ESH ir įdiegia. **Norėdami atnaujinti, paleiskite ją dar kartą**; nustatymai išlieka (nauji pridedami tik paklausus). Ji taip pat praneša, kurių pasirenkamų programų trūksta ir kaip jas įdiegti. Atnaujinti galima ir iš grotuvo: **Alt+m, Atnaujinimas**. Su `--check` (Windows: `-Check`) tik tikrinami atnaujinimai. Daugiau: [Installation](../Installation.md).

<details>
<summary><b>Diegimas rankiniu būdu</b></summary>

<br>

Nukopijuokite šios saugyklos aplankus `scripts` ir `script-opts` į mpv nustatymų aplanką:

| Sistema | Nustatymų aplankas |
|---|---|
| Windows | `%APPDATA%\mpv\` (arba `portable_config` šalia `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Aplanko `scripts/esh/` ir failo `script-opts/esh.conf` pavadinimai turi likti tokie.

</details>

ESH vertimo paslaugas pasiekia per `curl` (yra Windows 10/11 ir macOS; Linux sistemoje įdiekite paketų tvarkytuve).

<details>
<summary><b>Pasirenkami priedai</b></summary>

<br>

| Kam | Ko reikia |
|---|---|
| Subtitrų naršyklės langas | Python 3 ir `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Vaizdo įraše įterpti šriftai, perskeltų sakinių sujungimas, ne Matroska takeliai subtitrų naršyklėje | `ffmpeg` ir `ffprobe` |
| Žodžio skaitymas balsu | `mpv` arba `ffplay` kelyje `PATH` |

Išsami informacija apie kiekvieną sistemą: [Installation](../Installation.md).

</details>

## ⚡ Greita pradžia

1. Paleiskite mpv. Mažas **pasveikinimo langas** paklaus **originalo kalbos** (subtitrų kalbos arba `auto`) ir **vertimo kalbos**; tada spauskite **Atlikta**.
2. Paleiskite vaizdo įrašą su subtitrais ir palaikykite žymeklį ant žodžio.
3. Bet kada spauskite `Alt+m`, kad atvertumėte nustatymų meniu.

### Numatytieji klavišai

| Veiksmas | Klavišas |
|---|---|
| Atverti subtitrą svetainėje | `c` |
| Automatinis vertimas įj. / išj. | `Alt+t` |
| Vertimas užvedus įj. / išj. | `Alt+h` |
| Išsamusis režimas įj. / išj. | `Alt+d` |
| Nustatymų meniu | `Alt+m` |
| Subtitrų naršyklė | `Alt+b` |
| Kopijuoti subtitrą | `Ctrl+Alt+c` |
| Kopijuoti vertimą | `Ctrl+Shift+c` |
| Atverti žodį svetainėje | kairysis spustelėjimas ant žodžio |
| Išversti ir atverti frazę | `Ctrl` + vilkti per žodžius |
| Išsaugoti žodį | vidurinis spustelėjimas ant žodžio |
| Išsamusis režimas: perskaityti | dešinysis spustelėjimas ant žodžio |

Kiekvieną klavišą galima pakeisti ar išjungti meniu skiltyje **Klavišų priskyrimai**.

## 🔒 Privatumas

Subtitrų tekstas ir pažymėti žodžiai siunčiami pasirinktai vertimo paslaugai (arba lieka kompiuteryje naudojant vietinį modelį). API raktai faile `esh.conf` saugomi atviru tekstu, todėl šio failo neplatinkite. Išsamiau: [Privacy and security](../Privacy-and-security.md).

## 📚 Dokumentacija

Visa kita (visi nustatymai, vertimo paslaugos, DI parengimas, trikčių šalinimas) – [dokumentacijoje](../Home.md).

## 🤖 Apie DI naudojimą

Projektą **visiškai parašė DI**, o **išbandė žmonės**. Jis pradėtas 2024 m. su nemokamu ChatGPT modeliu, 2026 m. perrašytas su ChatGPT (Sol 5.6) ir nuo tada kuriamas su Claude (Sonnet 5.5, Opus 5.5 ir Fable 5.2). Gali pasitaikyti netobulumų; radę sukurkite issue.

## 🙏 Padėkos

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): įkvėpė išsamųjį režimą (slenkamas langelis su keliais žodynais, tarimas, žodynai neprisijungus ir išsaugoti žodžiai).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): mokymosi kortelės ir priedas, per kurį ESH siunčia išsaugotus žodžius.
- [**PotPlayer**](https://potplayer.daum.net/): įkvėpė subtitrų slinkimą ir subtitrų naršyklę.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): pagal jį sukurta meniu išvaizda ir slinkimas.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): idėjos, atsiliepimai ir testavimas.

## 📄 Licencija

ESH yra laisvoji programa pagal [GNU General Public License v3.0](../../LICENSE).
