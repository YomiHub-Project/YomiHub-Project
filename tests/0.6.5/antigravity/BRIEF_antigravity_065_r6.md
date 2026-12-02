# Antigravity — đợt 6: kiểm thử AVD Android TV + Windows (giao 08:12 25/11/2026)
Note 9 (thiết bị thật của chủ dự án) do **Claude** tự kiểm — Antigravity KHÔNG chạm vào 281038ac31217ece (STOP_DEVICE.txt vẫn hiệu lực).

## Phạm vi của Antigravity
A. **AVD Android TV** (YomiHub_TV_API34) với `output\0.6.5\YumiHub-Android-TV-0.6.5-x86_64.apk` — CHỈ khi tệp có thời gian sửa **sau 07:48 25/11** (bước tv đang dựng; hiện vẫn là bản 24/11 → chờ).
  - TV1: thanh bên có logo hình sách + nút play (KHÔNG phải ô vuông); ảnh chụp.
  - TV2: không có Comic/Truyện tranh, Novel/Tiểu thuyết, Google Play Books, Booru, Tủ Sách (dùng `uiautomator dump` liệt kê nhãn + ảnh).
  - TV3: D-pad duyệt được tab Duyệt/Thêm; mở trang Giới thiệu (logo).
B. **Windows** (sau khi bước win/pack tạo tệp mới, thời gian sửa sau 07:48 25/11): chạy bản portable `YomiHub-0.6.5-windows-x64.zip` giải nén vào `audit\audit-0.6.5\scratch\win_portable\` (không cài vào máy), chụp **cửa sổ YomiHub thật**:
  - W1: tab Cập nhật mở được, không treo/không Stack Overflow (ảnh + trích log `[Lỗi` nếu có).
  - W2: tab Thêm có logo sách + play.
  - W3: Trình duyệt trong app mở 1 trang (kiểm lỗi "Tạo WebView thất bại" đã hết).

## Quy tắc kiểm thử (bắt buộc — lý do: vòng 2 chạm mù vào TikTok/TeamViewer)
1. **Trước MỖI thao tác** kiểm gói/cửa sổ đang ở trước: Android `dumpsys activity activities | grep mResumedActivity` phải chứa `com.yomihub.app`; Windows cửa sổ trước phải là YomiHub.exe. Sai → dừng, không chạm.
2. Chỉ chạm theo **nhãn** (uiautomator dump → bounds của node có text/content-desc), không chạm toạ độ mù. Mẫu sẵn: `jobs\n9lib.ps1` (hàm Fg/IsYomi/Shot/Dump/TapText) — chép và đổi serial thành emulator.
3. Không dùng phím Back ở màn gốc (sẽ thoát app). Mở app bằng `am start -n com.yomihub.app/com.kodjodevf.mangayomi.MainActivity`.
4. Mỗi ảnh ghi kèm dòng `fg=` của lúc chụp vào báo cáo. Không ảnh chữ tự dựng. Không 2 ca dùng chung 1 ảnh.
5. Kết quả `antigravity/DEVICE_RESULT_065_v3.md` (TV1–3, W1–3: ĐẠT/LỖI + đường dẫn ảnh + fg). Tiến độ 5 phút/lần `NOTES_r6.md`, xong `DONE_r6.txt`.
Quy tắc chung: không sửa overlay/docs, không bí mật, không xoá tệp.
