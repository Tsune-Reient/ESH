<div align="center">

# ESH

**Rozszerzony pomocnik napisów dla [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · **Polski** · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Tłumacz napisy podczas oglądania: wskaż słowo, tłumacz każdą kwestię lub otwórz ją w ulubionym serwisie.

<sub>Przetłumaczone przez AI; rozstrzyga angielskie README. Dokumentacja pod odnośnikami jest po angielsku.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Tłumaczenie po najechaniu" width="720">

</div>

---

## ✨ Funkcje

| | |
|---|---|
| 🖱️ **Tłumaczenie po najechaniu** | Zatrzymaj wskaźnik na słowie, a w dymku pojawi się tłumaczenie. Film może się zatrzymać na czas czytania. |
| 📖 **Tryb szczegółowy** | Opcjonalne, bogatsze okienko: wymowa, hasła słownikowe, definicje, przykłady. Możesz odsłuchać słowo. |
| 💾 **Zapisywanie słów** | Jedno kliknięcie dodaje słowo, jego tłumaczenia i wiersz napisów do listy TSV, a jeśli chcesz, także kartę z dźwiękiem i zrzutem ekranu do Anki. |
| 🔤 **Click-a-Word** | Kliknij słowo, aby otworzyć je w tłumaczu lub słowniku (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge i inne). |
| ✂️ **Wybór słów** | Przytrzymaj Ctrl i przeciągnij po kilku słowach, by tłumaczyć frazę na żywo; po puszczeniu otworzy się w przeglądarce. |
| 🌐 **Szukaj w przeglądarce** | Jeden klawisz wysyła bieżący napis do serwisu tłumaczeniowego i pauzuje film na czas czytania. |
| 🔁 **Tłumaczenie automatyczne** | Każdy napis jest tłumaczony w trakcie odtwarzania i pokazywany obok oryginału. |
| 🤖 **Tłumaczenie AI** | ChatGPT, Claude, Gemini, DeepSeek i inne albo model na własnym komputerze (Ollama, LM Studio). |
| 🎞️ **Przesuwanie napisów** | Napisy unoszą się, gdy pojawia się pasek odtwarzania, i opadają, gdy znika. Działa z uosc, własnym OSC mpv, ModernZ i innymi. |
| 🗂️ **Przeglądarka napisów** | Osobne okno ze wszystkimi wierszami ścieżki: śledzi odtwarzanie, wyszukuje, przeskakuje po dwukliku i pokazuje obok drugi język. |
| 🎨 **Menu ustawień** | Wszystko ustawisz w odtwarzaczu: kilka motywów menu, ponad 30 motywów kolorów i 34 języki interfejsu. |

Tłumaczenie po najechaniu i automatyczne działają w odtwarzaczu bez konta: domyślna usługa (MyMemory) jest darmowa i bez klucza.

## 📸 Zrzuty ekranu

| | |
|---|---|
| ![Tryb szczegółowy](../../assets/screenshots/detailed-mode.png)<br>**Tryb szczegółowy** | ![Wybór słów](../../assets/screenshots/word-selection.png)<br>**Wybór słów** |
| ![Tłumaczenie automatyczne](../../assets/screenshots/auto-translation.png)<br>**Tłumaczenie automatyczne** | ![Przesuwanie napisów](../../assets/screenshots/subtitle-slide.png)<br>**Przesuwanie napisów** |
| ![Przeglądarka napisów](../../assets/screenshots/subtitle-browser.png)<br>**Przeglądarka napisów** | ![Menu ustawień](../../assets/screenshots/settings-menu.png)<br>**Menu ustawień** |
| ![Wszystkie opcje w odtwarzaczu](../../assets/screenshots/settings-menu-hover.png)<br>**Wszystkie opcje w odtwarzaczu** | ![Okno powitalne](../../assets/screenshots/welcome-window.png)<br>**Okno powitalne** |

## 🚀 Instalacja

Zainstaluj **mpv 0.41 lub nowszy**, a potem użyj instalatora ze strony [Releases](../../../../releases):

| System | Pobierz | Uruchom |
|---|---|---|
| Windows | `install-windows.zip` | kliknij dwukrotnie `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Instalator znajduje folder konfiguracji mpv (w Windows także przenośne mpv; gdy jest ich kilka, pyta), pobiera najnowszy ESH i instaluje go. **Uruchom go ponownie, aby zaktualizować**; ustawienia zostają (nowe są dodawane dopiero po pytaniu). Podaje też, których programów opcjonalnych brakuje i jak je zainstalować. Aktualizować można też z odtwarzacza: **Alt+m, Aktualizacja**. Z `--check` (Windows: `-Check`) tylko sprawdza aktualizacje. Więcej w [Installation](../Installation.md).

<details>
<summary><b>Instalacja ręczna</b></summary>

<br>

Skopiuj foldery `scripts` i `script-opts` z tego repozytorium do folderu konfiguracji mpv:

| System | Folder konfiguracji |
|---|---|
| Windows | `%APPDATA%\mpv\` (lub `portable_config` obok `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Folder `scripts/esh/` i plik `script-opts/esh.conf` muszą zachować te nazwy.

</details>

ESH łączy się z usługami tłumaczeń przez `curl` (wbudowany w Windows 10/11 i macOS; w Linuksie zainstaluj go menedżerem pakietów).

<details>
<summary><b>Opcjonalne dodatki</b></summary>

<br>

| Do czego | Czego potrzeba |
|---|---|
| Okno przeglądarki napisów | Python 3 i `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Czcionki osadzone w filmie, łączenie rozdzielonych zdań, ścieżki spoza Matroska w przeglądarce napisów | `ffmpeg` i `ffprobe` |
| Czytanie słowa na głos | `mpv` lub `ffplay` w `PATH` |

Szczegóły dla każdego systemu są w [Installation](../Installation.md).

</details>

## ⚡ Szybki start

1. Uruchom mpv. Małe **okno powitalne** zapyta o **język źródłowy** (język napisów lub `auto`) i **język docelowy**; potem naciśnij **Gotowe**.
2. Odtwórz film z napisami i zatrzymaj wskaźnik na słowie.
3. Menu ustawień otworzysz w każdej chwili klawiszami `Alt+m`.

### Domyślne klawisze

| Działanie | Klawisz |
|---|---|
| Otwórz napis w serwisie | `c` |
| Automatyczne tłumaczenie wł. / wył. | `Alt+t` |
| Tłumaczenie po najechaniu wł. / wył. | `Alt+h` |
| Tryb szczegółowy wł. / wył. | `Alt+d` |
| Menu ustawień | `Alt+m` |
| Przeglądarka napisów | `Alt+b` |
| Kopiuj napis | `Ctrl+Alt+c` |
| Kopiuj tłumaczenie | `Ctrl+Shift+c` |
| Otwórz słowo w serwisie | lewy klik na słowie |
| Przetłumacz i otwórz frazę | `Ctrl` + przeciągnięcie po słowach |
| Zapisz słowo | środkowy klik na słowie |
| Tryb szczegółowy: przeczytaj | prawy klik na słowie |

Każdy klawisz można zmienić lub wyłączyć w menu, w sekcji **Skróty klawiszowe**.

## 🔒 Prywatność

Tekst napisów i wskazane słowa trafiają do wybranej usługi tłumaczeń (albo z lokalnym modelem zostają na komputerze). Klucze API są w `esh.conf` zapisane jawnym tekstem, więc nie udostępniaj tego pliku. Szczegóły: [Privacy and security](../Privacy-and-security.md).

## 📚 Dokumentacja

Cała reszta (ustawienia, usługi tłumaczeń, konfiguracja AI, rozwiązywanie problemów) jest w [dokumentacji](../Home.md).

## 🤖 O użyciu AI

Ten projekt został **w całości napisany przez AI** i **przetestowany przez ludzi**. Zaczął się w 2024 r. od darmowego modelu ChatGPT, w 2026 r. przepisano go z ChatGPT (Sol 5.6), a od tego czasu powstaje z Claude (Sonnet 5.5, Opus 5.5 i Fable 5.2). Mogą zdarzyć się niedociągnięcia; jeśli je znajdziesz, załóż issue.

## 🙏 Podziękowania

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): inspiracja dla trybu szczegółowego (przewijane okienko z wieloma słownikami, wymowa, słowniki offline i zapisane słowa).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): fiszki oraz dodatek, przez który ESH wysyła zapisane słowa.
- [**PotPlayer**](https://potplayer.daum.net/): inspiracja dla przesuwania napisów i przeglądarki napisów.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): wzór wyglądu i przesuwania menu.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): pomysły, opinie i testy.

## 📄 Licencja

ESH to wolne oprogramowanie na licencji [GNU General Public License v3.0](../../LICENSE).
