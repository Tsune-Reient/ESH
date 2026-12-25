<div align="center">

# ESH

**Trợ lý phụ đề mở rộng cho [mpv](https://mpv.io)**

[English](../../README.md) · [Беларуская](README.be.md) · [Български](README.bg.md) · [Čeština](README.cs.md) · [Dansk](README.da.md) · [Deutsch](README.de.md) · [Ελληνικά](README.el.md) · [Español](README.es.md) · [Eesti](README.et.md) · [Suomi](README.fi.md) · [Français](README.fr.md) · [हिन्दी](README.hi.md) · [Magyar](README.hu.md) · [Bahasa Indonesia](README.id.md) · [Italiano](README.it.md) · [日本語](README.ja.md) · [Қазақша](README.kk.md) · [한국어](README.ko.md) · [Lietuvių](README.lt.md) · [Latviešu](README.lv.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português (Brasil)](README.pt.md) · [Português (Portugal)](README.pt-pt.md) · [Română](README.ro.md) · [Русский](README.ru.md) · [Svenska](README.sv.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · **Tiếng Việt** · [简体中文](README.zh.md) · [繁體中文](README.zh-tw.md)

Dịch phụ đề khi đang xem: trỏ vào một từ, dịch mọi dòng, hoặc mở một dòng trên trang web bạn thích.

<sub>Do AI dịch; bản README tiếng Anh là chuẩn. Tài liệu được liên kết bằng tiếng Anh.</sub>

[![version](https://img.shields.io/github/v/release/Tsune-Reient/ESH?label=version&color=blue)](https://github.com/Tsune-Reient/ESH/releases/latest)
![mpv](https://img.shields.io/badge/mpv-0.41%2B-8a2be2)
![platforms](https://img.shields.io/badge/Windows%20%7C%20Linux%20%7C%20macOS-lightgrey)
![license](https://img.shields.io/badge/license-GPL--3.0-green)

<br>

<img src="../../assets/screenshots/hover.png" alt="Dịch khi trỏ vào" width="720">

</div>

---

## ✨ Tính năng

| | |
|---|---|
| 🖱️ **Dịch khi trỏ vào** | Đặt con trỏ lên một từ, hộp nổi sẽ hiện bản dịch. Video có thể tạm dừng khi bạn đọc. |
| 📖 **Chế độ chi tiết** | Hộp chi tiết tùy chọn: phiên âm, mục từ điển, định nghĩa, ví dụ. Nghe đọc từ đó. |
| 💾 **Lưu từ** | Một cú nhấp thêm từ, bản dịch và dòng phụ đề vào danh sách TSV, và nếu muốn, thêm thẻ kèm âm thanh và ảnh chụp vào Anki. |
| 🔤 **Click-a-Word** | Nhấp vào một từ để mở trong trình dịch hoặc từ điển (Google, DeepL, Linguee, Wiktionary, Oxford, Cambridge và nhiều nữa). |
| ✂️ **Chọn từ** | Giữ Ctrl và kéo qua nhiều từ để dịch cụm từ ngay; thả ra để mở trong trình duyệt. |
| 🌐 **Tìm trong trình duyệt** | Một phím gửi phụ đề hiện tại đến trang dịch và tạm dừng video trong khi bạn đọc. |
| 🔁 **Dịch tự động** | Mọi phụ đề được dịch khi phát và hiển thị cạnh bản gốc. |
| 🤖 **Dịch bằng AI** | ChatGPT, Claude, Gemini, DeepSeek và các dịch vụ khác, hoặc mô hình trên máy bạn (Ollama, LM Studio). |
| 🎞️ **Trượt phụ đề** | Phụ đề nâng lên khi thanh phát hiện ra và hạ xuống khi thanh ẩn. Hoạt động với uosc, OSC của mpv, ModernZ và hơn nữa. |
| 🗂️ **Trình duyệt phụ đề** | Cửa sổ riêng liệt kê mọi dòng của một rãnh: bám theo tiến trình phát, tìm kiếm, nhấp đúp để nhảy tới, và hiện ngôn ngữ thứ hai bên cạnh. |
| 🎨 **Menu cài đặt** | Mọi thứ được cấu hình ngay trong trình phát: nhiều kiểu menu, hơn 30 bảng màu và 34 ngôn ngữ giao diện. |

Dịch khi trỏ và dịch tự động chạy trong trình phát, không cần tài khoản: dịch vụ mặc định (MyMemory) miễn phí và không cần khóa.

## 📸 Ảnh chụp màn hình

| | |
|---|---|
| ![Chế độ chi tiết](../../assets/screenshots/detailed-mode.png)<br>**Chế độ chi tiết** | ![Chọn từ](../../assets/screenshots/word-selection.png)<br>**Chọn từ** |
| ![Dịch tự động](../../assets/screenshots/auto-translation.png)<br>**Dịch tự động** | ![Trượt phụ đề](../../assets/screenshots/subtitle-slide.png)<br>**Trượt phụ đề** |
| ![Trình duyệt phụ đề](../../assets/screenshots/subtitle-browser.png)<br>**Trình duyệt phụ đề** | ![Menu cài đặt](../../assets/screenshots/settings-menu.png)<br>**Menu cài đặt** |
| ![Mọi tùy chọn ngay trong trình phát](../../assets/screenshots/settings-menu-hover.png)<br>**Mọi tùy chọn ngay trong trình phát** | ![Cửa sổ chào mừng](../../assets/screenshots/welcome-window.png)<br>**Cửa sổ chào mừng** |

## 🚀 Cài đặt

Cài **mpv 0.41 trở lên**, rồi dùng trình cài đặt từ trang [Releases](../../../../releases):

| Hệ điều hành | Tải về | Chạy |
|---|---|---|
| Windows | `install-windows.zip` | nhấp đúp vào `.bat` |
| Linux / macOS | `install-linux-macos.sh` | `bash install-linux-macos.sh` |

Trình cài đặt tìm thư mục cấu hình mpv (trên Windows cả mpv bản portable; nếu có nhiều sẽ hỏi), tải ESH mới nhất và cài đặt. **Chạy lại để cập nhật**; cài đặt của bạn được giữ (mục mới chỉ thêm sau khi hỏi). Nó cũng cho biết chương trình tùy chọn nào còn thiếu và cách cài. Bạn cũng có thể cập nhật từ trình phát: **Alt+m, Cập nhật**. Thêm `--check` (Windows: `-Check`) để chỉ kiểm tra cập nhật. Xem thêm tại [Installation](../Installation.md).

<details>
<summary><b>Cài thủ công</b></summary>

<br>

Sao chép thư mục `scripts` và `script-opts` từ kho này vào thư mục cấu hình mpv:

| Hệ điều hành | Thư mục cấu hình |
|---|---|
| Windows | `%APPDATA%\mpv\` (hoặc `portable_config` cạnh `mpv.exe`) |
| Linux / macOS | `~/.config/mpv/` |

Thư mục `scripts/esh/` và tệp `script-opts/esh.conf` phải giữ nguyên tên.

</details>

ESH gọi `curl` để kết nối dịch vụ dịch (có sẵn trên Windows 10/11 và macOS; trên Linux hãy cài bằng trình quản lý gói).

<details>
<summary><b>Thành phần tùy chọn</b></summary>

<br>

| Dùng cho | Cần có |
|---|---|
| Cửa sổ trình duyệt phụ đề | Python 3 và `pywebview` (`pip install pywebview`; Arch: `python-pywebview`; Debian/Ubuntu: `python3-webview`) |
| Phông nhúng trong video, ghép câu bị tách, rãnh không phải Matroska trong trình duyệt phụ đề | `ffmpeg` và `ffprobe` |
| Đọc to một từ | `mpv` hoặc `ffplay` trong `PATH` |

Chi tiết cho từng hệ điều hành có tại [Installation](../Installation.md).

</details>

## ⚡ Bắt đầu nhanh

1. Mở mpv. Một **cửa sổ chào mừng** nhỏ hỏi **ngôn ngữ nguồn** (ngôn ngữ phụ đề, hoặc `auto`) và **ngôn ngữ đích**; sau đó nhấn **Xong**.
2. Phát video có phụ đề và đặt con trỏ lên một từ.
3. Nhấn `Alt+m` bất cứ lúc nào để mở menu cài đặt.

### Phím mặc định

| Thao tác | Phím |
|---|---|
| Mở phụ đề trên trang web | `c` |
| Bật / tắt dịch tự động | `Alt+t` |
| Bật / tắt dịch khi trỏ | `Alt+h` |
| Bật / tắt chế độ chi tiết | `Alt+d` |
| Menu cài đặt | `Alt+m` |
| Trình duyệt phụ đề | `Alt+b` |
| Sao chép phụ đề | `Ctrl+Alt+c` |
| Sao chép bản dịch | `Ctrl+Shift+c` |
| Mở một từ trên trang web | nhấp chuột trái vào từ |
| Dịch và mở cụm từ | `Ctrl` + kéo qua các từ |
| Lưu từ | nhấp chuột giữa vào từ |
| Chế độ chi tiết: đọc to | nhấp chuột phải vào từ |

Mọi phím đều có thể đổi hoặc tắt trong menu ở mục **Phím tắt**.

## 🔒 Quyền riêng tư

Văn bản phụ đề và các từ được trỏ sẽ gửi đến dịch vụ dịch bạn chọn (hoặc ở lại trên máy nếu dùng mô hình cục bộ). Khóa API lưu dạng văn bản thường trong `esh.conf`, đừng chia sẻ tệp đó. Chi tiết: [Privacy and security](../Privacy-and-security.md).

## 📚 Tài liệu

Mọi thứ còn lại (toàn bộ cài đặt, dịch vụ dịch, thiết lập AI, khắc phục sự cố) có trong [tài liệu](../Home.md).

## 🤖 Công bố về AI

Dự án này được **viết hoàn toàn bằng AI** và **do con người kiểm thử**. Bắt đầu năm 2024 với một mô hình ChatGPT miễn phí, viết lại năm 2026 bằng ChatGPT (Sol 5.6), và từ đó phát triển cùng Claude (Sonnet 5.5, Opus 5.5 và Fable 5.2). Đôi khi có chỗ chưa trơn tru; hãy mở issue nếu bạn gặp.

## 🙏 Ghi công

- [**interSubs**](https://github.com/oltodosel/interSubs) (oltodosel): nguồn cảm hứng cho chế độ chi tiết (hộp cuộn nhiều từ điển, phát âm, từ điển ngoại tuyến và lưu từ).
- [**Anki**](https://apps.ankiweb.net/), [**AnkiConnect**](https://github.com/FooSoft/anki-connect): thẻ ghi nhớ, và tiện ích mà ESH dùng để gửi từ đã lưu.
- [**PotPlayer**](https://potplayer.daum.net/): nguồn cảm hứng cho phụ đề trượt và trình duyệt phụ đề.
- [**uosc**](https://github.com/tomasklaen/uosc) (tomasklaen): giao diện và hiệu ứng trượt của menu mô phỏng theo nó.
- [**rootBrz**](https://github.com/rootBrz), [**mdawec**](https://github.com/mdawec): ý tưởng, góp ý và kiểm thử.

## 📄 Giấy phép

ESH là phần mềm tự do, phát hành theo [GNU General Public License v3.0](../../LICENSE).
