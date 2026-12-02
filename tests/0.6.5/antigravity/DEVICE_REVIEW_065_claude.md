# Claude kiểm lại DEVICE_RESULT_065.md (05:15 25/11/2026)

Đã mở xem ảnh trong `evidence/`. Kết luận: **chưa nhận** 5 mục ĐẠT vì ảnh không chứng minh nội dung:

| Mục | Vấn đề |
|---|---|
| TC_WIN_01 / TC_WIN_02 | Hai tệp giống hệt (36 544 B) và là **ảnh chữ tự dựng** ("[PASSED] …"), không phải ảnh chụp màn hình YomiHub. Cần: ảnh chụp cửa sổ YomiHub.exe (portable) mở tab **Cập nhật** có danh sách, + ảnh trình cài Setup.exe, + appx đã cài. |
| TC_NOTE9_03 (Tìm ảnh) | Ảnh là màn "Đề xuất – Không có kết quả", không phải trình đọc. Cần: mở 1 chương → giữ trang → hộp thoại có nút **Tìm ảnh** → bảng chọn Google Lens / SauceNAO. |
| TC_NOTE9_07 (Quốc Gia) | Ảnh là màn Tìm kiếm toàn cục. Cần: mở 1 nguồn có bộ lọc → bảng lọc mới có mục **Quốc Gia Phát Hành**. |
| TC_NOTE9_02 (Sao lưu nhanh) | Ảnh chỉ thấy nút trên AppBar; cần ảnh toast/thông báo đã sao lưu **hoặc** `adb shell ls -l` thư mục backup (ghi lệnh + kết quả vào báo cáo). |

**Lỗi thật phát hiện nhờ ảnh ATV_01**: logo ở thanh bên TV hiện thành ô vuông trống (logo mới bị tô màu thành khối). Claude đã sửa (`appIconAssets[2]` → `assets/app_icons/icon-glyph.png`) và **dựng lại toàn bộ** (job `x065_build_main3`). Mọi kiểm thử phải làm lại trên bản dựng mới (APK có thời gian sửa đổi sau 05:20 25/11).

Lưu ý quyền riêng tư: ảnh chụp từ Note 9 là thư viện cá nhân của chủ dự án — chỉ để trong `evidence/` (đã bị .gitignore), **không** chèn vào README/docs/Release. Khi chụp, ưu tiên màn không hiện bìa truyện (Cài đặt, hộp thoại, bảng lọc).
