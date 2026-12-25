<div align="center">

# ESH

**Laajennettu tekstitysapuri [mpv](https://mpv.io)-soittimelle**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · **Suomi** · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Käännä tekstityksiä katsellessasi: osoita sanaa, käännä jokainen repliikki tai avaa se suosikkisivustollasi.

<sub>Tekoälyn kääntämä; englanninkielinen README on ensisijainen. Linkitetty ohjeistus on englanniksi.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Käännös osoitettaessa" width="720">

</div>

---

## ✨ Ominaisuudet

| | |
|---|---|
| 🖱️ **Käännös osoitettaessa** | Pidä osoitin sanan päällä, niin ponnahdusikkuna näyttää käännöksen. Video voi pysähtyä lukemisen ajaksi. |
| 📖 **Yksityiskohtainen tila** | Valinnainen laajempi ikkuna: ääntämisasu, sanakirja-artikkelit, määritelmät, esimerkit. Kuuntele sana. |
| 💾 **Sanojen tallennus** | Yksi napsautus lisää sanan, sen käännökset ja tekstitysrivin TSV-luetteloon ja halutessasi Ankiin kortin, jossa on ääni ja kuvakaappaus. |
| 🔤 **Click-a-Word** | Napsauta sanaa avataksesi sen kääntäjässä tai sanakirjassa (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge ym.). |
| ✂️ **Sananvalinta** | Pidä Ctrl pohjassa ja vedä usean sanan yli kääntääksesi ilmauksen heti; vapauta avataksesi sen selaimessa. |
| 🌐 **Hae selaimessa** | Yksi näppäin lähettää nykyisen tekstityksen käännössivustolle ja pysäyttää videon lukemisen ajaksi. |
| 🔁 **Automaattinen käännös** | Jokainen tekstitys käännetään toiston aikana ja näytetään alkuperäisen vieressä. |
| 🤖 **Tekoälykäännös** | ChatGPT, Claude, Gemini, DeepSeek ym. tai malli omalla koneellasi (Ollama, LM Studio). |
| 🎞️ **Tekstityksen liu'utus** | Tekstitykset nousevat, kun toistopalkki tulee näkyviin, ja laskevat, kun se piiloutuu. Toimii uoscin, mpv:n oman OSC:n, ModernZ:n ym. kanssa. |
| 🗂️ **Tekstitysselain** | Erillinen ikkuna, jossa raidan kaikki rivit: seuraa toistoa, hakee, siirtyy kaksoisnapsautuksella ja näyttää toisen kielen rinnalla. |
| 🎨 **Asetusvalikko** | Kaikki säädetään soittimessa: useita valikkoteemoja, yli 30 väriteemaa ja 34 käyttöliittymän kieltä. |

Osoitinkäännös ja automaattikäännös toimivat soittimessa ilman tiliä: oletuspalvelu (MyMemory) on maksuton eikä vaadi avainta.

## 📸 Kuvakaappaukset

| | |
|---|---|
| ![Yksityiskohtainen tila](../../assets/screenshots/detailed-mode.png)<br>**Yksityiskohtainen tila** | ![Sananvalinta](../../assets/screenshots/word-selection.png)<br>**Sananvalinta** |
| ![Automaattinen käännös](../../assets/screenshots/auto-translation.png)<br>**Automaattinen käännös** | ![Tekstityksen liu'utus](../../assets/screenshots/subtitle-slide.png)<br>**Tekstityksen liu'utus** |
| ![Tekstitysselain](../../assets/screenshots/subtitle-browser.png)<br>**Tekstitysselain** | ![Asetusvalikko](../../assets/screenshots/settings-menu.png)<br>**Asetusvalikko** |
| ![Kaikki asetukset soittimessa](../../assets/screenshots/settings-menu-hover.png)<br>**Kaikki asetukset soittimessa** | ![Tervetuloikkuna](../../assets/screenshots/welcome-window.png)<br>**Tervetuloikkuna** |

## 🚀 Asennus

Asenna **mpv 0.41 tai uudempi** ja käytä sitten asennusohjelmaa sivulta [Releases](../../../../releases):

| Järjestelmä | Lataa | Suorita |
|---|---|---|
| Windows | `install-windows.zip` | kaksoisnapsauta `.bat`-tiedostoa |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Asennusohjelma löytää mpv:n asetuskansion (Windowsissa myös siirrettävän mpv:n; jos niitä on useita, se kysyy), lataa uusimman ESH:n ja asentaa sen. **Päivitä suorittamalla se uudelleen**; asetuksesi säilyvät (uudet lisätään vasta kysymisen jälkeen). Se myös kertoo puuttuvat valinnaiset ohjelmat ja niiden asennuksen. Päivittää voi myös soittimesta: **Alt+m, Päivitys**. Valitsimella `--check` (Windows: `-Check`) vain tarkistetaan päivitykset. Lisää: [Installation](../Installation.md).

<details>
<summary><b>Asennus käsin</b></summary>

<br>

Kopioi tämän varaston kansiot `scripts` ja `script-opts` mpv:n asetuskansioon:

| Järjestelmä | Asetuskansio |
|---|---|
| Windows | `%APPDATA%\mpv\` (tai `portable_config` tiedoston `mpv.exe` vieressä) |
| Linux / macOS | `~/.config/mpv/` |

Kansion `scripts/esh/` ja tiedoston `script-opts/esh.conf` nimet on säilytettävä.

</details>

ESH tavoittaa käännöspalvelut `curl`-ohjelmalla (mukana Windows 10/11:ssä ja macOS:ssä; Linuxissa asenna paketinhallinnalla).

<details>
<summary><b>Valinnaiset lisät</b></summary>

<br>

| Mihin | Tarvitset |
|---|---|
| Tekstitysselaimen ikkuna | Python 3 ja `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Videoon upotetut fontit, katkenneiden lauseiden yhdistäminen, muut kuin Matroska-raidat tekstitysselaimessa | `ffmpeg` ja `ffprobe` |
| Sanan ääneen lukeminen | `mpv` tai `ffplay` `PATH`-polussa |

Kaikkien järjestelmien tiedot: [Installation](../Installation.md).

</details>

## ⚡ Pikaopas

1. Käynnistä mpv. Pieni **tervetuloikkuna** kysyy **lähdekieltä** (tekstitysten kieli tai `auto`) ja **kohdekieltä**; paina sitten **Valmis**.
2. Toista tekstitetty video ja pidä osoitin sanan päällä.
3. Avaa asetusvalikko milloin tahansa näppäimillä `Alt+m`.

### Oletusnäppäimet

| Toiminto | Näppäin |
|---|---|
| Avaa tekstitys sivustolla | `c` |
| Automaattikäännös päälle / pois | `Alt+t` |
| Osoitinkäännös päälle / pois | `Alt+h` |
| Yksityiskohtainen tila päälle / pois | `Alt+d` |
| Asetusvalikko | `Alt+m` |
| Tekstitysselain | `Alt+b` |
| Kopioi tekstitys | `Ctrl+Alt+c` |
| Kopioi käännös | `Ctrl+Shift+c` |
| Avaa sana sivustolla | vasen napsautus sanaan |
| Käännä ja avaa ilmaus | `Ctrl` + vedä sanojen yli |
| Tallenna sana | keskinapsautus sanaan |
| Yksityiskohtainen tila: lue ääneen | oikea napsautus sanaan |

Jokaisen näppäimen voi vaihtaa tai poistaa valikon kohdassa **Pikanäppäimet**.

## 🔒 Tietosuoja

Tekstitysteksti ja osoitetut sanat lähetetään valitsemaasi käännöspalveluun (tai pysyvät koneellasi paikallisella mallilla). API-avaimet tallennetaan `esh.conf`-tiedostoon selkotekstinä, joten älä jaa sitä. Tarkemmin: [Privacy and security](../Privacy-and-security.md).

## 📚 Ohjeistus

Kaikki muu (asetukset, käännöspalvelut, tekoälyn käyttöönotto, vianetsintä) on [ohjeissa](../Home.md).

## 🤖 Tietoa tekoälyn käytöstä

Projekti on **kokonaan tekoälyn kirjoittama** ja **ihmisten testaama**. Se alkoi 2024 ilmaisella ChatGPT-mallilla, kirjoitettiin uudelleen 2026 ChatGPT:llä (Sol 5.6) ja sitä on sen jälkeen kehitetty Claudella (Sonnet 5.5, Opus 5.5 ja Fable 5.2). Särmiä voi olla; avaa issue, jos löydät sellaisen.

## 🙏 Kiitokset

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): yksityiskohtaisen tilan innoittaja (vieritettävä monisanakirjaikkuna, ääntäminen, offline-sanakirjat ja tallennetut sanat).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): muistikortit ja lisäosa, jonka kautta ESH lähettää tallennetut sanat.
- [**PotPlayer**](https://potplayer.daum.net/): tekstitysten liu'un ja tekstitysselaimen innoittaja.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): valikoiden ulkoasu ja liike on tehty sen mallin mukaan.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): ideat, palaute ja testaus.

## 📄 Lisenssi

ESH on vapaa ohjelmisto, lisenssi [GNU General Public License v3.0](../../LICENSE).
