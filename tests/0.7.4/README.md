# Kiểm thử YomiHub 0.7.4 (0.7.4+10069)

Bằng chứng kiểm thử công khai cho bản phát hành [v0.7.4](https://github.com/YomiHub-Project/YomiHub-Project/releases/tag/v0.7.4). Ảnh và video Android quay trên máy ảo; ảnh trên điện thoại thật có thư viện cá nhân nên không đăng. Ảnh Windows chỉ lấy khung cửa sổ của app, bỏ màn hình có thư viện cá nhân. Ảnh máy ảo Android 6 và Android 14 gồm cả các bản thử trước bản cuối.

- `RESULTS_074_claude.md`: bảng kết quả bản cuối theo từng máy, gồm cả mục chưa thử.
- `evidence/avd_android14/`: tải phim, RoPhim sau khi đổi tên miền, VPN, lúc hết bộ nhớ.
- `evidence/avd_android6/`: YouTube, VPN qua Tor, mở lại app.
- `evidence/avd_tv/`: thư viện, YouTube, Back về thư viện, chi tiết phim.
- `evidence/windows/`, bản phát hành: `cai_de_*` (cài đè 0.7.3.1), `nextphim_danh_sach`, `phim_dang_phat`, `portable_xem_tiep` (bản portable mở tiếp đúng chỗ đang xem). Ô thư mục cài đặt trong ảnh cài đè đã che.
- `evidence/windows/`, các bản thử trước bản cuối: `youtube_trang_dang_phat`, `cua_so_video_nho`, `hoi_giu_shader`, `vpn_tor`.
- `evidence/video/`, quay trên bản phát hành, không thu tiếng:
  - `android14_phat_phim_o_nho_mo_lai.mp4`: phát phim, thu vào ô nhỏ, mở lại app thì phim chạy tiếp.
  - `android6_mo_lai_va_doc_truyen.mp4`: bấm Back, mở lại app, mở truyện thử.
  - `android_tv_mo_lai_va_youtube.mp4`: mở lại app, phát phim, tự chuyển sang trang YouTube.
