<div align="center">

# ESH

**[mpv](https://mpv.io) için gelişmiş altyazı yardımcısı**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · **Türkçe** · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

İzlerken altyazı çevirin: bir sözcüğü gösterin, her satırı çevirin ya da bir satırı sevdiğiniz sitede açın.

<sub>Yapay zekâ tarafından çevrildi; esas olan İngilizce README’dir. Bağlantılı belgeler İngilizcedir.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Üzerine gelince çeviri" width="720">

</div>

---

## ✨ Özellikler

| | |
|---|---|
| 🖱️ **Üzerine gelince çeviri** | İmleci bir sözcüğün üzerinde tutun, açılır kutu çevirisini göstersin. Okurken video duraklatılabilir. |
| 📖 **Ayrıntılı kip** | İsteğe bağlı ayrıntılı kutu: okunuş, sözlük maddeleri, tanımlar, örnekler. Sözcüğü sesli dinleyin. |
| 💾 **Kelime kaydetme** | Tek tıklama sözcüğü, çevirilerini ve altyazı satırını bir TSV listesine, isterseniz sesli ve ekran görüntülü bir kartı Anki’ye ekler. |
| 🔤 **Click-a-Word** | Bir sözcüğe tıklayıp çeviri sitesinde veya sözlükte açın (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge ve diğerleri). |
| ✂️ **Sözcük seçimi** | Ctrl’yi basılı tutup birkaç sözcüğün üzerinden sürükleyin: ifade anında çevrilir, bırakınca tarayıcıda açılır. |
| 🌐 **Tarayıcıda ara** | Tek tuş geçerli altyazıyı bir çeviri sitesine gönderir ve siz okurken videoyu duraklatır. |
| 🔁 **Otomatik çeviri** | Her altyazı oynatılırken çevrilir ve özgün metnin yanında gösterilir. |
| 🤖 **Yapay zekâ çevirisi** | ChatGPT, Claude, Gemini, DeepSeek ve diğerleri ya da kendi bilgisayarınızdaki bir model (Ollama, LM Studio). |
| 🎞️ **Altyazı kayması** | Oynatma çubuğu görününce altyazılar yükselir, gizlenince iner. uosc, mpv’nin kendi OSC’si, ModernZ ve diğerleriyle çalışır. |
| 🗂️ **Altyazı tarayıcısı** | Bir parçanın tüm satırlarını listeleyen ayrı pencere: oynatmayı izler, arar, çift tıklamayla atlar ve yanında ikinci bir dil gösterir. |
| 🎨 **Ayarlar menüsü** | Her şey oynatıcının içinde ayarlanır: çeşitli menü temaları, 30’dan fazla renk teması ve 34 arayüz dili. |

Üzerine gelince çeviri ve otomatik çeviri hesapsız çalışır: varsayılan hizmet (MyMemory) ücretsizdir ve anahtar istemez.

## 📸 Ekran görüntüleri

| | |
|---|---|
| ![Ayrıntılı kip](../../assets/screenshots/detailed-mode.png)<br>**Ayrıntılı kip** | ![Sözcük seçimi](../../assets/screenshots/word-selection.png)<br>**Sözcük seçimi** |
| ![Otomatik çeviri](../../assets/screenshots/auto-translation.png)<br>**Otomatik çeviri** | ![Altyazı kayması](../../assets/screenshots/subtitle-slide.png)<br>**Altyazı kayması** |
| ![Altyazı tarayıcısı](../../assets/screenshots/subtitle-browser.png)<br>**Altyazı tarayıcısı** | ![Ayarlar menüsü](../../assets/screenshots/settings-menu.png)<br>**Ayarlar menüsü** |
| ![Tüm seçenekler oynatıcıda](../../assets/screenshots/settings-menu-hover.png)<br>**Tüm seçenekler oynatıcıda** | ![Karşılama penceresi](../../assets/screenshots/welcome-window.png)<br>**Karşılama penceresi** |

## 🚀 Kurulum

**mpv 0.41 veya daha yenisini** kurun, ardından [Releases](../../../../releases) sayfasındaki yükleyiciyi kullanın:

| Sistem | İndir | Çalıştır |
|---|---|---|
| Windows | `install-windows.zip` | `.bat` dosyasına çift tıklayın |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Yükleyici mpv yapılandırma klasörünüzü bulur (Windows’ta taşınabilir mpv’yi de; birden fazlaysa sorar), en yeni ESH’yi indirip kurar. **Güncellemek için yeniden çalıştırın**; ayarlarınız korunur (yenileri yalnızca sorduktan sonra eklenir). Eksik isteğe bağlı programları ve nasıl kurulacaklarını da söyler. Oynatıcıdan da güncelleyebilirsiniz: **Alt+m, Güncelleme**. `--check` (Windows: `-Check`) yalnızca güncelleme arar. Ayrıntılar: [Installation](../Installation.md).

<details>
<summary><b>Elle kurulum</b></summary>

<br>

Bu depodaki `scripts` ve `script-opts` klasörlerini mpv yapılandırma klasörünüze kopyalayın:

| Sistem | Yapılandırma klasörü |
|---|---|
| Windows | `%APPDATA%\mpv\` (veya `mpv.exe` yanındaki `portable_config`) |
| Linux / macOS | `~/.config/mpv/` |

`scripts/esh/` klasörü ile `script-opts/esh.conf` bu adlarda kalmalıdır.

</details>

ESH çeviri hizmetlerine `curl` ile ulaşır (Windows 10/11 ve macOS’ta yerleşiktir; Linux’ta paket yöneticisiyle kurun).

<details>
<summary><b>İsteğe bağlı ekler</b></summary>

<br>

| Ne için | Gerekenler |
|---|---|
| Altyazı tarayıcısı penceresi | Python 3 ve `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Videoya gömülü yazı tipleri, bölünmüş cümleleri birleştirme, altyazı tarayıcısında Matroska dışı parçalar | `ffmpeg` ve `ffprobe` |
| Sözcüğü sesli okuma | `PATH` üzerinde `mpv` veya `ffplay` |

Her sistemin ayrıntıları [Installation](../Installation.md) sayfasındadır.

</details>

## ⚡ Hızlı başlangıç

1. mpv’yi başlatın. Küçük bir **karşılama penceresi** **kaynak dili** (altyazı dili veya `auto`) ve **hedef dili** sorar; sonra **Bitti** düğmesine basın.
2. Altyazılı bir video oynatın ve imleci bir sözcüğün üzerinde tutun.
3. Ayarlar menüsünü istediğiniz zaman `Alt+m` ile açın.

### Varsayılan tuşlar

| İşlem | Tuş |
|---|---|
| Altyazıyı bir sitede aç | `c` |
| Otomatik çeviri açık / kapalı | `Alt+t` |
| Üzerine gelince çeviri açık / kapalı | `Alt+h` |
| Ayrıntılı kip açık / kapalı | `Alt+d` |
| Ayarlar menüsü | `Alt+m` |
| Altyazı tarayıcısı | `Alt+b` |
| Altyazıyı kopyala | `Ctrl+Alt+c` |
| Çeviriyi kopyala | `Ctrl+Shift+c` |
| Sözcüğü bir sitede aç | sözcüğe sol tıklama |
| İfadeyi çevir ve aç | `Ctrl` + sözcüklerin üzerinden sürükleme |
| Sözcüğü kaydet | sözcüğe orta tıklama |
| Ayrıntılı kip: sesli oku | sözcüğe sağ tıklama |

Her tuş menüde **Tuş atamaları** altından değiştirilebilir veya kapatılabilir.

## 🔒 Gizlilik

Altyazı metni ve gösterilen sözcükler seçtiğiniz çeviri hizmetine gönderilir (yerel modelle bilgisayarınızda kalır). API anahtarları `esh.conf` içinde düz metin olarak saklanır, bu dosyayı paylaşmayın. Ayrıntılar: [Privacy and security](../Privacy-and-security.md).

## 📚 Belgeler

Geri kalan her şey (tüm ayarlar, çeviri hizmetleri, yapay zekâ kurulumu, sorun giderme) [belgelerde](../Home.md).

## 🤖 Yapay zekâ bildirimi

Bu proje **tamamen yapay zekâ tarafından yazıldı** ve **insanlarca sınandı**. 2024’te ücretsiz bir ChatGPT modeliyle başladı, 2026’da ChatGPT (Sol 5.6) ile yeniden yazıldı ve o zamandan beri Claude (Sonnet 5.5, Opus 5.5 ve Fable 5.2) ile geliştiriliyor. Ara sıra pürüz çıkabilir; bulursanız bir issue açın.

## 🙏 Teşekkürler

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): ayrıntılı kipin esin kaynağı (çok sözlüklü kaydırılabilir kutu, telaffuz, çevrimdışı sözlükler ve kaydedilen sözcükler).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): ezber kartları ve ESH’nin kaydedilen sözcükleri gönderdiği eklenti.
- [**PotPlayer**](https://potplayer.daum.net/): altyazı kaydırma ve altyazı tarayıcısının esin kaynağı.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): menülerin görünümü ve kayması buna göre yapıldı.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): fikirler, geri bildirim ve testler.

## 📄 Lisans

ESH, [GNU General Public License v3.0](../../LICENSE) ile yayımlanan özgür yazılımdır.
