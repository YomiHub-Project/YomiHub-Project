# Kết quả kiểm thử YomiHub 0.6.9+63 – Claude – 08–09/12/2026

Kết quả chỉ ghi "ĐẠT" khi có bằng chứng kèm theo. Mục chưa kiểm được ghi rõ lý do.

## Tự động (máy dựng)
| Mã | Nội dung | Kết quả |
|---|---|---|
| T_01 | `flutter test` cho các sửa lỗi 0.6.9 (`yh_069_fixes_test.dart`, 8 ca) và bộ test của bước dựng | ĐẠT (8/8, bước `test` exit 0) |
| T_02 | Dựng APK điện thoại/TV/Android 6, Windows (appx, Setup, zip), kiểm tổng SHA-256 (bước `verify`) | ĐẠT (mọi bước exit 0) |
| T_03 | Tizen: `check_es5.mjs` 12/12, đóng gói `.wgt` đã ký | ĐẠT |

## Windows 11 Pro 26300 (máy thật)
| Mã | Nội dung | Kết quả | Bằng chứng |
|---|---|---|---|
| WIN_01 | Giao diện Setup 0.6.9 | ĐẠT | `evidence/windows/win_03a_setup_gui.png` |
| WIN_02 | Cài đè trong lúc YomiHub đang mở. Setup đóng YomiHub, Java, Xray và Tor, chờ DLL hết khoá rồi cài; xong sau 31 s, đủ 2 lối tắt Start Menu (`YomiHub`, `Gỡ cài đặt YomiHub`) | ĐẠT (sau khi sửa 2 lỗi, xem dưới) | log `%TEMP%\YomiHub-Setup.log` (giữ trên máy) |
| WIN_03 | Programs and Features hiện "YomiHub – YomiHub Project – 09/12/2026 – 483 MB – 0.6.9" | ĐẠT | `evidence/windows/win_04_programs_features.png` |
| WIN_04 | appxbundle: `Identity Version=0.6.9.0`, ký bằng chứng chỉ YomiHub | ĐẠT (kiểm tĩnh) | – |
| WIN_05 | zip portable: giải nén, chạy `YomiHub.exe 0.6.9+63`; M-Extension-Server và Tor tự chạy; đóng app thì mọi tiến trình con thoát | ĐẠT | ảnh `PRIVATE_*` (giữ trên máy) |
| WIN_06 | Cài appxbundle thật | CHƯA KIỂM: cần quyền quản trị để tin cậy `YomiHub-RootCA.cer` | – |
| WIN_07 | Gỡ cài đặt từ Cài đặt › Ứng dụng của Windows thật | ĐẠT – chủ dự án tự kiểm trên máy Windows khác (09/12/2026) | xác nhận của chủ dự án |

Lỗi tìm thấy và đã sửa trong lúc kiểm:
1. Cài đè khi app đang mở: Windows còn khoá `app_links_plugin.dll` vài giây, nên giải nén lỗi giữa chừng. Đã thêm chờ hết khoá và thử lại khi giải nén.
2. Lối tắt "Gỡ cài đặt YomiHub" không được tạo, vì `WScript.Shell` không lưu được tên tiếng Việt. Nay lưu dưới tên ASCII tạm rồi đổi tên.

Ghi chú: Setup chạy từ bên trong Claude Desktop (gói MSIX) ghi registry vào vùng ảo của Claude, nên Control Panel không thấy. Chạy Setup bình thường (bấm đúp) thì ghi đúng vào HKCU, như ảnh WIN_03.

## AVD Android 6 (API 23, x86_64)
| Mã | Nội dung | Kết quả | Bằng chứng |
|---|---|---|---|
| A6_01 | Cài đè 0.6.8 (4062) → 0.6.9 (4063), giữ thư viện; mở app | ĐẠT | `a6_01a_home_069.png`, `a6_01_splash_069.mp4` |
| A6_02 | Giới thiệu hiện "Beta (0.6.9)" | ĐẠT | `a6_01b_about_069.png` |
| A6_03 | Trình duyệt trong app (WebView Chromium cũ) mở `https://github.com/YomiHub-Project` có khiên xanh, không lỗi chứng chỉ | ĐẠT | `a6_02a_browser_https_github.png` |
| A6_04 | Dữ liệu và bộ nhớ mở bình thường | ĐẠT | `a6_03_data_storage_069.png` |
| A6_05 | Log: không có FATAL hay ANR | ĐẠT | `a6_04_logcat_app_069.txt` |

## AVD Android TV (API 34, x86 chạy bản armeabi-v7a qua dịch nhị phân)
| Mã | Nội dung | Kết quả | Bằng chứng |
|---|---|---|---|
| TV_01 | Cài đè 0.6.8 → 0.6.9; Thư viện TV hiện "Xem tiếp" | ĐẠT | `tv_01a_home_069.png`, `tv_01_splash_069.mp4` |
| TV_02 | Thanh bên chỉ có Thư viện, Cập nhật, Duyệt, Thêm. Màn Thêm, Cài đặt và Bật/Tắt tính năng có 0 lần "Truyện tranh", "Tiểu thuyết", "Booru", "Play Books", "Tủ Sách", "Novel", "Comic", "Manga" (kiểm qua uiautomator) | ĐẠT | `tv_02a_more_069.png`, `tv_02b_more_bottom_069.png`, `tv_03_settings_069.png`, `tv_03b_features_069.png` |
| TV_03 | Trình phát mở, có danh sách chất lượng 1080p→144p, D-pad chọn được chất lượng | ĐẠT | `tv_04c_player_osd_069.png` |
| TV_04 | Phát video liên tục | KHÔNG KẾT LUẬN ĐƯỢC: giả lập quá tải (khung hình 11–43 s) khi giải mã qua dịch nhị phân, giống 0.6.8 | `tv_04_playback_dpad_069.mp4`, `tv_04_logcat_app_069.txt` |

Màn Thêm của TV còn mục "Ebook & PDF" (xem tệp sách/PDF trên máy). Mục này giống 0.6.8, chủ dự án quyết định có giữ hay không.

## Samsung TV (Tizen)
- Ảnh `evidence/tizen/` do Google Antigravity chụp trên bản web Tizen chạy trong trình duyệt, không phải TV thật.
- Ảnh chọn máy chủ/chất lượng trước khi sửa (danh sách giả) đã bị loại. Bản `.wgt` cuối chỉ liệt kê "Tự động" và các nguồn thật.
- TV thật (UA55MU6500) đang tắt lúc kiểm (quét LAN cổng 26101 không thấy), nên **chưa kiểm trên TV thật**.

## VPN
Theo yêu cầu, VPN được kiểm bên ngoài ứng dụng, không nằm trong đợt này.
