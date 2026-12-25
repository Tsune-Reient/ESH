<div align="center">

# ESH

**Paplašināts subtitru palīgs atskaņotājam [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · **Latviešu** · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Tulkojiet subtitrus skatīšanās laikā: norādiet uz vārdu, tulkojiet katru rindu vai atveriet to iecienītā vietnē.

<sub>Tulkojis MI; noteicošais ir angļu README. Saistītā dokumentācija ir angļu valodā.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Tulkošana uzvedinot" width="720">

</div>

---

## ✨ Iespējas

| | |
|---|---|
| 🖱️ **Tulkošana uzvedinot** | Paturiet rādītāju uz vārda, un uznirstošais logs parādīs tulkojumu. Lasīšanas laikā video var apturēt. |
| 📖 **Detalizētais režīms** | Izvēles plašāks logs: izruna, vārdnīcas šķirkļi, definīcijas, piemēri. Vārdu var noklausīties. |
| 💾 **Vārdu saglabāšana** | Viens klikšķis pievieno vārdu, tā tulkojumus un subtitru rindu TSV sarakstam un, ja vēlaties, kartīti ar skaņu un ekrānuzņēmumu Anki. |
| 🔤 **Click-a-Word** | Noklikšķiniet uz vārda, lai atvērtu to tulkotājā vai vārdnīcā (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge u.c.). |
| ✂️ **Vārdu atlase** | Turot Ctrl, velciet pār vairākiem vārdiem: frāze tiek tulkota uzreiz, bet atlaižot atveras pārlūkā. |
| 🌐 **Meklēt pārlūkā** | Viens taustiņš nosūta pašreizējo subtitru uz tulkošanas vietni un aptur video, kamēr lasāt. |
| 🔁 **Automātiskā tulkošana** | Katrs subtitrs tiek tulkots atskaņošanas laikā un parādīts blakus oriģinālam. |
| 🤖 **MI tulkošana** | ChatGPT, Claude, Gemini, DeepSeek un citi vai modelis jūsu datorā (Ollama, LM Studio). |
| 🎞️ **Subtitru slīdēšana** | Subtitri paceļas, kad parādās atskaņošanas josla, un nolaižas, kad tā paslēpjas. Darbojas ar uosc, paša mpv OSC, ModernZ u.c. |
| 🗂️ **Subtitru pārlūks** | Atsevišķs logs ar visām celiņa rindām: seko atskaņošanai, meklē, pārlec ar dubultklikšķi un blakus rāda otru valodu. |
| 🎨 **Iestatījumu izvēlne** | Viss iestatāms atskaņotājā: vairākas izvēlnes tēmas, vairāk nekā 30 krāsu tēmas un 34 saskarnes valodas. |

Tulkojums, uzvirzot rādītāju, un automātiskā tulkošana darbojas bez konta: noklusētais pakalpojums (MyMemory) ir bezmaksas un bez atslēgas.

## 📸 Ekrānuzņēmumi

| | |
|---|---|
| ![Detalizētais režīms](../../assets/screenshots/detailed-mode.png)<br>**Detalizētais režīms** | ![Vārdu atlase](../../assets/screenshots/word-selection.png)<br>**Vārdu atlase** |
| ![Automātiskā tulkošana](../../assets/screenshots/auto-translation.png)<br>**Automātiskā tulkošana** | ![Subtitru slīdēšana](../../assets/screenshots/subtitle-slide.png)<br>**Subtitru slīdēšana** |
| ![Subtitru pārlūks](../../assets/screenshots/subtitle-browser.png)<br>**Subtitru pārlūks** | ![Iestatījumu izvēlne](../../assets/screenshots/settings-menu.png)<br>**Iestatījumu izvēlne** |
| ![Visas iespējas atskaņotājā](../../assets/screenshots/settings-menu-hover.png)<br>**Visas iespējas atskaņotājā** | ![Sveiciena logs](../../assets/screenshots/welcome-window.png)<br>**Sveiciena logs** |

## 🚀 Instalēšana

Instalējiet **mpv 0.41 vai jaunāku** un izmantojiet instalētāju no lapas [Releases](../../../../releases):

| Sistēma | Lejupielāde | Palaišana |
|---|---|---|
| Windows | `install-windows.zip` | veiciet dubultklikšķi uz `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Instalētājs atrod mpv konfigurācijas mapi (Windows arī pārnēsājamo mpv; ja to ir vairāki, pajautā), lejupielādē jaunāko ESH un instalē to. **Lai atjauninātu, palaidiet to vēlreiz**; iestatījumi saglabājas (jaunus pievieno tikai pēc jautājuma). Tas arī pasaka, kuru izvēles programmu trūkst un kā tās instalēt. Atjaunināt var arī no atskaņotāja: **Alt+m, Atjaunināšana**. Ar `--check` (Windows: `-Check`) tikai meklē atjauninājumus. Vairāk: [Installation](../Installation.md).

<details>
<summary><b>Manuāla instalēšana</b></summary>

<br>

Nokopējiet šīs krātuves mapes `scripts` un `script-opts` savā mpv konfigurācijas mapē:

| Sistēma | Konfigurācijas mape |
|---|---|
| Windows | `%APPDATA%\mpv\` (vai `portable_config` blakus `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Mapes `scripts/esh/` un faila `script-opts/esh.conf` nosaukumiem jāpaliek šādiem.

</details>

ESH tulkošanas pakalpojumus sasniedz ar `curl` (iekļauts Windows 10/11 un macOS; Linux instalējiet ar pakotņu pārvaldnieku).

<details>
<summary><b>Izvēles papildinājumi</b></summary>

<br>

| Kam | Kas vajadzīgs |
|---|---|
| Subtitru pārlūka logs | Python 3 un `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Video iegultie fonti, pārrautu teikumu savienošana, celiņi ārpus Matroska subtitru pārlūkā | `ffmpeg` un `ffprobe` |
| Vārda nolasīšana | `mpv` vai `ffplay` ceļā `PATH` |

Sīkāk par katru sistēmu: [Installation](../Installation.md).

</details>

## ⚡ Ātrā sākšana

1. Palaidiet mpv. Mazs **sveiciena logs** pajautās **avota valodu** (subtitru valodu vai `auto`) un **mērķa valodu**; tad nospiediet **Gatavs**.
2. Atskaņojiet video ar subtitriem un paturiet rādītāju uz vārda.
3. Jebkurā brīdī nospiediet `Alt+m`, lai atvērtu iestatījumu izvēlni.

### Noklusētie taustiņi

| Darbība | Taustiņš |
|---|---|
| Atvērt subtitru vietnē | `c` |
| Automātiskā tulkošana iesl. / izsl. | `Alt+t` |
| Tulkojums, uzvirzot rādītāju, iesl. / izsl. | `Alt+h` |
| Detalizētais režīms iesl. / izsl. | `Alt+d` |
| Iestatījumu izvēlne | `Alt+m` |
| Subtitru pārlūks | `Alt+b` |
| Kopēt subtitru | `Ctrl+Alt+c` |
| Kopēt tulkojumu | `Ctrl+Shift+c` |
| Atvērt vārdu vietnē | kreisais klikšķis uz vārda |
| Tulkot un atvērt frāzi | `Ctrl` + vilkt pār vārdiem |
| Saglabāt vārdu | vidējais klikšķis uz vārda |
| Detalizētais režīms: nolasīt | labais klikšķis uz vārda |

Katru taustiņu var mainīt vai izslēgt izvēlnes sadaļā **Taustiņu saistījumi**.

## 🔒 Privātums

Subtitru teksts un norādītie vārdi tiek sūtīti izvēlētajam tulkošanas pakalpojumam (vai ar vietēju modeli paliek datorā). API atslēgas failā `esh.conf` glabājas atklātā tekstā, tāpēc nedalieties ar šo failu. Sīkāk: [Privacy and security](../Privacy-and-security.md).

## 📚 Dokumentācija

Viss pārējais (visi iestatījumi, tulkošanas pakalpojumi, MI iestatīšana, problēmu novēršana) ir [dokumentācijā](../Home.md).

## 🤖 Par MI izmantošanu

Šo projektu **pilnībā uzrakstījis MI**, un **cilvēki to pārbaudījuši**. Tas sākās 2024. gadā ar bezmaksas ChatGPT modeli, 2026. gadā tika pārrakstīts ar ChatGPT (Sol 5.6) un kopš tā laika tiek attīstīts ar Claude (Sonnet 5.5, Opus 5.5 un Fable 5.2). Iespējamas nepilnības; ja atrodat, izveidojiet issue.

## 🙏 Pateicības

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): detalizētā režīma iedvesma (ritināms logs ar vairākām vārdnīcām, izruna, bezsaistes vārdnīcas un saglabātie vārdi).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): mācību kartītes un papildinājums, caur kuru ESH sūta saglabātos vārdus.
- [**PotPlayer**](https://potplayer.daum.net/): subtitru slīdēšanas un subtitru pārlūka iedvesma.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): izvēlņu izskats un slīdēšana veidoti pēc tā parauga.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): idejas, atsauksmes un testēšana.

## 📄 Licence

ESH ir brīvā programmatūra ar licenci [GNU General Public License v3.0](../../LICENSE).
