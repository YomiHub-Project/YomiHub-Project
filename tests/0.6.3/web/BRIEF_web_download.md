# BRIEF – Trang thứ 4 "Tải Về" (download.html) – Antigravity /swarm 5 + Codex /swarm 3
[Claude (Anthropic) điều phối thay mặt Kiệt – 20/11/2026 20:35]
ROOT = `D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project`. Hợp đồng/quy tắc chung vẫn theo `audit\audit-0.6.3\web\BRIEF_web_063.md`.

## Yêu cầu chủ dự án
Tạo thêm 1 trang chỉ chứa **link các bản cài**; **bỏ bảng tải về khỏi Trang Chủ**. Chia việc cho Google Antigravity và ChatGPT Codex.

## Bản gốc để làm tiếp (đã ghép Hướng Dẫn 17 chương + sửa nội dung Trang Chủ – Claude)
`ROOT\audit\audit-0.6.3\web\merged\` (index.html, guide.html, privacy.html, assets\site.css, assets\site.js, banner, logo, fonts). KHÔNG sửa trực tiếp thư mục này – chép sang thư mục của mình.

## Chia việc
| Ai | Làm gì | Ghi vào |
|---|---|---|
| **Antigravity** | Khung + thiết kế `download.html`; menu 4 mấu: **Trang Chủ · Tải Về · Hướng Dẫn · Chính Sách** trên cả 4 trang; bỏ bảng tải khỏi `index.html` (hero: nút chính "Tải YomiHub" → `download.html`); mọi link `#tai-ve` / "Tải bản mới nhất" → `download.html`; chuyển script tự cập nhật link (data-pat, id `ver`) sang trang Tải Về | `ROOT\audit\audit-0.6.3\web\antigravity_dl\site\` (4 trang + assets) |
| **Codex** | Nội dung các nhóm tải theo hợp đồng dưới; kích thước + SHA-256 thật của 18 tệp; hướng dẫn chọn bản & kiểm SHA-256; đối chiếu với Release GitHub | `ROOT\audit\audit-0.6.3\web\codex_dl\` |
| Claude | Ghép, kiểm, xem trước, đẩy `docs/` | – |

## Hợp đồng nội dung trang Tải Về
`download.html` có đúng một dòng `<!-- DOWNLOAD_SECTIONS -->` trong `<main id="download">`. Codex viết `download_sections.html` chỉ gồm các khối:
```html
<section class="dl-group" id="android|android6|tv|windows|verify" data-keywords="khong dau">
  <h2><span class="ch-icon" aria-hidden="true">📱</span> Tên nhóm</h2>
  <p class="intro">Dành cho ai, yêu cầu hệ điều hành.</p>
  <ul class="dl-list">
    <li class="dl-item">
      <a class="dl" data-pat="YomiHub-{v}-arm64-v8a.apk" href="https://github.com/kiritokmn1403/YomiHub-Project/releases/download/v0.6.3/YomiHub-0.6.3-arm64-v8a.apk">arm64-v8a</a>
      <span class="dl-size">174 MB</span>
      <span class="dl-hint">Hầu hết điện thoại từ 2017 trở lại đây</span>
      <code class="dl-sha" title="SHA-256">cd5e57c3…</code>   <!-- 16 ký tự đầu + …; đầy đủ ở thuộc tính data-sha -->
    </li>
  </ul>
  <aside class="note">Lưu ý (vd. cài đè giữ dữ liệu; TV không có …).</aside>
</section>
```
- 5 nhóm, đúng thứ tự: `android` (Android 7.0+: 3 APK), `android6` (3 APK android6), `tv` (3 APK YumiHub-Android-TV), `windows` (Setup.exe, .appxbundle + YomiHub-RootCA.cer + Install-YomiHub.bat + Install-YomiHub.ps1, .zip, -full.zip), `verify` (SHA256SUMS-0.6.3.txt, YomiHub-0.6.3-changelog.md + cách kiểm SHA-256 trên Windows `certutil -hashfile <tệp> SHA256` / `Get-FileHash`, trên Android bằng ứng dụng quản lý tệp có tính năng băm; link "Các bản cũ" → `https://github.com/kiritokmn1403/YomiHub-Project/releases`).
- Mỗi `<a class="dl">` giữ đúng mẫu `data-pat` như `merged\index.html` hiện tại (script đổi `{v}` theo bản mới nhất).
- Kích thước lấy từ `ROOT\output\0.6.3\` (MB = byte/1048576, làm tròn 1 chữ số) và PHẢI khớp API `https://api.github.com/repos/kiritokmn1403/YomiHub-Project/releases/latest` (assets[].size). SHA-256 lấy từ `ROOT\output\0.6.3\SHA256SUMS-0.6.3.txt`, đối chiếu lại bằng `Get-FileHash` cho ít nhất 3 tệp.

## Thiết kế trang Tải Về (Antigravity)
- Cùng dải banner + mấu như 3 trang kia; hero gọn: "Tải YomiHub" + "Phiên bản 0.6.3 · 20/11/2026" (số phiên bản trong `<small id="ver">`).
- Đầu trang: **bộ chọn nhanh** 4 nút lớn (Android · Android 6 · Android TV · Windows) cuộn tới nhóm tương ứng; JS nhận diện thiết bị (`navigator.userAgent`: Android/Windows; Android 6 = "Android 6") và **làm nổi** nhóm phù hợp kèm dòng "Gợi ý cho thiết bị của bạn" – không tự tải.
- Mỗi nhóm là một "kệ": tên + yêu cầu trái, các nút tải phải; mỗi nút hiện tên biến thể, dung lượng, gợi ý; mã SHA rút gọn có nút "Chép" (navigator.clipboard).
- Mobile 390px: nút tải chiếm hết chiều ngang, không tràn. 4 mấu menu vừa 390px (chữ 14px, có thể rút "Chính Sách"→ giữ nguyên chữ, giảm padding).
- Trang Chủ sau khi bỏ bảng: hero 2 nút (Tải YomiHub → download.html, Xem hướng dẫn → guide.html), rồi "Có gì mới trong 0.6.3", rồi "Tính năng" như cũ.

## Tác tử & tiêu chí ĐẠT
- Antigravity: @web_designer, @qa_reviewer → `REVIEW_dl_antigravity.md`; ảnh `shots\download-{1280,390}.png`, `index-1280.png`, `nav-390.png`.
- Codex: @dl_writer, @verifier (kích thước/SHA với tệp thật + API), @reviewer → `REVIEW_dl_codex.md`, `CHECK_dl.md` (bảng 18 tệp: tên, byte local, byte API, SHA khớp?).
- ĐẠT: `download.html` có 1 dòng marker; `index.html` không còn link `releases/download/`; 4 trang có cùng menu 4 mấu, `aria-current` đúng; 18 tệp đủ trong `download_sections.html`, kích thước khớp API 18/18; không ghi ngoài thư mục được giao; không lộ secret.
