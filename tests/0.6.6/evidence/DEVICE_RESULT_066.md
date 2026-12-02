# Kết quả kiểm thiết bị 0.6.6 (Claude, 26/11/2026)
| Thiết bị | Gói | Kết quả | Bằng chứng |
|---|---|---|---|
| Note 9 (Android 10, thật) | YomiHub-0.6.6-arm64-v8a.apk | ĐẠT – cài đè 0.6.5→0.6.6 (2059) giữ dữ liệu; "Giới thiệu" không bị thanh điều hướng che; Duyệt OK | note9_claude/ (ảnh + video, có bìa người lớn – không công khai) |
| AVD YomiHub_TV_API34 (abilist x86,armeabi-v7a) | YumiHub-Android-TV-0.6.6-armeabi-v7a.apk (x86_64 báo NO_MATCHING_ABIS như 0.6.5) | ĐẠT – versionCode 1059, LEANBACK; thanh bên chỉ Thư viện / Cập nhật / Duyệt / Thêm (không Truyện tranh, Tiểu thuyết, Play Books, Booru, Tủ Sách); D-pad chọn "Duyệt phim" mở Duyệt, trang "Chưa cài nguồn" căn giữa (UI-15); fg=com.yomihub.app | avd_tv/ tv01…tv05, tv066_dpad.mp4 |
| AVD OOS_Android6_API23 (x86_64) | YomiHub-0.6.6-android6-x86_64.apk | ĐẠT – versionCode 4059; mở app, 6 tab dưới (Thư viện, Booru, Tủ Sách, Cập nhật, Duyệt, Thêm) không bị che; D-pad mở hộp thoại Xóa (thư viện trống, Hủy) | avd_a6/ a601…a605, a6066_nav.mp4 |
| Windows 10/11 x64 | zip / full.zip / Setup.exe / appxbundle | Kiểm tĩnh ĐẠT (bước verify: tệp thực thi đủ, full.zip có MExtensionServer-v1.0.8-r1.jar + JRE, Setup PE hợp lệ, appx manifest). **Chưa chạy thử**: YomiHub.exe đang mở trên máy Kiệt lúc 06:15 → job tự huỷ để không đụng dữ liệu. | windows/ |
SHA256SUMS-0.6.6.txt: `sha256sum -c` 17/17 OK (changelog cập nhật mục Cải tiến + Đã biết, băm đã cập nhật).
