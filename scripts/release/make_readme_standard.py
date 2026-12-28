#!/usr/bin/env python3
"""Xếp README nháp theo mẫu gốc "Standard" (The Documentation Compendium).
Dùng: python make_readme_standard.py <nháp có các anchor cũ> <tệp ra>
Nội dung sản phẩm lấy từ bản nháp theo anchor; script chỉ xếp lại và thêm các mục của mẫu."""
import re, sys
src, out = sys.argv[1:3]
t = open(src, encoding='utf-8').read().replace('\r\n', '\n')
sec = {}
for m in re.finditer(r'^## .*?<a name="([\w-]+)"></a>\n(.*?)(?=^## |\Z)', t, re.S | re.M):
    sec[m[1]] = m[2].strip()
need = 'about features integrations download samsung-tv requirements usage roadmap maintainers contributing license contact acknowledgements links'.split()
miss = [n for n in need if n not in sec]
assert not miss, miss
R = 'https://github.com/YomiHub-Project/YomiHub-Project'
ver = re.search(r'YomiHub v(\d+(?:\.\d+)+)', t)[1]
v3 = ver.replace('.', '')
i = sec['features'].index('**Có gì mới ở')
feat, new = sec['features'][:i].strip(), sec['features'][i:].strip()
B = 'https://img.shields.io'
page = f'''<p align="center">
  <a href="{R}" rel="noopener">
 <img width=200px height=200px src="https://raw.githubusercontent.com/YomiHub-Project/Yomi-Logo/main/YomiHub.png" alt="Logo YomiHub"></a>
</p>

<h3 align="center">YomiHub</h3>

<div align="center">

  [![Status]({B}/badge/status-active-success.svg)]({R}/releases)
  [![Download]({B}/badge/download-v{ver}-blue.svg)]({R}/releases/latest)
  [![GitHub Issues]({B}/github/issues/YomiHub-Project/YomiHub-Project.svg)]({R}/issues)
  [![GitHub Pull Requests]({B}/github/issues-pr/YomiHub-Project/YomiHub-Project.svg)]({R}/pulls)
  [![License]({B}/badge/license-GPLv3-blue.svg)](LICENSE)

</div>

---

<p align="center"> Đọc truyện, xem phim và quản lý tủ sách trong một ứng dụng cho Android, Android TV, Samsung TV và Windows.
    <br>
</p>

## 📝 Mục lục
- [Giới thiệu](#about)
- [Bắt đầu](#getting_started)
- [Kiểm thử](#tests)
- [Sử dụng](#usage)
- [Dựng và phát hành](#deployment)
- [Công nghệ](#built_using)
- [Việc cần làm](TODO.md)
- [Đóng góp](CONTRIBUTING.md)
- [Tác giả](#authors)
- [Ghi nhận](#acknowledgement)

## 🧐 Giới thiệu <a name = "about"></a>
{sec['about']}

### Tính năng <a name="features"></a>
{feat}

### Có gì mới <a name="moi"></a>
{new}

### Phạm vi tích hợp các dự án tham khảo <a name="integrations"></a>
{sec['integrations']}

## 🏁 Bắt đầu <a name = "getting_started"></a>
Phần này dành cho người muốn cài và dùng YomiHub. Muốn dựng từ mã nguồn, xem [Dựng và phát hành](#deployment).

### Yêu cầu hệ thống <a name="requirements"></a>
{sec['requirements']}

### Tải về và cài đặt <a name="download"></a>
1. Tải tệp đúng với máy của bạn trong bảng dưới. Cài đè lên bản cũ để giữ dữ liệu.
2. Nên so mã SHA-256 trước khi cài. Trên Windows:

```powershell
Get-FileHash .\\YomiHub-{ver}-windows-x64-Setup.exe -Algorithm SHA256
```

3. Mở ứng dụng, vào **Thêm › Tiện ích** để thêm kho tiện ích của bạn.

{sec['download']}

### Samsung TV (Tizen 3.0+), bản xem trước <a name="samsung-tv"></a>
{sec['samsung-tv']}

## 🔧 Kiểm thử <a name = "tests"></a>
Kết quả và ảnh kiểm thử của từng bản nằm trong thư mục [`tests/`]({R}/tree/main/tests).

### Kiểm thử chức năng
Các bài trong `overlay/test/` kiểm giao diện, sao lưu, nguồn phim, nhật ký và các lỗi đã sửa. Lệnh dưới đồng bộ mã vào thư mục dựng rồi chạy toàn bộ:

```powershell
.\\scripts\\pipeline\\run_{v3}_main.ps1 -RunSteps sync,test
```

Bản Samsung TV có bộ kiểm riêng cho cầu mạng trên TV:

```powershell
node tizen\\tools\\test\\bridge.test.mjs
```

### Kiểm tra mã
Phân tích mã Dart trong thư mục dựng, và kiểm mã Samsung TV chỉ dùng cú pháp ES5 mà TV đời 2017 chạy được:

```powershell
flutter analyze
node tizen\\tools\\check_es5.mjs tizen\\js tizen\\service tizen\\ext
```

## 🎈 Sử dụng <a name="usage"></a>
{sec['usage']}

## 🚀 Dựng và phát hành <a name = "deployment"></a>
Mã riêng của YomiHub nằm ở `overlay/` và được chép lên mã gốc Mangayomi trong một thư mục dựng riêng, nên không chạy `flutter run` trực tiếp ở gốc kho. Công cụ cần có, khoá ký và cách dựng từng nền tảng: [BUILDING.md](BUILDING.md).

```powershell
.\\scripts\\pipeline\\run_{v3}_main.ps1 -RunSteps sync,apk,tv
```

Sản phẩm nằm trong `output\\{ver}\\`. Bản phát hành chính thức chỉ có ở [Releases]({R}/releases).

## ⛏️ Công nghệ <a name = "built_using"></a>
- [Flutter](https://flutter.dev/) - Giao diện và ứng dụng Android, Android TV, Windows
- [Mangayomi](https://github.com/kodjodevf/mangayomi) - Mã nền của ứng dụng
- [Isar Community](https://github.com/isar-community/isar-community) - Cơ sở dữ liệu trên máy
- [media_kit](https://github.com/media-kit/media-kit) / [mpv](https://mpv.io/) - Trình phát phim
- [Rust](https://www.rust-lang.org/) - Thư viện mạng và xử lý ảnh
- [Tizen Web App](https://developer.samsung.com/smarttv/develop) - Bản Samsung TV

## ✍️ Tác giả <a name = "authors"></a>
<a name="maintainers"></a>
{sec['maintainers']}

Xem thêm [những người đã đóng góp]({R}/contributors).

## 🎉 Ghi nhận <a name = "acknowledgement"></a>
<a name="acknowledgements"></a>
{sec['acknowledgements']}

### Giấy phép <a name="license"></a>
{sec['license']}

### Liên hệ và liên kết <a name="contact"></a>
<a name="links"></a>
{sec['contact']}

{sec['links']}
'''
open(out, 'w', encoding='utf-8', newline='\n').write(page)
G = '\n\nQuay lại [README](README.md).\n'
if len(sys.argv) > 3:
    d = sys.argv[3]
    open(d + '/TODO.md', 'w', encoding='utf-8', newline='\n').write('# Việc cần làm\n\n' + sec['roadmap'] + G)
    open(d + '/CONTRIBUTING.md', 'w', encoding='utf-8', newline='\n').write('# Đóng góp cho YomiHub\n\n' + sec['contributing'] + G)
print('ok', len(page), 'ky tu')
