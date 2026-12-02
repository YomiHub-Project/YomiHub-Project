# Khoảng trống tích hợp YomiHub 0.6.5

Ngày rà soát: 24/11/2026 (ICT). Phạm vi: 16 nhóm trong brief; chỉ nghiên cứu và đọc mã. Không chạy build/test, không xác nhận ĐẠT vận hành. Các đường dẫn và dòng là ảnh chụp mã đang được Claude chỉnh đồng thời; cần kiểm lại trước khi áp dụng.

## Cách đọc

“Có một phần” là có bằng chứng mã, không đồng nghĩa đã nhập toàn bộ project. “Chưa xác minh” không đồng nghĩa không tồn tại. Ba đề xuất mỗi nhóm là thiết kế cho người triển khai, không phải thay đổi đã thực hiện. Với Android 6 và Windows, ưu tiên Dart/Flutter thuần; mọi plugin/native phải kiểm minSdk, ABI, Windows runner riêng. Không suy từ thuật toán đa nền tảng thành cam kết Windows 7/x86/ARM.

## 1. Yomikiru

Nguồn README: https://github.com/mienaiyami/yomikiru — đọc nội dung cục bộ, archive/PDF/EPUB, bookmark, lịch sử, lọc thư viện, nhiều bố cục, AniList.

Có một phần: phím bổ sung ở `overlay/lib/yomihub/integrations/yomikiru_reader_enhancer.dart:29`, được gọi tại `overlay/lib/modules/manga/reader/mixins/reader_gestures.dart:82`; EPUB parser ở `overlay/lib/yomihub/reader/ebook_reader_screen.dart:44`. Chưa xác minh tương đương toàn bộ archive/EPUB upstream.

1. P1: bookmark ổn định theo ID tệp + chương/trang; lưu Dart model, khôi phục sau đổi hướng màn hình.
2. P1: nhập thư mục/archive theo hàng đợi; phân tích mục lục trong isolate, chỉ giải nén trang đang cần, chặn đường dẫn thoát thư mục.
3. P2: preset bố cục theo từng bộ; lưu preference keyed theo manga ID, dùng LayoutBuilder cho trang đôi, cảm ứng và bàn phím cùng một action.

## 2. Yomihon

Sheet chỉ đến https://miyomi.app/software/yomihon ; công cụ web không truy cập được sau hai lần. Không tự đồng nhất với dự án cùng tên `yomihon/yomihon` tìm thấy trên web. Vì thế tính năng gốc của đúng nguồn trong sheet còn CHƯA XÁC MINH.

YomiHub có helper typography/WPM tại `overlay/lib/yomihub/integrations/yomihon_novel_enhancer.dart:36`, `:82`; điểm dùng đọc thời gian tại `overlay/lib/modules/novel/novel_reader_view.dart:556`. Đây chỉ là bằng chứng tính năng YomiHub.

1. P1: preset typography có xem trước; Flutter TextStyle và lưu theo bộ, không đổi thiết lập toàn cục ngoài ý muốn.
2. P1: bookmark bằng đoạn văn + offset thay vì pixel; tính lại vị trí sau đổi font/cỡ chữ.
3. P2: ước lượng thời gian đọc theo ngôn ngữ và WPM tùy chỉnh, tính ở isolate với chương dài. Các đề xuất độc lập, chờ định danh upstream trước khi ghi công tích hợp.

## 3. Zenshin

README https://github.com/hitarth-gg/zenshin mô tả quản lý danh sách anime và streaming; có mở trình phát ngoài; README cảnh báo phụ đề nhúng MKV trong trình phát nội bộ chưa hỗ trợ.

Có một phần: ngưỡng xem ở `overlay/lib/yomihub/integrations/zenshin_anime_tracker.dart:59`, điểm gọi ở `overlay/lib/modules/anime/providers/anime_player_controller_provider.dart:106`. Không coi bộ so khớp tên là đồng bộ tài khoản hoàn chỉnh.

1. P1: hàng đợi đồng bộ tiến độ idempotent theo tài khoản/tập, retry hữu hạn và giữ local khi offline.
2. P1: xác nhận thủ công khi tên anime khớp mơ hồ; dùng ID tracker đã chọn làm khóa bền vững.
3. P2: chọn audio/subtitle và mở trình phát ngoài qua adapter Android/Windows, có fallback khi ứng dụng đích không tồn tại.

## 4. Nyora

README https://github.com/Nyora-Manga/nyora-android liệt kê dịch trang, offline, đồng bộ cloud, nguồn mở rộng, khóa app, ẩn danh, tùy chỉnh theo truyện.

Có một phần: `overlay/lib/yomihub/integrations/nyora_data_bridge.dart:20` chỉ parse JSON metadata; grep `NyoraDataBridge` trong overlay/lib chỉ thấy khai báo class/constructor, chưa tìm thấy caller. Comment health-check ở đầu tệp không chứng minh có thực thi. OCR hiện có tại `overlay/lib/yomihub/reader/image_translate.dart:180` và nhánh Windows `:210`.

1. P1: nối parser vào import có preview, validate schema/version và URL trước khi lưu; không thực thi mã trong manifest.
2. P1: OCR theo yêu cầu từng trang, cache theo hash + ngôn ngữ, hủy tác vụ khi chuyển chương; Android 6 dùng backend tương thích hoặc server người dùng cấu hình.
3. P2: chế độ ẩn danh ngăn ghi lịch sử từ đầu pipeline, không xóa lịch sử có sẵn; test cả backup/sync để tránh rò phiên ẩn danh.

## 5. Houdoku

README https://github.com/xgi/houdoku: đọc web và tệp cục bộ, tải offline, reader tùy chỉnh, tag/lọc thư viện.

Chưa có bằng chứng tích hợp đích danh trong grep `houdoku|tiyo|akat` ở overlay/lib/yomihub. Tính năng gần: EPUB `overlay/lib/yomihub/reader/ebook_reader_screen.dart:198`; tủ sách `overlay/lib/yomihub/bookshelf/bookshelf_store.dart:302`. Không dùng các điểm này để khẳng định toàn bộ thư viện manga tương đương Houdoku.

1. P1: bộ lọc lưu sẵn cho thư viện lớn, serialize điều kiện Dart và debounce tìm kiếm.
2. P1: tải offline có resume và checksum, trạng thái nhiệm vụ lưu bền, giới hạn concurrency theo nguồn.
3. P2: nhập metadata/tệp theo preview và khóa nhận dạng rõ ràng; thông báo trùng, không tự gộp theo tên gần đúng.

## 6. Tiyo

README https://github.com/xgi/tiyo: thư viện cho developer, interface chuẩn tìm/lấy nội dung nguồn, helper cho Madara/FoOlSlide; không phải app người dùng. Chưa xác minh adapter trực tiếp trong mã (phạm vi grep như nhóm 5).

1. P1: định nghĩa DTO thống nhất search/detail/chapter/pages và capability version trong Dart.
2. P1: viết adapter mẫu cho một nguồn được phép, test fixture HTML/JSON trước; tránh đưa nguyên Node runtime vào APK.
3. P2: timeout, cancellation, lỗi có kiểu và giới hạn đồng thời cho mọi adapter; bảo toàn proxy/header từ HTTP layer hiện tại.

## 7. Akat

URL trong sheet https://github.com/xgi/akat và raw README đều không lấy được. Không dùng mô tả từ trang mirror để xác nhận tính năng. Chưa xác minh nội dung README và chưa tìm thấy tên tích hợp trong phạm vi grep nhóm 5.

Ba đề xuất có điều kiện, chỉ thực hiện sau khi chủ dự án xác nhận đây là nguồn tra tên phim theo vùng: (1) P2 model alias theo ngôn ngữ/vùng; (2) P2 tìm theo tên gốc và alias bằng cùng ID, có chọn kết quả; (3) P2 cache metadata kèm nguồn và thời hạn, có sửa tay. Tất cả thực hiện bằng Dart DTO + HTTP, không phụ thuộc Electron. Chưa được ghi là tính năng nhập từ Akat.

## 8. Booru Project / Boorusama

README https://github.com/khoadng/Boorusama: nhiều engine booru, tải hàng loạt, tag yêu thích, blacklist nâng cao. Đây là đại diện chính của nhóm sheet, không phải đã audit toàn bộ repo phụ.

Có một phần: parser Danbooru/Gelbooru/Moebooru/e621 ở `overlay/lib/yomihub/booru/booru_api.dart:161`, `:181`, `:216`, `:237`; bộ lọc `:349`; store `overlay/lib/yomihub/booru/booru_store.dart:19`.

1. P1: blacklist biểu thức theo profile với test parser, áp dụng trước khi hiện thumbnail và khi tải.
2. P1: tải hàng loạt theo queue có hủy/retry, giới hạn RAM và concurrency; không gom toàn bộ ảnh vào bộ nhớ.
3. P2: bookmark truy vấn/tag và chuyển engine có cảnh báo tag không tương thích. Bản TV phải tiếp tục loại nhóm Booru.

## 9. Video Short Scroll

ShortStream trong sheet không tải được README. Nguồn cùng nhóm đã đọc: https://github.com/dkaoster/scrolly-video — điều khiển vị trí phát theo cuộn, có nhiều cơ chế fallback; không đồng nghĩa feed video ngắn.

Có một phần: màn Shorts tại `overlay/lib/yomihub/player/yomi_shorts.dart:77`; nhận capability tại `overlay/lib/yomihub/player/shorts_detect.dart:163`, heuristic site tại `:169`.

1. P1: ưu tiên capability explicit của extension, heuristic chỉ gợi ý và cho phép người dùng override theo source ID.
2. P1: feed Flutter PageView đứng, một player hoạt động; preload tối đa mục kế tiếp, hủy khi lướt nhanh.
3. P1: giữ vị trí và pause khi app background; Windows hỗ trợ wheel/phím, Android hỗ trợ swipe; test nguồn HLS và MP4 riêng.

## 10. DevTools Project

README https://github.com/AEPKILL/devtools-detector là detector trạng thái DevTools của trình duyệt (listener/start/stop), không phải Flutter DevTools. Các repo trong sheet không cùng một bộ chức năng.

Có đoạn xử lý script tại `overlay/lib/yomihub/player/web_player.dart:451`, `:620`; không chứng minh một bộ chẩn đoán toàn diện.

1. P1: trang chẩn đoán request chỉ hiển thị host/status/timing đã che dữ liệu nhạy cảm; buffer giới hạn.
2. P1: công tắc tương thích web theo domain thay vì bật script cho mọi site, có nút đặt lại.
3. P2: xuất báo cáo lỗi có preview và redaction trước khi lưu/chia sẻ; Flutter UI chung Android/Windows, không thêm debugger native vào release.

## 11. Widget Project

Đại diện đã đọc: https://github.com/gridstack/gridstack.js — dashboard kéo/thả, chỉnh kích thước, hỗ trợ touch. Nhóm sheet gồm nhiều thư viện không liên quan; widget UI không đồng nghĩa extension nguồn hay widget màn hình chính hệ điều hành.

Bằng chứng gần: style/dashboard option tại `overlay/lib/yomihub/ui/ui_style.dart:84`; shell `overlay/lib/yomihub/library/library_hub_bar.dart:135`. Chưa xác minh layout dashboard có kéo/thả/lưu kích thước.

1. P2: dashboard thẻ Tiếp tục đọc/Tải xuống/Cập nhật bằng Flutter grid, không nhúng nguyên thư viện web.
2. P2: sắp thứ tự và bật/tắt thẻ, lưu schema version + danh sách ID; có reset mặc định.
3. P2: layout responsive theo độ rộng và focus keyboard/D-pad, tối thiểu một cột trên màn nhỏ; không ép mô hình Android home widget lên Windows.

## 12. Page-turning Effect

README https://github.com/Nodlik/react-pageflip: wrapper StPageFlip cho ảnh/HTML, portrait/landscape và trang mềm/cứng.

Có dấu vết hiệu ứng hiện tại tại `overlay/lib/modules/manga/reader/widgets/reader_overlays.dart:9` (comment mô tả flash); chưa xác minh curl vật lý hay tích hợp project. Không suy comment thành hiệu ứng hoàn chỉnh.

1. P2: lựa chọn none/slide/curl trong reader; Flutter AnimationController + CustomPainter, fallback slide trên máy yếu.
2. P1: giảm chuyển động theo accessibility, animation hủy được, không thay vị trí đọc khi người dùng hủy vuốt.
3. P2: dùng cache đúng hai trang và tái sử dụng texture/ảnh; đo frame-time Android 6 và Windows trước khi bật mặc định; novel phân trang theo font thực tế.

## 13. Google Lens / SauceNAO

README https://github.com/typeling1578/Search-on-Google-Lens mô tả menu tìm ảnh bằng Lens. https://github.com/nomnoms12/saucenao_api là wrapper JSON, tìm URL/tệp, similarity và quota. Không coi đây là API Lens chính thức.

Trong grep `saucenao|lens.google` ở overlay/lib/yomihub và modules/utils chưa thấy kết quả. Tính năng liên quan OCR có ở `overlay/lib/yomihub/reader/image_translate.dart:180`, không phải reverse-image search.

1. P1: menu tìm ảnh mở Lens trong trình duyệt bằng URL được encode, fallback copy URL; không tự upload ảnh riêng tư.
2. P1: SauceNAO client Dart, nhận key người dùng, parse similarity/URL an toàn và hiển thị quota/lỗi 429.
3. P2: chọn/crop ảnh và preview trước upload, giới hạn kích thước, timeout/hủy; lưu cache kết quả có TTL, không lưu key vào log.

## 14. QR & Barcode

README https://github.com/nayuki/QR-Code-generator: tạo QR Model 2, mức sửa lỗi, mask, version; không phải scanner barcode. Các repo scanner khác trong sheet cần review riêng nếu chọn tái dùng.

Có QR: `overlay/lib/yomihub/qr/qr_screen.dart:53` camera chỉ chọn qrCode; `:111` decode tệp; `:439` tạo QR; `:46` camera chỉ Android/iOS. Đây là khoảng trống rõ cho barcode và camera Windows trong màn này, không phủ nhận scanner tủ sách riêng.

1. P1: thêm EAN13/ISBN và Code128 với validator/checksum, phân biệt định dạng trả về thay vì chuỗi trần.
2. P1: nhập ảnh và bàn phím HID trên Windows làm phương án chung; camera là capability tùy nền tảng, không chặn toàn bộ màn hình khi thiếu camera.
3. P1: preview hành động trước mở URL/nhập repo/VPN; whitelist scheme, không tự thực thi payload; test mã lỗi, Unicode và ảnh xoay.

## 15. Personal Bookshelf

README đại diện cùng nhóm đã đọc https://github.com/AKASH-PRASAD7/Personal-Bookshelf: tìm sách Open Library theo tên/tác giả/ISBN, thêm/xóa kệ. Repo Ritesh2211 trong sheet không truy cập được.

Có CRUD rộng hơn bản demo: `overlay/lib/yomihub/bookshelf/bookshelf_store.dart:302` tạo bộ, `:314` xóa bộ, `:326` thêm tập; model `overlay/lib/yomihub/bookshelf/bookshelf_models.dart:91`; so bìa `overlay/lib/yomihub/bookshelf/bookshelf_cover_match.dart:139`.

1. P1: tra ISBN Open Library với debounce/cache, preview trước áp metadata, không ghi đè dữ liệu người dùng đã sửa.
2. P1: nhập CSV có kiểm tra trước và rollback khi lưu thất bại; giữ phân biệt edition/tập, xuất lại round-trip.
3. P2: undo xóa theo tombstone có thời hạn, đồng bộ backup cả bộ/tập/folder/wishlist; thử bằng dữ liệu giả.

## 16. Nuvio

README https://github.com/NuvioMedia/NuvioMobile mô tả media app dùng nguồn của người dùng, metadata, phụ đề, lưu tiến độ giữa màn hình. Nhánh mặc định đang là cmp-rewrite; không giả định mã React Native cũ vẫn là kiến trúc hiện tại.

Có một phần: swipe/seek/PiP helper `overlay/lib/yomihub/integrations/nuvio_media_hub.dart:64`, `:84`, `:53`; gọi swipe tại `overlay/lib/modules/anime/widgets/mobile.dart:527`, PiP tại `overlay/lib/modules/anime/anime_player_view.dart:3552`.

1. P1: resume theo content ID + episode ID, bỏ URL stream tạm khỏi khóa định danh; lưu throttled và khi pause.
2. P1: đồng bộ lựa chọn subtitle/audio theo ngôn ngữ ưu tiên, xử lý track biến mất khi đổi server.
3. P2: chuyển server giữ vị trí có xác nhận, timeout và rollback; cùng controller Flutter, adapter platform cho PiP, không cam kết PiP native Android 6.

## Ưu tiên chung và kiểm thử bàn giao

Ưu tiên 0.6.5: kết nối Nyora parser thật, barcode/ISBN, lifecycle Shorts, queue download và đồng bộ tiến độ. Các hiệu ứng/dashboard nên sau sửa lỗi hoạt động.

Người triển khai cần kiểm unit parser/DTO và fixture không mạng; integration test luồng UI thật trên Android 6, Android mới, Windows được hỗ trợ; TV chỉ nhóm được phép, thao tác D-pad. Thử offline, timeout, hủy, dữ liệu hỏng, restore, bộ nhớ thấp. Không có test được chạy trong nhiệm vụ audit này.

Nguồn đọc ngày rà soát là README live, chưa pin commit; có thể thay đổi. Đã đọc 16 nhóm, 48 đề xuất; nhóm rộng chỉ chọn đại diện ghi rõ. Yomihon đúng URL, Akat, ShortStream và Ritesh2211 còn hạn chế truy cập. Không có cơ sở tuyên bố tích hợp toàn bộ các repository trong sheet. Trước tái dùng mã phải kiểm license và dependencies của commit được chọn; ưu tiên viết adapter theo interface thay vì bê nguyên app khác.

