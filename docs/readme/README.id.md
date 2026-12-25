<div align="center">

# ESH

**Pembantu subtitle lanjutan untuk [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · **Bahasa Indonesia** · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Terjemahkan subtitle sambil menonton: arahkan ke sebuah kata, terjemahkan tiap baris, atau buka satu baris di situs favorit.

<sub>Diterjemahkan oleh AI; README bahasa Inggris adalah acuannya. Dokumentasi tertaut berbahasa Inggris.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Terjemahan saat diarahkan" width="720">

</div>

---

## ✨ Fitur

| | |
|---|---|
| 🖱️ **Terjemahan saat diarahkan** | Diamkan penunjuk pada sebuah kata dan popup menampilkan terjemahannya. Video bisa dijeda selagi Anda membaca. |
| 📖 **Mode detail** | Popup opsional yang lebih lengkap: fonetik, entri kamus, definisi, contoh. Dengarkan katanya. |
| 💾 **Menyimpan kata** | Satu klik menambahkan kata, terjemahan, dan baris subtitlenya ke daftar TSV, dan bila mau, kartu beraudio dan bertangkapan layar ke Anki. |
| 🔤 **Click-a-Word** | Klik sebuah kata untuk membukanya di penerjemah atau kamus (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge, dan lainnya). |
| ✂️ **Pemilihan kata** | Tahan Ctrl dan seret melewati beberapa kata untuk menerjemahkan frasa secara langsung; lepas untuk membukanya di peramban. |
| 🌐 **Cari di browser** | Satu tombol mengirim subtitle saat ini ke situs terjemahan dan menjeda video selagi Anda membaca. |
| 🔁 **Terjemahan otomatis** | Setiap subtitle diterjemahkan saat diputar dan ditampilkan di samping aslinya. |
| 🤖 **Terjemahan AI** | ChatGPT, Claude, Gemini, DeepSeek, dan lainnya, atau model di komputer Anda (Ollama, LM Studio). |
| 🎞️ **Geseran subtitel** | Subtitle naik saat bilah pemutaran muncul dan turun saat tersembunyi. Bekerja dengan uosc, OSC bawaan mpv, ModernZ, dan lainnya. |
| 🗂️ **Penjelajah subtitel** | Jendela terpisah berisi semua baris sebuah trek: mengikuti pemutaran, mencari, melompat dengan klik ganda, dan menampilkan bahasa kedua di samping. |
| 🎨 **Menu pengaturan** | Semua diatur di dalam pemutar: beberapa tema menu, 30+ tema warna, dan 34 bahasa antarmuka. |

Hover dan terjemahan otomatis berjalan di pemutar tanpa akun: layanan bawaan (MyMemory) gratis dan tanpa kunci.

## 📸 Tangkapan layar

| | |
|---|---|
| ![Mode detail](../../assets/screenshots/detailed-mode.png)<br>**Mode detail** | ![Pemilihan kata](../../assets/screenshots/word-selection.png)<br>**Pemilihan kata** |
| ![Terjemahan otomatis](../../assets/screenshots/auto-translation.png)<br>**Terjemahan otomatis** | ![Geseran subtitel](../../assets/screenshots/subtitle-slide.png)<br>**Geseran subtitel** |
| ![Penjelajah subtitel](../../assets/screenshots/subtitle-browser.png)<br>**Penjelajah subtitel** | ![Menu pengaturan](../../assets/screenshots/settings-menu.png)<br>**Menu pengaturan** |
| ![Semua opsi di pemutar](../../assets/screenshots/settings-menu-hover.png)<br>**Semua opsi di pemutar** | ![Jendela sambutan](../../assets/screenshots/welcome-window.png)<br>**Jendela sambutan** |

## 🚀 Pemasangan

Pasang **mpv 0.41 atau lebih baru**, lalu gunakan pemasang dari halaman [Releases](../../../../releases):

| Sistem | Unduh | Jalankan |
|---|---|---|
| Windows | `install-windows.zip` | klik ganda `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Pemasang mencari folder konfigurasi mpv (di Windows juga mpv portabel; bertanya bila ada beberapa), mengunduh ESH terbaru, dan memasangnya. **Jalankan lagi untuk memperbarui**; pengaturan Anda dipertahankan (yang baru ditambahkan hanya setelah bertanya). Ia juga memberi tahu program opsional yang belum ada dan cara memasangnya. Bisa juga memperbarui dari pemutar: **Alt+m, Pembaruan**. Dengan `--check` (Windows: `-Check`) hanya memeriksa pembaruan. Selengkapnya di [Installation](../Installation.md).

<details>
<summary><b>Pasang manual</b></summary>

<br>

Salin folder `scripts` dan `script-opts` dari repositori ini ke folder konfigurasi mpv:

| Sistem | Folder konfigurasi |
|---|---|
| Windows | `%APPDATA%\mpv\` (atau `portable_config` di samping `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Folder `scripts/esh/` dan `script-opts/esh.conf` harus tetap bernama demikian.

</details>

ESH memanggil `curl` untuk menjangkau layanan terjemahan (sudah ada di Windows 10/11 dan macOS; di Linux pasang lewat pengelola paket).

<details>
<summary><b>Tambahan opsional</b></summary>

<br>

| Untuk | Yang diperlukan |
|---|---|
| Jendela penjelajah subtitle | Python 3 dan `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Fon tertanam di video, menyambung kalimat terpotong, trek non-Matroska di penjelajah subtitle | `ffmpeg` dan `ffprobe` |
| Membacakan kata | `mpv` atau `ffplay` di `PATH` |

Rincian tiap sistem ada di [Installation](../Installation.md).

</details>

## ⚡ Mulai cepat

1. Jalankan mpv. **Jendela sambutan** kecil menanyakan **bahasa sumber** (bahasa subtitle, atau `auto`) dan **bahasa tujuan**; lalu tekan **Selesai**.
2. Putar video bersubtitle dan diamkan penunjuk pada sebuah kata.
3. Tekan `Alt+m` kapan saja untuk membuka menu pengaturan.

### Tombol bawaan

| Tindakan | Tombol |
|---|---|
| Buka subtitle di situs web | `c` |
| Terjemahan otomatis nyala / mati | `Alt+t` |
| Terjemahan hover nyala / mati | `Alt+h` |
| Mode detail nyala / mati | `Alt+d` |
| Menu pengaturan | `Alt+m` |
| Penjelajah subtitel | `Alt+b` |
| Salin subtitle | `Ctrl+Alt+c` |
| Salin terjemahan | `Ctrl+Shift+c` |
| Buka kata di situs web | klik kiri pada kata |
| Terjemahkan dan buka frasa | `Ctrl` + seret melewati kata |
| Simpan kata | klik tengah pada kata |
| Mode detail: bacakan | klik kanan pada kata |

Setiap tombol bisa diubah atau dimatikan di menu pada **Pintasan keyboard**.

## 🔒 Privasi

Teks subtitle dan kata yang ditunjuk dikirim ke layanan terjemahan pilihan Anda (atau tetap di komputer dengan model AI lokal). Kunci API disimpan di `esh.conf` sebagai teks biasa, jadi jangan bagikan berkas itu. Rincian: [Privacy and security](../Privacy-and-security.md).

## 📚 Dokumentasi

Selebihnya (semua pengaturan, layanan terjemahan, penyiapan AI, pemecahan masalah) ada di [dokumentasi](../Home.md).

## 🤖 Pengungkapan AI

Proyek ini **ditulis sepenuhnya oleh AI** dan **diuji oleh manusia**. Dimulai 2024 dengan model ChatGPT gratis, ditulis ulang 2026 dengan ChatGPT (Sol 5.6), dan sejak itu dikembangkan dengan Claude (Sonnet 5.5, Opus 5.5, dan Fable 5.2). Sesekali mungkin ada kekurangan; buka issue bila menemukannya.

## 🙏 Penghargaan

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): inspirasi mode detail (popup gulir multi-kamus, pelafalan, kamus luring, dan kata tersimpan).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): kartu hafalan, serta add-on yang dipakai ESH untuk mengirim kata.
- [**PotPlayer**](https://potplayer.daum.net/): inspirasi geser subtitle dan penjelajah subtitle.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): tampilan dan geseran menu meniru ini.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): ide, masukan, dan pengujian.

## 📄 Lisensi

ESH adalah perangkat lunak bebas di bawah [GNU General Public License v3.0](../../LICENSE).
