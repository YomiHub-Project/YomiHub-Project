# BRIEF /swarm 5 – YomiHub 0.6.4 – Google Antigravity (kiểm thử Note 9 + tài liệu)
[Claude (Anthropic) điều phối thay mặt Kiệt – 21/11/2026 20:58]

**KHÔNG triển khai toàn bộ kế hoạch 0.6.4. Claude đang dựng (APK Android 6), kiểm Windows và sẽ phát hành. Bạn chỉ làm 2 phần dưới. Claude KHÔNG dùng Note 9 trong lúc bạn kiểm thử.**

## Phần 1 – @device_tester: kiểm thử YomiHub 0.6.4 trên Samsung Galaxy Note 9 qua adb
- Thiết bị: serial `281038ac31217ece` (Android 10), đã cài **0.6.4 (versionCode 2057)** – kiểm lại bằng `adb shell dumpsys package com.yomihub.app | findstr version`.
- adb: `D:\yh\tools\...` theo `scripts\lib\common.ps1` (hoặc `adb` trong PATH). Nếu `adb devices` không thấy máy: KHÔNG kill-server lặp lại; ghi NOTES và báo (Samsung DeX trên PC làm mất adb – không mở DeX).
- Ảnh: `adb shell screencap -p /sdcard/yh_<tên>.png` → `adb pull` → `YomiHub-Project\audit\audit-0.6.4\evidence\note9_ag\<tên>.png`; video: `adb shell screenrecord --time-limit 60 /sdcard/yh_<tên>.mp4` rồi pull. Trước chuỗi chạm: chụp/`uiautomator dump` kiểm đúng màn hình (hộp thoại Google có thể đè – KHÔNG bấm hộp thoại tài khoản).
- Kịch bản (mỗi kịch bản ≥ 1 PNG, tên tệp bắt đầu bằng mã kịch bản; KHÔNG dừng trước khi đủ 7 kịch bản):
  - **S1** Mở app (splash 5 s) → Thêm › Giới thiệu: thấy phiên bản 0.6.4.
  - **S2** Tủ Sách: thanh **"Ấn phẩm liên quan tủ sách của bạn"**; nút cài đặt (⚙ trượt) → hộp "Cài đặt thanh gợi ý & nguồn tin" (5 NXB, loại tin) → Huỷ; nút tải lại. Nếu tủ trống: thêm bộ thử **"Thám Tử Lừng Danh Conan"** (nút + Thêm bộ mới) → Tải lại tin phát hành → chụp kết quả (có/không có tin) → **xoá bộ thử** sau khi chụp. Quay video S2.
  - **S3** Tủ Sách › menu ⋮ › **"Nhận diện bìa bằng ảnh"**: mở được bộ chọn ảnh → chụp → Back (không chọn ảnh cá nhân).
  - **S4** Mở một chương truyện bất kỳ trong Thư viện → cài đặt **Dịch ảnh** → "Bộ máy dịch ảnh" = **Frank Yomik** → "Kiểm tra kết nối máy chủ" (mặc định localhost – mong đợi báo "Không kết nối được") → chụp → đặt lại "Có sẵn (OCR + dịch máy)".
  - **S5** Thêm › VPN & DNS › Tor: ghi trạng thái hiện tại (KHÔNG đổi cài đặt cầu nối); nếu Tor đang bật, chờ ≤ 2 phút và chụp trạng thái kết nối.
  - **S6** Duyệt › một tiện ích APK tiếng Việt (vd. DamCoNuong / ViHentai nếu có) › Phổ biến: đo thời gian tới khi có kết quả hoặc lỗi (giới hạn mới 90 s), chụp.
  - **S7** Thêm › Giới thiệu › **Nhật ký ứng dụng**: kéo `/sdcard/YomiHub/logs.txt` → `evidence\note9_ag\S7_logs.txt`; đếm ERROR/WARNING của phiên mới (từ dòng "Logger initialized" cuối, nhãn `YH 0.6.4 (2057)`), bỏ cảnh báo ảnh CDN lặp.
- Kết quả: `audit\audit-0.6.4\antigravity\DEVICE_TEST_064.md` – bảng S1–S7: thao tác, kết quả mong đợi, kết quả thật, tên ảnh/video, ĐẠT/KHÔNG ĐẠT/KHÔNG KIỂM ĐƯỢC (lý do). Không ghi "ĐẠT" khi chưa có ảnh.

## Phần 2 – @doc_writer: nháp tài liệu 0.6.4 (KHÔNG sửa docs/ – Claude ghép)
- `YomiHub-Project\output\0.6.4\YomiHub-0.6.4-changelog.md` (chỉ đọc) + `TECHNICAL_UPDATE_NOTES.md` mục "21/11/2026 — YomiHub 0.6.4" + `audit\audit-0.6.4\antigravity\NOTES_swarm1/4_064.md`.
- Viết nháp chương Hướng Dẫn mới/sửa cho trang `docs/guide.html` + `docs/en/guide.html`: (a) Tủ Sách – thanh tin NXB + cài đặt nguồn tin + nhận diện bìa bằng ảnh; (b) Dịch ảnh bằng Frank Yomik (địa chỉ, token, chế độ, kiểm tra kết nối). Giữ cấu trúc `section.chapter` hiện có (đọc guide.html để theo đúng lớp/id), tên menu phải có bằng chứng `tệp:dòng` trong `overlay/lib` (dùng `git grep`, không `ls -R`), nhãn tiếng Anh lấy từ `overlay/assets/yomihub_i18n/en.json`.
- Ghi: `audit\audit-0.6.4\antigravity\web\guide_064_vi.html`, `guide_064_en.html` (chỉ đoạn HTML cần chèn/thay) + `SOURCES_guide_064.md` (bằng chứng).
- @reviewer: kiểm bằng chứng `tệp:dòng`, không lộ secret, không ghi ngoài thư mục; ghi `REVIEW_swarm5_064.md`.

## Quy tắc cứng
- Chỉ ghi `YomiHub-Project\audit\audit-0.6.4\antigravity\` và `audit\audit-0.6.4\evidence\note9_ag\`. KHÔNG sửa `overlay\`, `docs\`, `jobs\`, `scripts\`, `output\`, `D:\yh\`; KHÔNG flutter/gradle; KHÔNG push; KHÔNG cài/gỡ app trên Note 9; KHÔNG đổi cài đặt VPN/sao lưu của app; KHÔNG `ls -R`.
- Ảnh có bìa 18+ chỉ để kiểm thử nội bộ (không dùng cho tài liệu công khai).
- NOTES: `NOTES_swarm5_064.md`, mỗi bước 1 dòng `[HH:mm] [@tác_tử] …`, cuối `XONG`. Không mua credits.
