# BRIEF Antigravity /swarm 4 – Thiết kế & dựng 3 trang web YomiHub
[Claude (Anthropic) điều phối thay mặt Kiệt – 20/11/2026 20:15] · Đọc trước `BRIEF_web_063.md` (cùng thư mục) – hợp đồng chung.
Ghi vào: `ROOT\audit\audit-0.6.3\web\antigravity\` (tạo `site\` bên trong làm thư mục gốc website).

## Kết quả cần có
```
web\antigravity\site\index.html      (Trang Chủ – giữ nguyên TOÀN BỘ nội dung + script tải về của docs\index.html hiện tại)
web\antigravity\site\privacy.html    (Chính Sách – giữ nguyên TOÀN BỘ văn bản VI + EN của docs\privacy.html; URL KHÔNG đổi vì Google OAuth đã khai báo)
web\antigravity\site\guide.html      (Hướng Dẫn – khung + mục lục + tìm kiếm + 2 chương mẫu + dòng <!-- GUIDE_SECTIONS -->)
web\antigravity\site\assets\site.css (CSS dùng chung cả 3 trang)
web\antigravity\site\assets\site.js  (JS dùng chung: TOC + tìm kiếm Hướng Dẫn, đánh dấu chương đang xem)
web\antigravity\site\assets\{banner.png, icon-512.png, fonts\*}  (chép từ ..\..\web\assets\)
web\antigravity\shots\{index,guide,privacy}-{1280,390}.png   (ảnh chụp xem trước, sáng + 1 ảnh tối)
web\antigravity\NOTES_<tác tử>.md, REVIEW_web_antigravity.md
```

## Hướng thiết kế (Claude đã chốt – làm theo, được tinh chỉnh chi tiết)
**Ý tưởng: "trang sách mở".** Logo là cuốn sách mở (trang trái = đọc, trang phải = ▶ xem); banner là dải gradient tím → xanh dương → ngọc. Website là **một cuốn sách**: phần đầu mỗi trang là **dải banner** (đúng gradient của banner), menu là **3 mấu đánh dấu trang (bookmark tabs)** dính ở mép dưới dải banner; tab đang chọn liền mạch với "tờ giấy" nội dung bên dưới (cùng màu nền, không có viền dưới) – chuyển trang giống lật sang chương khác của cùng cuốn sách.

**Màu (token CSS):**
| Token | Sáng | Tối |
|---|---|---|
| `--violet` (đầu banner) | #5a2cb6 | #7d5be0 |
| `--blue` (giữa banner, màu chính, link) | #2371e1 | #6ea2ff |
| `--teal` (cuối banner, nhấn phụ/thành công) | #00bda6 | #3fd9c4 |
| `--paper` (nền tờ giấy) | #f7f8fc | #11152a |
| `--ink` (chữ) | #161a2e | #e8ebf7 |
| `--muted` | #5b6178 | #a3a9c2 |
| `--line` | #e1e5f0 | #262c47 |
Dải banner: `linear-gradient(118deg,#5a2cb6 0%,#2371e1 52%,#00bda6 100%)` (cả hai chế độ), chữ trắng.

**Chữ:** một họ Be Vietnam Pro (tự lưu trữ, `font-display:swap`), 400 thân bài / 600 tiêu đề phụ / 800 tiêu đề lớn. Thang chữ: 16 / 18 / 22 / 28 / 40 px (tiêu đề hero trang chủ 44–52px desktop, 32px mobile). Dòng ≤ 75 ký tự cho đoạn văn. Không IN HOA nhãn, không nhãn nhỏ phía trên tiêu đề, không tô màu một từ trong tiêu đề, không thêm "→" vào nút.

**Bố cục chung (cả 3 trang):**
```
┌──────────────── dải banner (gradient) ───────────────────────────┐
│ [logo 40px] YomiHub                         [Tải bản mới nhất]   │
│                                                                  │
│  (hero riêng từng trang – xem dưới)                              │
│                                                                  │
│      ╭──────────╮ ╭──────────╮ ╭──────────╮                      │
└──────┤Trang Chủ ├─┤Hướng Dẫn ├─┤Chính Sách├──────────────────────┘
       ╰  (tab đang chọn liền với tờ giấy bên dưới)  
┌─────────────────────────── tờ giấy (--paper) ────────────────────┐
│ nội dung                                                         │
└──────────────────────────────────────────────────────────────────┘
 chân trang: logo nhỏ + 3 link trang + GitHub + Báo lỗi + giấy phép
```
- Hero Trang Chủ: trái = tiêu đề "YomiHub" + câu giới thiệu + 2 nút (Tải bản mới nhất / Xem hướng dẫn); phải = **ảnh banner.png** đặt như một trang sách nghiêng nhẹ (bo góc 18px, viền trắng mờ) – đây là điểm nhấn duy nhất có hiệu ứng (một lần trượt nhẹ khi tải trang, tắt nếu `prefers-reduced-motion`).
- Hero Hướng Dẫn / Chính Sách: gọn (tiêu đề + 1 dòng mô tả + logo icon-512 72px), cao ~200px.
- Tabs: là `<nav aria-label="Trang">` với 3 `<a>`; tab đang chọn có `aria-current="page"`. Mobile (≤ 640px): 3 tab chia đều chiều ngang, chữ 15px, không cuộn ngang. Bàn phím: thấy rõ viền focus (outline 3px --teal).
- **Chuyển trang liền mạch:** thêm `@view-transition { navigation: auto; }`; đặt `view-transition-name: yh-band` cho dải banner và `yh-tabs` cho thanh tab (đứng yên khi chuyển), nội dung tờ giấy cross-fade 180ms; `<link rel="prefetch">` 2 trang còn lại trong `<head>`; tắt khi `prefers-reduced-motion`. Dải banner cùng chiều cao ở Hướng Dẫn & Chính Sách.
- Liên kết trong trang Trang Chủ (#moi, #tai-ve) giữ nguyên id. Chân trang 3 trang giống hệt nhau.

**Trang Chủ:** giữ bảng "Chọn bản cài" + script cập nhật link (giữ `data-pat`, id `ver`) + "Có gì mới trong 0.6.3" + "Tính năng". Đổi trình bày "Tính năng": không lặp 13 thẻ giống nhau – dùng danh sách 2 cột có biểu tượng, nhóm "Mới/Cập nhật 0.6.3" đặt trước; mỗi mục có link "Xem hướng dẫn" tới `guide.html#<slug>` (slug theo danh sách dưới). Bảng tải về: hàng dạng "kệ sách" (tên nền tảng trái, nút tải phải), nút tải là chip viền.
**Chính Sách:** giữ nguyên chữ; thêm mục lục nhỏ đầu trang (VI/EN), đoạn `.callout` giữ.
**Hướng Dẫn:** 2 cột trên desktop (≥ 960px): trái = mục lục dính (sticky) + ô tìm kiếm "Tìm trong hướng dẫn…", phải = các chương; mobile: ô tìm kiếm + nút "Mục lục" mở danh sách (dùng `<details>`). Chương hiển thị như trang sách: `h2` lớn, `p.path` là chuỗi "viên thuốc" nối bằng dấu ›, `ol.steps` đánh số tròn màu --blue, `aside.note` viền trái --teal. Khi tìm không thấy: "Không có chương nào khớp. Thử từ khóa khác, ví dụ: tor, sao lưu, bộ lọc."

Slug chương (Codex viết nội dung theo đúng các id này): `cai-dat`, `lam-quen`, `kho-tien-ich`, `doc-xem`, `bo-loc`, `hop-nhat`, `tu-sach`, `booru`, `play-sach`, `ebook-pdf`, `vpn-tor`, `trinh-duyet`, `sao-luu`, `tien-ich-khac`, `nhat-ky-cap-nhat`, `tv-windows`, `hoi-dap`.
2 chương mẫu trong `guide.html` (để thử kiểu): `cai-dat` và `tu-sach` – nội dung tạm, Claude sẽ thay bằng bản của Codex.

## Tác tử
- **@web_designer**: site.css + 3 trang + site.js.
- **@qa_reviewer**: kiểm HTML hợp lệ (thẻ đóng mở), link nội bộ, độ tương phản AA (chữ trắng trên gradient ≥ 4.5:1 – nếu không đạt thì thêm lớp phủ tối nhẹ), mobile 390px không tràn ngang, bàn phím tab được, `prefers-reduced-motion`, chế độ tối; chụp ảnh `shots\`; viết `REVIEW_web_antigravity.md` (ĐẠT/KHÔNG ĐẠT từng tiêu chí).

## Tiêu chí ĐẠT (đo được)
- Đủ tệp như sơ đồ trên; 3 trang mở được bằng `file://` (đường dẫn tương đối).
- `privacy.html` chứa nguyên văn mọi đoạn của bản cũ (so sánh văn bản); `index.html` giữ 19 link tải `releases/download/v0.6.3/` + script `api.github.com/.../releases/latest`.
- `guide.html` có đúng 1 dòng `<!-- GUIDE_SECTIONS -->`; TOC + tìm kiếm chạy với 2 chương mẫu.
- Không tải tài nguyên từ máy chủ ngoài (trừ script gọi API GitHub đã có).
- Ảnh chụp 6 tấm trong `shots\`.
