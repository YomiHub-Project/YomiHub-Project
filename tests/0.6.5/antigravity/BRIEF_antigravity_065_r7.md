# Antigravity — đợt 7: AVD Android 6.0 (giao 09:32 25/11/2026)
APK: `output\0.6.5\YomiHub-0.6.5-android6-x86_64.apk` (203 944 390 B, 09:20 25/11, đã có logo icon-glyph — Claude kiểm sha256).
Thiết bị: AVD OOS_Android6_API23 (KHÔNG chạm Note 9 — STOP_DEVICE.txt vẫn hiệu lực).
Ca:
- A6-1: cài (adb install -r), mở app không văng; ảnh màn Thư viện + `dumpsys package com.yomihub.app | grep versionName` (phải 0.6.5).
- A6-2: tab Thêm có logo sách + play; trang Giới thiệu ghi 0.6.5.
- A6-3: mở Duyệt → 1 nguồn bất kỳ tải được danh sách (ảnh); nếu lỗi chứng chỉ/TLS ghi nguyên văn lỗi.
- A6-4: Sao lưu nhanh (nút "Sao lưu" thanh Thư viện) tạo tệp .backup (ls -l thư mục backup trước/sau).
Quy tắc r6 giữ nguyên (kiểm fg trước mỗi thao tác, chạm theo nhãn, mỗi ảnh ghi fg=, ảnh khác nhau, không ảnh chữ).
Kết quả: thêm mục "Android 6" vào DEVICE_RESULT_065_v3.md; ảnh evidence/android6_v3/. Tiến độ 5 phút/lần NOTES_r7.md, xong DONE_r7.txt.
