# Kết quả kiểm thử YomiHub 0.7.3 – 15/12/2026

| Nhóm | Ca | Kết quả | Ghi chú |
|---|---|---|---|
| Tự động | `flutter test` 1 323 ca (dây chuyền lần 6) | ĐẠT | sync → test → apk → tv → win → pack → a6build → verify, tất cả exit 0 |
| Tự động | SHA256SUMS-0.7.3 (16 gói + `.wgt`) | ĐẠT | `sha256sum -c` |
| Note 9 (Android 10) | N1–N6 (bản lần 5): cài đè 0.7.2→0.7.3, Thư viện mẫu, trình đọc mở/lật/thoát không còn `RangeError`/`Invalid argument(s): 0`/`Null check`, phát phim 1080p, PiP, mở lại sau buộc dừng | ĐẠT | logcat sạch |
| Note 9 | N10 (APK phát hành): Thư viện không còn nút "Bộ lọc" đầu trang | ĐẠT | |
| Windows 11 x64 | W1 Setup cài đè 0.7.2 → 0.7.3 | ĐẠT | "Cài đặt YomiHub v0.7.3 thành công!" |
| Windows 11 x64 | W2 tiến trình `YomiHub.exe 0.7.3+10067`, Programs & Features 0.7.3, M-Extension-Server (`javaw`, JRE 21), Tor, Xray chạy | ĐẠT | |
| Windows 11 x64 | W3 không cửa sổ trắng; Thư viện Truyện tranh / Phim & Điện ảnh | ĐẠT | |
| AVD Android 6 (API 23) | cài + mở, Thư viện, trình đọc 1/4 → 2/4, Back | ĐẠT | `evidence/avd_android6/` |
| AVD Android TV (API 34) | màn chính chỉ phim, D-pad, Cài đặt sạch, Tạo bản sao lưu không Booru/Tủ Sách | ĐẠT | `evidence/avd_tv/` |
| Samsung TV (Tizen) | `.wgt` 0.7.3: ES5 12/12, ký author + distributor | ĐẠT (đóng gói) | chưa cài lên TV thật ở bản này |
| Tài liệu | README/changelog đối chiếu mã (GitHub Copilot C3) | Đã sửa 1 câu SAI + 5 câu phóng đại | |

Giới hạn: chưa tái hiện lại lần treo 14,6 s của trình phát trong log 13/12 (bản vá ghi vị trí bất đồng bộ đã áp, chưa đo được); Windows 7/x86/ARM32 không hỗ trợ; ARM64 Windows chưa kiểm máy thật.
