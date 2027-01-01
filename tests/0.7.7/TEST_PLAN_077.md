# Danh sách bài thử 0.7.7

Chủ dự án yêu cầu (01/01/2027 15:35): dùng lại các bài thử của phiên trước. Nguồn: `tests/0.7.6/RESULTS_076.md`, bổ sung bài của `tests/0.7.5`. Công cụ: `scripts/test/{avd,n9}_077.sh`, `tv_077_lib.sh`, `make_samples_077.py`, `tizen/tools/test/`. Cột "0.7.6" là kết quả lần trước; cột "0.7.7" chỉ điền sau khi thử trên gói cuối.

## A. Tự động
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| A1 | Toàn bộ kiểm thử đơn vị | 1.730 đạt, 2 bỏ qua, 1 hỏng khi máy bận | |
| A2 | `flutter analyze` | Không lỗi | |
| A3 | Samsung TV: `bridge`, `detail_cancel`, `source_errors`, `tv_e2e` | Đạt | |
| A4 | Nguồn phim Samsung TV với trang thật (`sources.mjs`) | 18/31 lấy được phim | |

## B. Galaxy Note 9 (Android 10, thư viện thật, chỉ cài đè)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| B1 | Cài đè giữ thư viện | Đạt | |
| B2 | Phim AVSub phát tiếp đúng chỗ, tua, hình trong hình | Đạt | |
| B3 | Anime47 sau khi đăng nhập | Đạt | |
| B4 | Thanh điều khiển hiện 3 giây với bút, chuột | Đạt | |
| B5 | Đọc truyện tiếp, Thống kê, Lập chỉ mục tải xuống, chi tiết, lối tắt (0.7.5) | Đạt | |
| B6 | Tải và xem ngoại tuyến | Chưa thử | |

## C. Android 14 (máy ảo x86_64)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| C1 | Nâng cấp từ bản trước giữ thư viện | Đạt | |
| C2 | Ba bộ AVSub, hình trong hình, tua, tốc độ | Bản 15:49 đạt; gói cuối bị Cloudflare chặn máy ảo | |
| C3 | Lời nhắc sau 15 giây, nút "Xem trang gốc" | Đạt | |
| C4 | 320 dp với cỡ chữ 1,5 lần; sao lưu, khôi phục; cập nhật tiện ích; Nguồn cục bộ (0.7.5) | Đạt | |

## D. Android 6.0 (máy ảo x86_64)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| D1 | Nâng cấp giữ dữ liệu (0.7.7: Isar 3.3.2 → 3.4.1 đã vá) | Đạt | |
| D2 | Thời gian mở app, đọc CBZ, cập nhật tiện ích, phim trên máy | Đạt | |
| D3 | YouTube | Chưa đạt (403, phải bấm "Xem trang gốc") | |

## E. Android TV 14 (máy ảo armv7)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| E1 | Nâng cấp giữ dữ liệu; tên "YomiHub Android TV" | Đạt (tên đổi sau) | |
| E2 | Không có Comic, Novel, Google Play Books, Booru, Tủ Sách | Đạt | |
| E3 | Phát, tạm dừng, xem tiếp, tua, bảng cài đặt, tốc độ bằng phím điều khiển | Đạt | |
| E4 | Đóng ô tìm về kính lúp; cửa sổ nhỏ ẩn khi vào Short; mở lại không đen màn (0.7.5) | Đạt | |

## F. Windows 11 x64
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| F1 | Setup.exe cài đè giữ dữ liệu, xoá tệp cũ còn sót | Đạt | |
| F2 | Bản portable; nội dung và chữ ký gói AppX | Đạt | |
| F3 | Phim AVSub trong trình phát của ứng dụng; trailer YouTube | Đạt | |
| F4 | Cửa sổ 800×600 trên 17 màn; thoát không còn tiến trình (0.7.5) | Đạt | |
| F5 | Cài trực tiếp `.appxbundle` | Chưa thử | |

## G. Samsung TV (UA55MU6500, Tizen 3.0)
| # | Bài | 0.7.6 | 0.7.7 |
|---|---|---|---|
| G1 | Cài đè giữ thư viện, lịch sử, vị trí xem, cài đặt | Đạt | |
| G2 | Nạp đủ nguồn (0.7.7: 42), mở 9 màn chính, không nút nào vượt mép | 41/41, đạt | |
| G3 | Chạy từng nguồn không phải 18+ | 20/31 phát được | |
| G4 | AVSub: tua, tạm dừng, bảng máy chủ, xem tiếp | Đạt | |
| G5 | BLVietsub (HLS fMP4), YouTube, VTV1, HiHiPhim, HHPanda | Đạt; YouTube 403 khi tua tới cuối | |
| G6 | Tập không có bản tiếng Việt thì báo lỗi, không mở tiếng khác | Đạt | |

## H. Bài thêm cho phần mới của 0.7.7
| # | Bài | 0.7.7 |
|---|---|---|
| H1 | Booru, Tủ Sách, Play Books, VPN sau khi tách gói: mở được, cài đặt cũ còn nguyên | |
| H2 | Chữ dọc kiểu Nhật: bật/tắt giữa chương giữ chỗ đọc | |
| H3 | Tạm dừng và tiếp tục hàng đợi tải; thẻ bộ lọc trong Thư viện; thẻ di cư | |
| H4 | HihiSex (Issue 11); nguồn vBook `210CB`; CBHentai | |
| H5 | Video ngắn bỏ qua bài không có phim | |
