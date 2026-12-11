# Kết quả thử thiết bị YomiHub 0.7.0 (Claude)

Cập nhật: 11/12/2026 05:55. Quy tắc 33: chỉ ghi ĐẠT khi đã xem ảnh đúng màn hình, đúng bản dựng.
Bằng chứng: `audit/audit-0.7.0/evidence/` (`device_070/note9`, `avd6`, `avdtv`). Tệp `PRIVATE_*` không đẩy lên GitHub.

## Bản dựng
- Lần 1 (10/12 23:01): đủ 17 tệp, verify đạt.
- Thử trên Note 9 lần 1 phát hiện lỗi: refresh token Google `invalid_grant` gây HTTP 400 lặp lại mỗi lần sao lưu, trong khi app vẫn báo "Đã kết nối".
- Bản sửa: `cloud_backup_service.dart accessToken()` xoá phiên và ném `CloudInputError` "hãy kết nối lại" (66 ngôn ngữ). Thêm test, analyze sạch.
- Lần 2 (bản có sửa lỗi): apk 00:02, tv 00:32, win 05:54, pack 05:57, a6build 06:23, a6copy, verify 06:25, tất cả exit 0. Bước win lần đầu chết lúc 00:37 vì Claude Desktop tự cập nhật, đã chạy lại.
- Verify lần 2: APK điện thoại, android6, TV mỗi gói 1 Client ID (TV); zip Windows 2 Client ID; logo mới khớp trong mọi APK/zip. SHA256SUMS có 17 tệp (tạo lại sau khi thêm mục changelog invalid_grant).

## Note 9 (SM-N960N, Android 10, APK arm64)
| Mục | Kết quả | Bằng chứng |
|---|---|---|
| Cài đè 0.6.9 → 0.7.0, giữ dữ liệu | ĐẠT | dumpsys versionCode 2064 |
| Mở lạnh | ĐẠT, 0,9 s | PRIVATE_v01_coldstart_070.mp4, PRIVATE_01_home_070.png |
| Logo mới (màn Thêm) | ĐẠT | 02_more_070.png |
| Sao lưu Google Drive (bản 1) | LỖI → đã sửa | log `invalid_grant` |
| Sao lưu Google Drive (bản 2): token hết hạn → báo kết nối lại, trạng thái chưa kết nối | ĐẠT | 05_gdrive_after_fix_070.png, PRIVATE_v02_gdrive_relogin_070.mp4 |
| Đăng nhập TV-code: mở trang Google "Kết nối thiết bị", app hiện mã | ĐẠT (dừng ở màn mã, không nhập tài khoản) | PRIVATE_07/08_*.png |
| Trình đọc truyện (TruyenQQ, Yêu Thần Ký ch.723) mở và hiện trang | ĐẠT | 19_reader_truyenqq.png, v03_reader_truyenqq_070.mp4 |
| Các tab Booru, Tủ Sách, Duyệt, Phim, Tiểu thuyết, Play Books mở được | ĐẠT | PRIVATE_1x/2x_*.png, PRIVATE_v04_tabs_tour_070.mp4 |
| Chạm chương/tập của mục có nguồn tiếng Anh không bật (Truyện Hentai 18+ EN, AnimeOnsen EN): app im lặng, không mở | GHI NHẬN (hành vi gốc `pushMangaReaderView` khi nguồn không hoạt động; 0.7.1 nên báo "nguồn chưa bật/đã gỡ") | PRIVATE_15*.png, PRIVATE_v05_episode_tap_070.mp4 |
| Tiểu thuyết Hako: HandshakeException, 0 chương | LỖI NGUỒN (mạng/máy chủ, không phải app) | log |
| Log 0.7.0: ERROR | 1 (lỗi invalid_grant của bản 1, đã sửa), WARNING 7 | PRIVATE_YomiHub-log_070.txt |

## AVD Android 6 (OOS_Android6_API23, APK android6 x86_64)
- Cài, mở vào thư viện, thanh dưới đủ mục: ĐẠT (`avd6/02_home.png`).
- Không có FATAL hay ANR.

## AVD TV (YomiHub_TV_API34, APK TV armeabi-v7a)
- Lần 1: máy ảo thoát giữa chừng.
- Lần 2: ĐẠT. Mở được, có logo mới, thanh bên chỉ có Thư viện/Cập nhật/Duyệt/Thêm.
- Cây giao diện: 0 lần xuất hiện Truyện tranh, Tiểu thuyết, Play Books, Booru, Ebook, Tủ Sách (`avdtv/02_home.png`, `02_home.xml`).

## Samsung TV
- Quét LAN 192.168.1.0/24 cổng 26101: không máy nào mở (TV tắt hoặc Developer Mode tắt).
- Chưa cài .wgt. Gói .wgt đã ký và kiểm ES5 12/12.

## Windows
- Kiểm tĩnh zip (445 mục): YomiHub.exe, data/app.so, MES jar, tor.exe, xray.exe có đủ. Verify: 2 Client ID, logo khớp.
- Chạy thử Setup: CHỜ chủ dự án cho phép đóng YomiHub 0.6.9 đang chạy trên máy này.

## 6. Thử Windows Setup 0.7.0 (11/12 06:41–07:02) và lỗi chặn

- Setup 0.7.0 cài đè 0.6.9: ĐẠT. Hộp "Cài đặt YomiHub v0.7.0 thành công"; YomiHub.exe ProductVersion 0.7.0+64.
  - Registry Uninstall vẫn ghi DisplayVersion 0.6.9: kiểm lại sau khi dựng lại.
- App mở, logo mới: ĐẠT.
- Google Drive (Windows): ĐẠT.
  - Log: luồng=loopback, "Mở trình duyệt để đăng nhập Google (loopback 61449)".
  - Cốc Cốc mở trang "Đăng nhập – Tài khoản Google".
  - Bấm Hủy thì app báo "Đã hủy đăng nhập Google". Không nhập tài khoản.
- **Đóng app: KHÔNG ĐẠT (lỗi chặn).**
  - Cửa sổ ẩn ngay; log ghi "[Thoát] dừng 4 tiến trình phụ trong 14 ms".
  - Tiến trình YomiHub.exe vẫn sống hơn 120 s, không còn cửa sổ, 1 luồng, chiếm trọn 1 nhân CPU (CPU tăng 5 s mỗi 5 s).
  - Tôi đã dừng tiến trình này (PID 38260, do tôi mở).
- Sửa:
  - Thêm WinProc.terminateSelf(), dùng TerminateProcess(GetCurrentProcess) thay cho exit(0). Áp dụng ở main.dart onWindowClose và ở download_file_screen.dart (2 đường tự đóng để cập nhật).
  - Test yh_070_win_exit_test (mới) và yh_070_win_close_test (cập nhật): 6/6 đạt. analyze: 0 lỗi.
- **Quy tắc 21 (mã phát hành = mã đã dựng):**
  - Bản sửa nằm trong lib/ dùng chung, nên APK phone/TV/android6 dựng trước 07:02 không chứa nó.
  - Lựa chọn (b): dựng lại apk, tv, pack, a6build, a6copy, verify sau khi win/pack/verify xong. Mọi gói khi đó cùng một mã nguồn như tag v0.7.0.
  - Không chọn (a): main.dart là tệp dùng chung, không tách riêng cho Windows được.

## 7. Thử lại Windows sau khi sửa (bản win dựng 07:16, 11/12)

- Setup cài đè: ĐẠT.
  - YomiHub-Setup.log: "100% Cài đặt hoàn tất thành công!" và đã đăng ký HKCU Uninstall.
  - data\app.so mới (07:13).
  - Ghi chú: đọc registry từ trong ứng dụng Claude vẫn thấy DisplayVersion 0.6.9. Đây là bản sao HKCU riêng của ứng dụng, không phải registry thật. Log Setup xác nhận đã ghi; chủ dự án có thể xem trong Cài đặt › Ứng dụng.
- Đóng app (bản Setup): ĐẠT, hai lần.
  - Tiến trình thoát 0,2 s và 0,1 s sau khi bấm X.
  - javaw, tor, xray không còn tiến trình nào.
  - Log: "[Thoát] dừng 4 tiến trình phụ trong 7 ms".
  - Video: evidence/windows_070/PRIVATE_v02_close_fix_070.mp4 (45 s). Đặt tên PRIVATE vì quay cả thư viện riêng.
- Zip portable: ĐẠT.
  - YomiHub.exe 0.7.0+64, cửa sổ hiện sau 4 s, khởi chạy javaw/tor/xray.
  - Đóng (WM_CLOSE) sau 1,1 s, không còn tiến trình phụ.
- Appxbundle: CẦN ADMIN, để chủ dự án tự làm.
  - Add-AppxPackage không có quyền admin báo 0x800B0109: chứng chỉ gốc chưa được tin cậy. Máy chỉ có CN=YomiHub-Project trong LocalMachine\TrustedPeople.
  - Cách làm: chạy Install-YomiHub.bat bằng quyền Administrator (nhập YomiHub-RootCA.cer vào Root), sau đó cài .appxbundle.

- 11/12 08:33: chủ dự án xác nhận Cài đặt › Ứng dụng hiện YomiHub 0.7.0 → DisplayVersion ĐẠT (bằng chứng: xác nhận của chủ dự án).
