# Hướng dẫn tích hợp "YomiHub New Version" (`mangayomi_v2`) vào `overlay\`

Tài liệu này mô tả chi tiết từng tệp và từng dòng cần sửa trong `overlay\` khi đưa bộ widget/theme từ `staging\newui\lib\yomihub\ui\mangayomi_v2\` vào YomiHub 0.6.2 (Flutter 3.47.6 / Dart 3.13), nhằm bổ sung chế độ **YomiHub New Version** (theo Mangayomi v0.9.96) song song với **YomiHub Old Version** (`classic`) và giữ tương thích cho người dùng đang chọn `modern` (`Shiori 0.9.95`).

---

## 1. Sao chép tệp staging vào `overlay\`

Chép nguyên thư mục:
```text
audit\audit-0.6.2\antigravity\staging\newui\lib\yomihub\ui\mangayomi_v2\
  ├── mv2_theme.dart
  ├── mv2_nav_shell.dart
  ├── mv2_manga_card.dart
  └── mv2_section_header.dart
→ overlay\lib\yomihub\ui\mangayomi_v2\
```
Không cần sửa `overlay\pubspec.yaml` hay cài gói mới (không dùng `package:material_ui`, không dùng `package:shiori`, không dùng `material_symbols_icons`).

---

## 2. Đề xuất mở rộng `YomiUiStyle` & công tắc Cài đặt › Giao Diện

### Tệp 1: `overlay/lib/yomihub/ui/ui_style.dart`
- **Dòng 17** — thêm giá trị thứ 3 `mangayomiV2`:
  ```dart
  enum YomiUiStyle { classic, modern, mangayomiV2 }
  ```
- **Dòng 24–25** (`YomiUi.parse`) — giải mã cả 3 giá trị (khóa lạ/rỗng vẫn về `classic`):
  ```dart
  static YomiUiStyle parse(Object? raw) => switch (raw) {
    'mangayomiV2' => YomiUiStyle.mangayomiV2,
    'modern' => YomiUiStyle.modern,
    _ => YomiUiStyle.classic,
  };
  ```
- **Dòng 34** — thêm getter phân biệt rõ `isV2` và `isModernOrV2`:
  ```dart
  static bool get isModern => style == YomiUiStyle.modern;
  static bool get isV2 => style == YomiUiStyle.mangayomiV2;
  static bool get isModernOrV2 => style != YomiUiStyle.classic;

  // Tùy chọn phụ riêng cho V2 lưu trong YomiPrefs (sao lưu cùng yomihub_prefs)
  static const tintSurfacesPrefKey = 'mv2TintSurfaces';
  static const floatingNavPrefKey = 'mv2FloatingNav';
  static bool get mv2TintSurfaces => YomiPrefs.get<bool>(tintSurfacesPrefKey, false);
  static bool get mv2FloatingNav => YomiPrefs.get<bool>(floatingNavPrefKey, true);
  static Future<void> setMv2TintSurfaces(bool v) => YomiPrefs.set(tintSurfacesPrefKey, v);
  static Future<void> setMv2FloatingNav(bool v) => YomiPrefs.set(floatingNavPrefKey, v);
  ```
- **Dòng 41–88** (`YomiUiStyleTile`) — cập nhật công tắc trong **Cài đặt › Giao Diện** để người dùng chọn giữa **YomiHub Old Version** (`classic`), **Shiori (0.9.95)** (`modern`) và **YomiHub New Version** (`mangayomiV2`):
  - Dùng `FittedBox(fit: BoxFit.scaleDown)` cho `label` của từng `ButtonSegment` để không bị cắt chữ trên màn hình nhỏ (bài học 0.5.7 QA3).
  - Khuyến nghị 3 lựa chọn (giữ `modern` không làm mất tùy chọn người dùng 0.5.6–0.6.1):
    - `YomiUiStyle.classic` → `label: FittedBox(fit: BoxFit.scaleDown, child: Text(tr('YomiHub Old Version')))`
    - `YomiUiStyle.modern` → `label: FittedBox(fit: BoxFit.scaleDown, child: Text(tr('Shiori (0.9.95)')))`
    - `YomiUiStyle.mangayomiV2` → `label: FittedBox(fit: BoxFit.scaleDown, child: Text(tr('YomiHub New Version')))`
  - (Nếu chủ dự án muốn chỉ hiện 2 nút trên UI là **YomiHub Old Version** / **YomiHub New Version**, giữ `modern` trong `enum` + `parse()` ánh xạ `'modern'` → giữ nguyên hoặc tự động nâng lên `mangayomiV2` khi tích hợp; dùng 3 nút an toàn nhất vì không làm mất giao diện Shiori 0.9.95 sẵn có.)
  - Cập nhật `subtitle` theo `switch (style)` dùng `tr(...)`:
    - `classic` → `tr('Cổ điển – bố cục YomiHub truyền thống')`
    - `modern` → `tr('Mới – điều hướng kiểu Mangayomi 0.9.95: Cập nhật và Lịch sử gộp thành mục Hoạt động, bộ chọn tab dạng viên')`
    - `mangayomiV2` → `tr('Mới (v2) – giao diện Mangayomi 0.9.96: thanh điều hướng nổi kéo-thả, thẻ truyện và chủ đề mới')`

---

## 3. Nối Theme, Điều hướng, Thẻ truyện & Chuyển cảnh trong `overlay\`

### Tệp 2: `overlay/lib/modules/more/settings/appearance/providers/theme_provider.dart`
- **Đầu tệp (sau dòng 11)**:
  ```dart
  import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';
  import 'package:mangayomi/yomihub/ui/ui_style.dart';
  import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_theme.dart';
  ```
- **Thêm `NotifierProvider` lắng nghe `YomiPrefs.changes`** (cùng mẫu `LiquidGlassNotifier` ở `overlay/lib/yomihub/ui/liquid_glass.dart` dòng 52–63, không cần thêm `dart:async`, có giá trị đồng bộ ngay lần đầu và tự dựng lại `MaterialApp` khi gạt công tắc mà không cần khởi động lại; nếu muốn dùng `StreamProvider` với `StreamController` thì phải thêm `import 'dart:async';`):
  ```dart
  class _YomiUiPrefsNotifier extends Notifier<(YomiUiStyle, bool)> {
    @override
    (YomiUiStyle, bool) build() {
      void listener() {
        final next = (YomiUi.style, YomiUi.mv2TintSurfaces);
        if (next != state) state = next;
      }

      YomiPrefs.changes.addListener(listener);
      ref.onDispose(() => YomiPrefs.changes.removeListener(listener));
      return (YomiUi.style, YomiUi.mv2TintSurfaces);
    }
  }

  final _yomiUiPrefsProvider =
      NotifierProvider<_YomiUiPrefsNotifier, (YomiUiStyle, bool)>(
        _YomiUiPrefsNotifier.new,
      );
  ```
- **Dòng 48–73 (`lightThemeProvider`) & dòng 77–116 (`darkThemeProvider`)**:
  - Watch `final (uiStyle, tintSurfaces) = ref.watch(_yomiUiPrefsProvider);`.
  - Nếu `uiStyle == YomiUiStyle.mangayomiV2`, trả về:
    ```dart
    return Mv2Theme.light(
      colors: colors,
      tintSurfaces: tintSurfaces,
      blendLevel: blendLevel,
      fontFamily: fontFamily,
      glass: glass,
    );
    ```
    và ở `darkThemeProvider`:
    ```dart
    return Mv2Theme.dark(
      colors: colors,
      tintSurfaces: tintSurfaces,
      blendLevel: blendLevel,
      pureBlack: pureBlack,
      fontFamily: fontFamily,
      glass: glass,
    );
    ```
    (`Mv2Theme.build` đã tự xử lý `_applyTvFocus` và `applyLiquidGlass`).

### Tệp 3: `overlay/lib/modules/more/settings/appearance/appearance_screen.dart`
- **Đầu tệp (sau dòng 1)**: thêm `import 'dart:io';` (cho `Platform.isLinux`, `Platform.isMacOS`) và `import 'package:mangayomi/yomihub/prefs/yomi_prefs.dart';` (cho `YomiPrefs.changes`).
- **Dòng 101–102** (trong nhóm Theme):
  - Khi `YomiUi.isV2`, thêm `SwitchListTile` cho `tr('Nhuộm màu nền theo bảng màu')` (subtitle `tr('Tô màu bảng màu lên bề mặt thẻ và hộp thoại thay vì nền trung tính')`) đọc/ghi `YomiUi.mv2TintSurfaces` / `YomiUi.setMv2TintSurfaces`, và chỉ hiện `BlendLevelSlider()` khi `(!YomiUi.isV2 || YomiUi.mv2TintSurfaces) && (!pureBlackDarkMode || !isDarkTheme)`.
- **Dòng 109–111** (trong nhóm Giao diện):
  - `const YomiUiStyleTile()` đã ở sẵn dòng 109.
  - Bọc thêm bằng `ValueListenableBuilder<int>(valueListenable: YomiPrefs.changes, ...)` để hiển thị công tắc `tr('Thanh điều hướng nổi')` (subtitle `tr('Thanh viên thuốc kính mờ nổi ở đáy màn hình, tự thu gọn khi cuộn')`) khi `YomiUi.isV2 && !isTv && (isMobile || Platform.isLinux || Platform.isMacOS)` gắn với `YomiUi.mv2FloatingNav` / `YomiUi.setMv2FloatingNav`.

### Tệp 4: `overlay/lib/modules/more/settings/appearance/custom_navigation_settings.dart`
- **Dòng 46**: đổi `if (!YomiUi.isModern)` thành:
  ```dart
  if (!YomiUi.isModernOrV2)
  ```
  để cả `modern` và `mangayomiV2` đều ẩn nút gộp thư viện kiểu cũ.

### Tệp 5: `overlay/lib/modules/main_view/main_screen.dart`
- **Đầu tệp**: thêm `import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart';` và `import 'package:mangayomi/yomihub/library/side_swipe.dart';` (bỏ `YomiHubShell` từ `library_hub_bar.dart` ở nhánh V2 để tránh trùng hai thanh tab viên khi `Mv2NavShell` đã tự vẽ `Mv2SegmentedControl`).
- **Dòng 309–317 (`_onPrefsChanged`)**: giữ so sánh `style == _uiStyle`; khi đổi giữa `classic`, `modern`, `mangayomiV2`, `_clearCache()` + `setState` chạy ngay lập tức.
- **Dòng 404**: đổi `final uiModern = _uiStyle == YomiUiStyle.modern;` thành:
  ```dart
  final uiModern = _uiStyle != YomiUiStyle.classic;
  ```
  để `mangayomiV2` cũng dùng `buildMainNav(..., modern: true)` (gộp Thư Viện & Hoạt động như 0.9.96).
- **Dòng 463–565**: khi `_uiStyle == YomiUiStyle.mangayomiV2`, **không** bọc `YomiHubShell` mà bọc trực tiếp `widget.child` bằng `YomiSideSwipe` (tính `sideSwipeNeighbours(stripTabs, location)` từ `side_swipe.dart` khi `!isTv`), rồi truyền vào `Mv2NavShell`:
  - Ánh xạ `dest` sang `List<Mv2NavDestination>` (icon + selectedIcon + label + badgeCount cho `/updates` & `/browse`).
  - Ánh xạ `stripTabs` sang `List<Mv2NavGroupTab>` (từ `_hubTab(context, r)`).
  - Trả về `Mv2NavShell(...)` với:
    - `topBanner`: `Column(mainAxisSize: MainAxisSize.min, children: [if (!isReadingScreen) _DownloadedOnlyBar(...), if (!isReadingScreen) _IncognitoModeBar(...)])`
    - `useFloatingBar: YomiUi.mv2FloatingNav`
    - `hideNavigation: isLongPressed || isReadingScreen`
    - `onDestinationSelected`: gọi chung handler điều hướng hiện tại (hỗ trợ `YomiLibraryHub.resolve`)
    - `onDestinationDoubleTap`: xử lý double-tap tìm kiếm toàn cục (`_itemTypeForNavDest`) và mở tiếp lịch sử (`_resumeLatestHistory`) giống dòng 519–554
    - `onGroupTabSelected`: `route.go`
    - `child`: `YomiSideSwipe(onNext: next == null ? null : () => route.go(next), onPrevious: prev == null ? null : () => route.go(prev), child: widget.child)` (khi `!isTv`).
- **Lưu ý Android TV**: `Mv2NavShell` tự bật `NavigationRail` + `_railScope` / `_contentScope` + `ExcludeFocus` khi `isTv == true`, nên trên TV vẫn hoạt động điều khiển D-pad chuẩn mà không cần giữ riêng `_TabletLayout`.

### Tệp 6: `overlay/lib/modules/library/widgets/library_gridview_widget.dart`
- **Đầu tệp**: thêm các import còn thiếu ngoài các import sẵn có của tệp:
  ```dart
  import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_manga_card.dart';
  import 'package:mangayomi/yomihub/merge/chapter_origins.dart';
  import 'package:mangayomi/utils/extensions/manga_extensions.dart';
  import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
  import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
  import 'package:mangayomi/modules/more/providers/incognito_mode_state_provider.dart';
  import 'package:mangayomi/repositories/history_repository.dart';
  ```
- **Dòng 65–178**: thêm nhánh `if (YomiUi.isV2)` trả về `Mv2MangaCard(...)` (hoạt động cả trên Mobile/Desktop lẫn TV):
  - `title: entry.name ?? ''`
  - `image: resolveCoverImage(entry, ref)`
  - `unreadCount: entry.unreadChaptersCount(widget.settings)` (từ `manga_extensions.dart`)
  - `downloadedCount`: đọc `final downloadedIds = widget.downloadedChapter ? (ref.watch(downloadedChapterIdsProvider).asData?.value ?? const <int>{}) : const <int>{};` rồi đếm `entry.chapters.where((c) => c.id != null && downloadedIds.contains(c.id)).length`
  - `isLocal: widget.localSource && (entry.isLocalArchive ?? false)`
  - `isMerged: ChapterOrigins.isMangaMerged(entry.id)`
  - `languageLabel: widget.language ? entry.lang : null`
  - `sourceLabel: widget.sourceBadge ? entry.source : null`
  - `isComfortableGrid: widget.isComfortableGrid`
  - `isCoverOnly: widget.isCoverOnlyGrid`
  - `isSelected: widget.mangaIdsList.contains(entry.id)`
  - `showContinueButton: widget.continueReaderBtn && entry.unreadChaptersCount(widget.settings) > 0`
  - `onContinueTap`: đọc `historyRepository.findByMangaId(entry.id!)` (nếu `!ref.read(incognitoModeStateProvider)`), `history.chapter.loadSync()`, mở `lastReadChapter` hoặc `entry.chapters.first` qua `.pushToReaderView(context)` (khớp `ContinueReaderButton` ở `overlay/lib/modules/library/widgets/continue_reader_button.dart` dòng 20–35)
  - `autofocus: isTv && index == 0`
  - `onTap`, `onLongPress`, `onSecondaryTap`: giữ nguyên `onTapEntry` / `handleLongOrSecondaryTap`.
- **Dòng 120**: đổi `(!isTv && YomiUi.isModern)` thành `(!isTv && YomiUi.isModernOrV2)` cho nhánh fallback.

### Tệp 7: `overlay/lib/modules/library/widgets/library_entry_utils.dart` & `overlay/lib/modules/widgets/cover_view_widget.dart`
- `library_entry_utils.dart` **dòng 112 & 195**: thêm nhánh `if (YomiUi.isV2)` dùng `Mv2Badge` (hoặc giữ `ShioriBadge` cho `modern`) để huy hiệu ở chế độ lưới/danh sách thống nhất với V2.
- `cover_view_widget.dart` **dòng 77**: đổi `_isModernCover => !isTv && YomiUi.isModernOrV2;` để thẻ ở màn duyệt nguồn (`MangaImageCardWidget`) cũng bo góc 6dp và đổ bóng khi chọn V2.

### Tệp 8: `overlay/lib/router/router.dart`
- **Dòng 442**: đổi `bool get shioriTransitions => !isApple && !isTv && YomiUi.isModern;` thành:
  ```dart
  bool get shioriTransitions => !isApple && !isTv && YomiUi.isModernOrV2;
  ```
  (hoặc dùng `Mv2PageTransitionsBuilder` khi `YomiUi.isV2` nếu muốn tách hẳn hiệu ứng của V2).

### Tệp 9: `overlay/lib/yomihub/merge/extension_merge_screen.dart`
- **Đầu tệp**: thêm `import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_section_header.dart';`, `import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_manga_card.dart';` (nếu dùng `Mv2Badge`), và `import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_theme.dart';` (cho `Mv2Shape.card`).
- **Dòng 111–115**: thêm nhánh `if (YomiUi.isV2)` dùng `Mv2SectionHeader(title: tr('Công cụ hợp nhất'), padding: const EdgeInsets.symmetric(vertical: 8))`, giữ `ShioriSectionHeader` cho `YomiUi.isModern`.
- **Dòng 130 & 132**: dùng `YomiUi.isV2 ? Mv2Shape.card : (YomiUi.isModern ? ShioriShape.card : 12)` và `YomiUi.isModernOrV2 ? 1 : 2`.
- **Dòng 158–165**: `ShioriSectionHeader` ở dòng 163 truyền `badgeText: groups.isNotEmpty ? '${groups.length}' : null` mà `Mv2SectionHeader` không có tham số `badgeText:`. Sửa bằng một trong hai cách:
  - **Cách 1 (khuyên dùng, giữ nguyên khóa i18n sẵn có `'Các nhóm tiện ích đã hợp nhất ({p0})'`)**:
    ```dart
    if (YomiUi.isV2)
      Mv2SectionHeader(
        title: tr('Các nhóm tiện ích đã hợp nhất ({p0})', {
          'p0': '${groups.length}',
        }),
        trailing: groups.isNotEmpty
            ? Mv2Badge(count: groups.length, kind: Mv2StatusKind.newChapter)
            : null,
        padding: const EdgeInsets.symmetric(vertical: 8),
      )
    ```
  - **Cách 2 (dùng `count:` tích hợp của `Mv2SectionHeader`)**: chuyển sang `count: groups.isNotEmpty ? groups.length : null` và bỏ `({p0})` khỏi `title` (nếu tách khóa i18n không có `({p0})`).

---

## 4. Hợp nhất bản dịch (`i18n_newui.json`)

- Gộp toàn bộ khóa trong `audit/audit-0.6.2/antigravity/staging/newui/i18n_newui.json` (qua `staging/i18n_swarm1.json`) vào 18 tệp `overlay/assets/yomihub_i18n/*.json`.
- Chạy kiểm tra đối xứng 18 tệp bằng Python `json` (không dùng `ConvertFrom-Json` của PowerShell do không phân biệt hoa/thường), sau đó chạy `dart analyze` và `flutter test` qua runner `pending_fast`.
