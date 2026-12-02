# Đoạn bổ sung changelog 0.6.5 (để Claude chèn vào `release/YomiHub-0.6.5-changelog.md`)

Lưu ý: sau khi chèn, hash của changelog đổi → sinh lại `SHA256SUMS-0.6.5.txt` (xem RELEASE_PRECHECK_065.md mục 3#2).

## A. Chèn vào mục "Cải tiến"/tính năng — phần 🇻🇳 Tiếng Việt (trước dòng "**Lỗi đã sửa**", ~dòng 28)

- **Bộ lọc Quốc Gia nhận thêm nguồn đặt tên "Type":** nhiều nguồn (như Comick) đặt bộ lọc quốc gia phát hành là "Type"/"Loại" với lựa chọn Manga / Manhwa / Manhua hoặc Nhật / Hàn / Trung; nay YomiHub nhận diện theo giá trị các lựa chọn và đưa vào ô **Quốc Gia Phát Hành** (`filter_v2_classifier.dart:519–572`).

## B. Thay dòng "**Đã biết:**" (dòng 38) bằng (thêm ý cuối)

- **Đã biết:** chưa sao lưu cách hiển thị/sắp xếp riêng từng Danh Mục; Danbooru có thể bị Cloudflare chặn khi WebView và tiện ích đi khác đường mạng (bật/tắt VPN cho cả hai); TeraBox chưa hỗ trợ; **trình duyệt trong app trên Windows có thể báo `ERR_PROXY_CONNECTION_FAILED` khi trong cài đặt VPN bạn bật dịch vụ (Tor/WARP/proxy/đường hầm) cho WebView nhưng dịch vụ chưa chạy — hãy bật dịch vụ đó lên, hoặc tắt phạm vi WebView/Trình duyệt rồi khởi động lại YomiHub** (`vpn_service.dart:394–400`; sẽ sửa ở 0.6.6).

## C. English — insert before "**Fixes**" (~line 56 of the EN part)

- **Country filter now recognises sources that call it "Type":** many sources (e.g. Comick) expose the country/origin filter as "Type" with options Manga / Manhwa / Manhua or Japan / Korea / China; YomiHub now detects it from the option values and places it in the **Country of origin** slot (`filter_v2_classifier.dart:519–572`).

## D. English — replace the "**Known issues:**" line (~line 80)

- **Known issues:** per-category display/sort settings are not backed up yet; Danbooru may be blocked by Cloudflare when the WebView and the extension use different network routes (toggle VPN for both); TeraBox is not supported; **the in-app browser on Windows may show `ERR_PROXY_CONNECTION_FAILED` when the VPN settings route the WebView through a service (Tor/WARP/proxy/tunnel) that is not running yet — start that service, or turn off the WebView/Browser scope and restart YomiHub** (`vpn_service.dart:394–400`; fix planned for 0.6.6).

## Ghi chú cho Claude
- Số "14 tính năng mới" (dòng 11/53) có thể cần +1 nếu bạn tính mục A là tính năng riêng; tôi không đổi số.
- Đã kiểm vị trí: dòng 28 = "Lỗi đã sửa", dòng 38 = "Đã biết" (VI), dòng 80 = "Known issues" (EN) trong `release/YomiHub-0.6.5-changelog.md` hiện tại; dòng EN "Fixes" chưa xác minh số dòng chính xác — hãy chèn cạnh tiêu đề tương ứng.
