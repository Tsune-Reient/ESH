<div align="center">

# ESH

**Erweiterter Untertitel-Helfer für [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · **Deutsch** · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Untertitel beim Schauen übersetzen: auf ein Wort zeigen, jede Zeile übersetzen oder eine Zeile auf deiner Lieblingsseite öffnen.

<sub>Von einer KI übersetzt; maßgeblich ist die englische README. Die verlinkte Dokumentation ist auf Englisch.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Hover-Übersetzung" width="720">

</div>

---

## ✨ Funktionen

| | |
|---|---|
| 🖱️ **Hover-Übersetzung** | Ruht der Zeiger auf einem Wort, zeigt ein Popup die Übersetzung. Das Video kann beim Lesen pausieren. |
| 📖 **Detailmodus** | Ein optionales, ausführlicheres Popup: Lautschrift, Wörterbucheinträge, Definitionen, Beispiele. Das Wort vorlesen lassen. |
| 💾 **Wörter speichern** | Ein Klick fügt ein Wort, seine Übersetzungen und die Untertitelzeile einer TSV-Liste hinzu und auf Wunsch Anki eine Karte mit Ton und Bildschirmfoto. |
| 🔤 **Click-a-Word** | Ein Klick auf ein Wort öffnet es in einem Übersetzer oder Wörterbuch (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge und mehr). |
| ✂️ **Wortauswahl** | Ctrl halten und über mehrere Wörter ziehen, um eine Wendung live zu übersetzen; loslassen öffnet sie im Browser. |
| 🌐 **Im Browser suchen** | Eine Taste schickt den aktuellen Untertitel an eine Übersetzungsseite und pausiert das Video, während du liest. |
| 🔁 **Auto-Übersetzung** | Jeder Untertitel wird beim Abspielen übersetzt und neben dem Original angezeigt. |
| 🤖 **KI-Übersetzung** | ChatGPT, Claude, Gemini, DeepSeek und andere oder ein Modell auf dem eigenen Rechner (Ollama, LM Studio). |
| 🎞️ **Untertitel-Gleiten** | Untertitel rücken nach oben, wenn die Wiedergabeleiste erscheint, und sinken, wenn sie verschwindet. Funktioniert mit uosc, dem eigenen OSC von mpv, ModernZ und mehr. |
| 🗂️ **Untertitel-Browser** | Ein eigenes Fenster mit allen Zeilen einer Spur: folgt der Wiedergabe, durchsucht, springt per Doppelklick und zeigt eine zweite Sprache daneben. |
| 🎨 **Einstellungsmenü** | Alles wird direkt im Player eingestellt: mehrere Menüdesigns, über 30 Farbschemata und 34 Oberflächensprachen. |

Hover und Auto-Übersetzung funktionieren im Player ohne Konto: Der Standarddienst (MyMemory) ist kostenlos und braucht keinen Schlüssel.

## 📸 Bildschirmfotos

| | |
|---|---|
| ![Detailmodus](../../assets/screenshots/detailed-mode.png)<br>**Detailmodus** | ![Wortauswahl](../../assets/screenshots/word-selection.png)<br>**Wortauswahl** |
| ![Auto-Übersetzung](../../assets/screenshots/auto-translation.png)<br>**Auto-Übersetzung** | ![Untertitel-Gleiten](../../assets/screenshots/subtitle-slide.png)<br>**Untertitel-Gleiten** |
| ![Untertitel-Browser](../../assets/screenshots/subtitle-browser.png)<br>**Untertitel-Browser** | ![Einstellungsmenü](../../assets/screenshots/settings-menu.png)<br>**Einstellungsmenü** |
| ![Jede Option im Player](../../assets/screenshots/settings-menu-hover.png)<br>**Jede Option im Player** | ![Willkommensfenster](../../assets/screenshots/welcome-window.png)<br>**Willkommensfenster** |

## 🚀 Installation

Installiere **mpv 0.41 oder neuer** und nutze dann das Installationsprogramm von der Seite [Releases](../../../../releases):

| System | Download | Ausführen |
|---|---|---|
| Windows | `install-windows.zip` | Doppelklick auf die `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Das Installationsprogramm findet deinen mpv-Konfigurationsordner (unter Windows auch ein portables mpv; bei mehreren fragt es nach), lädt das neueste ESH und installiert es. **Zum Aktualisieren einfach erneut ausführen**; deine Einstellungen bleiben (neue werden erst nach Rückfrage ergänzt). Es nennt auch fehlende optionale Programme und wie man sie installiert. Aktualisieren geht auch aus dem Player: **Alt+m, Aktualisierung**. Mit `--check` (Windows: `-Check`) wird nur nach Updates gesucht. Mehr unter [Installation](../Installation.md).

<details>
<summary><b>Von Hand installieren</b></summary>

<br>

Kopiere die Ordner `scripts` und `script-opts` aus diesem Repository in deinen mpv-Konfigurationsordner:

| System | Konfigurationsordner |
|---|---|
| Windows | `%APPDATA%\mpv\` (oder `portable_config` neben `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Der Ordner `scripts/esh/` und die Datei `script-opts/esh.conf` müssen diese Namen behalten.

</details>

ESH erreicht Übersetzungsdienste über `curl` (in Windows 10/11 und macOS enthalten; unter Linux über den Paketmanager installieren).

<details>
<summary><b>Optionale Extras</b></summary>

<br>

| Wofür | Benötigt |
|---|---|
| Fenster des Untertitel-Browsers | Python 3 und `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Im Video eingebettete Schriften, Zusammenfügen geteilter Sätze, Nicht-Matroska-Spuren im Untertitel-Browser | `ffmpeg` und `ffprobe` |
| Ein Wort vorlesen | `mpv` oder `ffplay` im `PATH` |

Alle Details für jedes System stehen unter [Installation](../Installation.md).

</details>

## ⚡ Schnellstart

1. Starte mpv. Ein kleines **Willkommensfenster** fragt nach der **Ausgangssprache** (Sprache der Untertitel oder `auto`) und der **Zielsprache**; dann **Fertig** drücken.
2. Spiele ein Video mit Untertiteln ab und lass den Zeiger auf einem Wort ruhen.
3. Mit `Alt+m` öffnest du jederzeit das Einstellungsmenü.

### Standardtasten

| Aktion | Taste |
|---|---|
| Untertitel auf einer Website öffnen | `c` |
| Auto-Übersetzung an / aus | `Alt+t` |
| Hover-Übersetzung an / aus | `Alt+h` |
| Detailmodus an / aus | `Alt+d` |
| Einstellungsmenü | `Alt+m` |
| Untertitel-Browser | `Alt+b` |
| Untertitel kopieren | `Ctrl+Alt+c` |
| Übersetzung kopieren | `Ctrl+Shift+c` |
| Wort auf einer Website öffnen | Linksklick auf das Wort |
| Wendung übersetzen und öffnen | `Ctrl` + über die Wörter ziehen |
| Wort speichern | Mittelklick auf das Wort |
| Detailmodus: vorlesen | Rechtsklick auf das Wort |

Jede Taste lässt sich im Menü unter **Tastenbelegung** ändern oder abschalten.

## 🔒 Datenschutz

Untertiteltext und angezeigte Wörter werden an den gewählten Übersetzungsdienst gesendet (oder bleiben mit einem lokalen KI-Modell auf deinem Rechner). API-Schlüssel stehen als Klartext in `esh.conf`, gib diese Datei also nicht weiter. Details: [Privacy and security](../Privacy-and-security.md).

## 📚 Dokumentation

Alles Weitere (jede Einstellung, Übersetzungsdienste, KI-Einrichtung, Fehlerbehebung) steht in der [Dokumentation](../Home.md).

## 🤖 Hinweis zur KI

Dieses Projekt wurde **vollständig von KI geschrieben** und **von Menschen getestet**. Es begann 2024 mit einem kostenlosen ChatGPT-Modell, wurde 2026 mit ChatGPT (Sol 5.6) neu geschrieben und seither mit Claude (Sonnet 5.5, Opus 5.5 und Fable 5.2) weiterentwickelt. Rechne mit gelegentlichen Ecken und Kanten und eröffne ein Issue, wenn du eine findest.

## 🙏 Danksagungen

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): die Inspiration für den Detailmodus (das scrollbare Popup mit mehreren Wörterbüchern, Aussprache, Offline-Wörterbücher und gespeicherte Wörter).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): Lernkarten und das Add-on, über das ESH gespeicherte Wörter sendet.
- [**PotPlayer**](https://potplayer.daum.net/): die Inspiration für das Untertitel-Gleiten und den Untertitel-Browser.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): Vorbild für Aussehen und Gleiten der Menüs.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): Ideen, Rückmeldungen und Tests.

## 📄 Lizenz

ESH ist freie Software unter der [GNU General Public License v3.0](../../LICENSE).
