# Báo cáo rà soát diff r4 (7 tệp overlay — UI-11, UI-15..19)

- **Người thực hiện**: `@reviewer` (Phần D, đợt r4 — YomiHub 0.6.6)
- **Phạm vi kiểm tra**:
  - `git -C "D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project" diff HEAD -- <7 tệp>`: trống (đã lưu trong commit `ac593a0` / `d4d664c`).
  - `git -C "D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project" diff dc850f3 -- <7 tệp>`: **7 files changed, 53 insertions(+), 41 deletions(-)** (`dc850f3` là gốc v0.6.5 trước các sửa đổi 0.6.6).
- **Kiểm tra cú pháp/ngoặc `()[]{}`**: Đã chạy lexer Dart bằng Node.js trên cả 7 tệp trong `overlay/` — **7/7 ĐẠT (`OK`)**, không thiếu/thừa ngoặc hay hỏng cây widget Flutter.

---

## 1. Tóm tắt kết quả từng tệp

| STT | Tệp | Mục UI | Ngoặc `()[]{}` | 360×640 / 1280×720 / TV 1920×1080 | Hồi quy logic | Kết luận |
|---|---|---|---|---|---|---|
| 1 | `overlay/lib/modules/browse/sources/sources_screen.dart` | UI-15 | OK (300 dòng) | Đạt (`SingleChildScrollView` + `mainAxisSize: min`, không bị `Mv2FloatingNavBar` che nhờ `extendBody: false`) | Không | **ĐẠT** (1 lưu ý Thấp có sẵn trên TV) |
| 2 | `overlay/lib/yomihub/ui/mangayomi_v2/mv2_manga_card.dart` | UI-16 | OK (789 dòng) | Đạt mức cơ bản; lưu ý biên hẹp 3 cột 360×640 khi bật đồng thời `sourceLabel` + `showContinueButton` | Không | **ĐẠT** (2 lưu ý Thấp theo dõi khi test thiết bị) |
| 3 | `overlay/lib/modules/novel/novel_reader_view.dart` | UI-17 | OK (2576 dòng) | Đạt (`TtsPlayerBar` cao ~67 px từ `145`→`212`, nhãn đọc ở `bottom: 215` nằm trên hoàn toàn) | Không | **ĐẠT** |
| 4 | `overlay/lib/yomihub/player/yomi_shorts.dart` | UI-18 | OK (607 dòng) | Đạt (giới hạn giữa `padding.top + 56` và `24 + padding.bottom`, `SingleChildScrollView(reverse: true)`) | Không | **ĐẠT** |
| 5 | `overlay/lib/modules/manga/home/manga_home_screen.dart` | UI-19 | OK (1179 dòng) | **Có lỗi TB**: `.clamp(200.0, double.infinity)` ép `height >= 200` cả khi `avail = height - kb < 200` (màn thấp + bàn phím) | Không | **CẦN SỬA** (`patches_066/r4_01_manga_filter_sheet_clamp.diff`) |
| 6 | `overlay/lib/modules/more/settings/appearance/appearance_screen.dart` | UI-11 | OK (541 dòng) | Đạt (bỏ `Row` thừa ở 2 `RadioListTile`, không còn `title: Row` khác) | Không | **ĐẠT** |
| 7 | `overlay/lib/modules/more/settings/reader/reader_screen.dart` | UI-11 | OK (1154 dòng) | Đạt (bỏ `Row` thừa ở 4 `RadioListTile`, không còn `title: Row` khác) | Không | **ĐẠT** |

**Thống kê phát hiện mới trong đợt r4**: **Cao: 0 · TB: 1 · Thấp: 4** (trong đó 1 lỗi TB đã có diff đề xuất; 4 mục Thấp là ghi chú biên để theo dõi ở bước kiểm thử thiết bị/tương lai).

---

## 2. Chi tiết rà soát từng tệp

### 2.1 `overlay/lib/modules/browse/sources/sources_screen.dart` (UI-15)
- **Thay đổi (`sources_screen.dart:104-160`)**: Khi `sources.isEmpty`, bọc `Column(mainAxisSize: MainAxisSize.min, ...)` trong `Center(child: SingleChildScrollView(...))`.
- **Kiểm 360×640 / 1280×720 / TV 1920×1080**:
  - Trên cửa sổ Windows thấp hoặc Android xoay ngang, `ExtensionServerWarningBanner` + chữ + nút "Hiện tiện ích" + mục `local` cuộn được, không còn bị đẩy ra ngoài khung.
  - Không bị `Mv2FloatingNavBar` che vì `mv2_nav_shell.dart` đã đặt `extendBody: false` và `Mv2FloatingNavScope(enabled: false)`.
- **Ghi chú [Thấp] (có sẵn trước diff)**: `overlay/lib/modules/browse/sources/sources_screen.dart:149-156` vẫn gọi trực tiếp `SourceListTile(...)` thay vì `_row(...)` (`TvSourceRow` khi `isTv == true`). Không phải hồi quy của UI-15.

### 2.2 `overlay/lib/yomihub/ui/mangayomi_v2/mv2_manga_card.dart` (UI-16)
- **Thay đổi (`mv2_manga_card.dart:10-11, 338-362`)**: Thêm `_kOverlayTitleClearance = 48` và nâng `bottom` của `sourceLabel` (`340-342`) cùng `showContinueButton` (`357-359`) lên `48` khi `showOverlayTitle == true`.
- **Kiểm 360×640 / 1280×720 / TV 1920×1080**:
  - Hộp tiêu đề phủ (`mv2_manga_card.dart:230-258`) có padding đáy `Mv2Space.s8` (8 px) + 2 dòng `fontSize: tokens.scaled(12.5)` (~35–40 px) → tổng ~43–48 px. Khi `showOverlayTitle == true`, nhãn nguồn và nút Tiếp tục dịch lên `bottom: 48` nên hết đè trực tiếp lên tên truyện ở cấu hình chuẩn.
- **Ghi chú [Thấp]**:
  1. `overlay/lib/yomihub/ui/mangayomi_v2/mv2_manga_card.dart:338-362, 479`: trên lưới 3 cột ở **360×640** (bề rộng thẻ ~108–112 px), nếu bật đồng thời `sourceLabel` (`maxWidth: 96`, `start: 4`) và `showContinueButton` (`size: tokens.scaled(32)`, `end: 8`) ở cùng mức `bottom: 48`, tổng chiều rộng `4 + 96 + 32 + 8 = 140 px > 112 px` nên vẫn có thể chạm/chồng ngang nhau (hiện tượng có sẵn từ trước khi cùng nằm đáy, không phải hồi quy mới).
  2. `overlay/lib/yomihub/ui/mangayomi_v2/mv2_manga_card.dart:11, 252`: trên **TV 1920×1080** (nếu `tokens.scaled(12.5)` phóng to) hoặc khi hệ thống tăng cỡ chữ (`textScaler > 1.0`), 2 dòng tiêu đề phủ + `s8` có thể vượt nhẹ 48 px, chạm mép dưới `sourceLabel` / nút Tiếp tục. Cần quan sát thêm khi chạy R4-3 trên AVD TV.

### 2.3 `overlay/lib/modules/novel/novel_reader_view.dart` (UI-17)
- **Thay đổi (`novel_reader_view.dart:1363-1366`)**: Đổi vị trí nhãn thời gian đọc từ `bottom: 124` thành `bottom: (_ttsSupported && _showTts) ? 215 : 124`.
- **Đối chiếu kích thước thực tế (`novel_reader_view.dart:1393-1405, 1816-1822` & `tts_player_bar.dart:81-214`)**:
  - `_bottomBar` khi `_isView == true` có `height: 116` (chiếm `0..116 px`).
  - `TtsPlayerBar` đặt tại `bottom: _isView ? 145 : 0`, gồm `margin: vertical: 8` (16 px) + `LinearProgressIndicator(minHeight: 3)` (3 px) + `Padding(vertical: 4)` (8 px) + `Row` có `IconButton` `minHeight: 40` (40 px) → tổng cao ~67 px, chiếm vùng `145..212 px` từ đáy (với `margin` trên 8 px nên hộp nền kết thúc ở ~204 px).
  - Nhãn thời gian đọc ở `bottom: 215` nằm hoàn toàn phía trên `TtsPlayerBar`, không bị đè trên cả 360×640, 1280×720 và TV 1920×1080. Không ảnh hưởng `ReaderAutoScrollButton` (`auto_scroll_button.dart:38-42` vốn ẩn khi `isUiVisible == true`).

### 2.4 `overlay/lib/yomihub/player/yomi_shorts.dart` (UI-18)
- **Thay đổi (`yomi_shorts.dart:496, 504-553`)**:
  - Tiêu đề clip bên trái nâng đáy lên `24 + MediaQuery.paddingOf(context).bottom`.
  - Cụm 6 nút bên phải ràng buộc trong `Positioned(right: 8, top: MediaQuery.paddingOf(context).top + 56, bottom: 24 + MediaQuery.paddingOf(context).bottom)` với `Align(alignment: Alignment.bottomCenter, child: SingleChildScrollView(reverse: true, child: Column(mainAxisSize: MainAxisSize.min, ...)))`.
- **Kiểm 360×640 / 1280×720 / TV 1920×1080**:
  - Top bar (`yomi_shorts.dart:396-430`) chứa `IconButton` (cao 48 px) nằm trong `SafeArea`, nên `padding.top + 56` chừa đủ 8 px dưới thanh nút quay lại/tắt tiếng.
  - Ở 360×640 (khoảng trống dọc ~536 px), 1280×720 (~640 px) và TV 1920×1080 (~1000 px), cả 6 nút (~354 px) vừa khít và neo ở đáy. Ở cửa sổ thấp hơn (<434 px + insets), `SingleChildScrollView(reverse: true)` cho phép cuộn mượt thay vì tràn lên đè nút top bar hay lọt xuống dưới thanh điều hướng/thanh tiến trình (`minHeight: 2` ở `bottom: 0`).

### 2.5 `overlay/lib/modules/manga/home/manga_home_screen.dart` (UI-19) — **CÓ LỖI CẦN SỬA**
- **Phát hiện [TB] tại `overlay/lib/modules/manga/home/manga_home_screen.dart:763-770`**:
  - Mã hiện tại:
    ```dart
    final kb = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: kb),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: ((MediaQuery.sizeOf(context).height - kb) * 0.85)
              .clamp(200.0, double.infinity)
              .toDouble(),
    ```
  - **Vấn đề 1 (tràn dọc khi bàn phím mở trên màn hình/cửa sổ thấp)**: Khi chiều cao khả dụng sau bàn phím `avail = size.height - kb < 200` (ví dụ Android 360×640 xoay ngang `height = 360, kb = 240 -> avail = 120`, hoặc cửa sổ Windows thấp), `.clamp(200.0, double.infinity)` vẫn ép chiều cao `SizedBox` tối thiểu **200.0 px** → tổng chiều cao `kb + 200 = 440 px > 360 px` gây tràn dọc khung sheet (`RenderFlex overflow`).
  - **Vấn đề 2 (chứa `SafeArea` bên ngoài `SizedBox`)**: Khi `kb == 0` trên máy có thanh điều hướng 3 nút (`padding.bottom = 48`), `SafeArea(top: false)` đặt *ngoài* `SizedBox(height: height * 0.85)` làm tổng chiều cao thực tế tăng thêm `48 px` (`0.85 * height + 48`), trên cửa sổ thấp có thể sát/chạm mép trên màn hình. Đưa `SafeArea(top: false)` vào *bên trong* `SizedBox(height: sheetHeight)` vừa giữ đúng tỷ lệ 0.85 (và không vượt `avail`), vừa giữ an toàn đáy cho `YomiFilterSheet` / `FilterV2Sheet`.
- **Đề xuất sửa (`patches_066/r4_01_manga_filter_sheet_clamp.diff`)**:
  - Tính `avail = (MediaQuery.sizeOf(context).height - kb).clamp(0.0, double.infinity).toDouble();`
  - Đặt `sheetHeight = avail <= 200.0 ? avail : (avail * 0.85).clamp(200.0, avail).toDouble();`
  - Đặt `SafeArea(top: false)` bên trong `SizedBox(height: sheetHeight, ...)`.

### 2.6 `overlay/lib/modules/more/settings/appearance/appearance_screen.dart` (UI-11)
- **Thay đổi (`appearance_screen.dart:447, 510-512`)**: Bỏ `Row(children: [Text(...)])` thừa ở 2 `RadioListTile` (`_buildRelativeTimestampTile` và `_buildDateFormatTile`).
- **Kiểm tra**: Toàn tệp không còn `title: Row(...)` nào khác; dấu ngoặc khớp; `Text` trực tiếp trong `RadioListTile.title` tự xuống dòng trên màn hẹp 360 px. Không có hồi quy.

### 2.7 `overlay/lib/modules/more/settings/reader/reader_screen.dart` (UI-11)
- **Thay đổi (`reader_screen.dart:104-109, 166-170, 228-233, 377`)**: Bỏ `Row(children: [Text(...)])` thừa ở 4 `RadioListTile` (`defaultReadingMode`, `scaleType`, `backgroundColor`, `doubleTapAnimationSpeed`).
- **Kiểm tra**: Toàn tệp không còn `title: Row(...)` nào khác; dấu ngoặc khớp; `Text` tự xuống dòng trên 360 px. Không có hồi quy.

---

## 3. Kiểm chứng bản vá đề xuất (`r4_01_manga_filter_sheet_clamp.diff`)

- Sinh từ `git diff --no-index` trên bản sao `_work/r4/a/` và `_work/r4/b/` (chuẩn hóa tiền tố `a/overlay/...` và `b/overlay/...`, UTF-8 không BOM, LF).
- `git -C "D:\A.I Project\A.I Project - YomiHub Project\YomiHub-Project" apply --check "audit/audit-0.6.6/antigravity/patches_066/r4_01_manga_filter_sheet_clamp.diff"`: **exit code 0**.
- Áp thử lên bản sao kiểm chứng `_work/r4/c/`: **exit code 0**; kiểm tra cân bằng ngoặc `()[]{}` sau khi áp: **OK**.
