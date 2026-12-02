# Tích hợp `mv2_adaptive.dart` ("YomiHub New Version" cho Tablet / TV / Windows)

Tài liệu này mô tả chính xác các điểm nối vào mã nguồn thật trong `overlay/` (Flutter 3.47.6 / Dart 3.13) để khi người dùng chọn **`YomiUiStyle.mangayomiV2`** (`YomiUi.isV2`, "YomiHub New Version"), máy tính bảng (`width >= 600 dp`), **Windows** (`isDesktop`) và **Android TV** (`isTv`) dùng `Mv2AdaptiveNavShell` / `Mv2AdaptiveRail` và `Mv2AdaptiveGrid`, trong khi **YomiHub Old Version** (`YomiUiStyle.classic`) và **Shiori (0.9.95)** (`YomiUiStyle.modern`) được giữ nguyên 100%.

---

## 1. Tệp mới cần sao chép vào `overlay/`

1. `staging\adaptive\lib\yomihub\ui\mangayomi_v2\mv2_adaptive.dart`
   → `overlay\lib\yomihub\ui\mangayomi_v2\mv2_adaptive.dart`
2. Gộp 2 khóa i18n trong `staging\adaptive\i18n_adaptive.json` (`"Thu gọn thanh bên"`, `"Mở rộng thanh bên"`) vào cả 18 tệp `overlay\assets\yomihub_i18n\*.json` (lưu ý: `"Thanh điều hướng"` đã có sẵn trong `overlay\assets\yomihub_i18n\en.json` dòng 1718).

---

## 2. Nối vào `overlay\lib\modules\main_view\main_screen.dart`

### 2.1. Kiểm chứng ký hiệu thật hiện có trong `main_screen.dart`
- **Imports**:
  - Dòng 1: `import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_nav_shell.dart';`
  - Dòng 8: `import 'package:mangayomi/yomihub/ui/ui_style.dart';` (`YomiUiStyle`, `YomiUi`)
  - Dòng 14: `import 'package:mangayomi/utils/platform_utils.dart';` (`isTv`, `kIsTvBuild`, `isDesktop`, `isMobile`)
  - Dòng 44: `import 'package:mangayomi/utils/extensions/build_context_extensions.dart';` (`context.isTablet`, định nghĩa tại `overlay\lib\utils\extensions\build_context_extensions.dart` dòng 44–46: `MediaQuery.of(this).size.width >= 600`)
- **`_MainScreenState`**:
  - Dòng 310: `YomiUiStyle _uiStyle = YomiUi.style;`
  - Dòng 312–320: `void _onPrefsChanged()`
  - Dòng 398: `final isReadingScreen = _isReadingScreen(location);` (hàm tĩnh tại dòng 625–629)
  - Dòng 407: `final uiModern = _uiStyle != YomiUiStyle.classic;`
  - Dòng 421–426: `final List<String> dest = buildMainNav(...)` (từ `overlay\lib\yomihub\library\library_hub.dart` dòng 92–127)
  - Dòng 447–452: `currentIndex`
  - Dòng 456: `final isLongPressed = ref.watch(isLongPressedStateProvider);`
  - Dòng 466–474: `final Widget shellChild = YomiHubShell(...)`
  - Dòng 477–530: `void onMobileDest(String destination)` (đã xử lý `YomiLibraryHub.resolve(destination)`, double-tap `kActivityNav`/`/history` → `_resumeLatestHistory`, double-tap Manga/Anime/Novel → `/globalSearch`, và `route.go(target)`)
  - Dòng 535–564: `useV2` và `Widget v2Shell()` (hiện đang có `!context.isTablet && !isTv`, dựng `List<Mv2NavDestination>` từ `_buildNavigationWidgetsMobile(ref, dest, context)` dòng 860–1006)
  - Dòng 576–605: `Scaffold(body: ..., bottomNavigationBar: ...)`
  - Dòng 637–858: `_buildNavigationWidgetsDesktop(WidgetRef ref, List<String> dest, BuildContext context)`
  - Dòng 1091–1352: `_TabletLayout` & `_TabletLayoutState` (bao gồm `_onDestinationTapped` dòng 1142–1173, `_handleTvKey` dòng 1186–1208, `_getNavigationRailWidth` dòng 1333–1351)
  - Dòng 1354–1460: `_MobileBottomNavigation`

### 2.2. Thay đổi cụ thể trong `main_screen.dart`

1. **Thêm import** (cạnh dòng 1):
```dart
import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_adaptive.dart';
```

2. **Thay đoạn `useV2` + `v2Shell()` tại dòng 532–564**:
   - Đổi điều kiện thành `final isV2 = _uiStyle == YomiUiStyle.mangayomiV2;`
   - Dùng `Mv2Adaptive.shouldUseRail(context)` để phân nhánh:
     - `false` (điện thoại màn dọc `< 600 dp`, không phải Windows/TV) → giữ nguyên `Mv2NavShell` (thanh nổi).
     - `true` (tablet `>= 600 dp`, Windows `isDesktop`, TV `isTv`) → dùng `Mv2AdaptiveNavShell`.
   - Chia sẻ chung hàm tạo `List<Mv2NavDestination>` (bổ sung truyền `tooltip: navDest.tooltip` để giữ gợi ý double-tap trên desktop/tablet).

```dart
              // YomiHub 0.6.3: "YomiHub New Version" (Mangayomi 0.9.96)
              // thích ứng cho cả điện thoại (thanh nổi), tablet >= 600 dp,
              // Windows (isDesktop) và Android TV (isTv).
              final isV2 = _uiStyle == YomiUiStyle.mangayomiV2;
              final useV2Rail = isV2 && Mv2Adaptive.shouldUseRail(context);

              List<Mv2NavDestination> v2Destinations() {
                final w = _buildNavigationWidgetsMobile(ref, dest, context);
                return <Mv2NavDestination>[
                  for (var i = 0; i < dest.length; i++)
                    w[i] is NavigationDestination
                        ? Mv2NavDestination(
                            id: dest[i],
                            label: (w[i] as NavigationDestination).label,
                            icon: (w[i] as NavigationDestination).icon,
                            selectedIcon:
                                (w[i] as NavigationDestination).selectedIcon,
                            tooltip: (w[i] as NavigationDestination).tooltip,
                          )
                        : Mv2NavDestination(
                            id: dest[i],
                            label: '',
                            icon: const SizedBox.shrink(),
                          ),
                ];
              }

              Widget v2Shell() {
                final d = v2Destinations();
                if (useV2Rail) {
                  return Mv2AdaptiveNavShell(
                    destinations: d,
                    selectedIndex: currentIndex,
                    onDestinationSelected: (i) => onMobileDest(dest[i]),
                    hideNavigation:
                        isLongPressed || !Mv2Adaptive.isRailLocation(location),
                    initialExpanded: YomiPrefs.isOpen
                        ? YomiPrefs.get<bool>('mv2RailExpanded', false)
                        : false,
                    onExpandedChanged: (expanded) {
                      if (YomiPrefs.isOpen) {
                        YomiPrefs.set('mv2RailExpanded', expanded);
                      }
                    },
                    child: shellChild,
                  );
                }
                return Mv2NavShell(
                  destinations: d,
                  selectedIndex: currentIndex,
                  onDestinationSelected: (i) => onMobileDest(dest[i]),
                  hideNavigation: isLongPressed || isReadingScreen,
                  useFloatingBar: true,
                  child: shellChild,
                );
              }
```

3. **Cập nhật `Scaffold` tại dòng 575–605** để `isV2` đi trước `context.isTablet` (nhờ vậy Old Version & Shiori vẫn đi vào `_TabletLayout` / `_MobileBottomNavigation` y hệt trước):

```dart
                  Flexible(
                    child: Scaffold(
                      body: isV2
                          ? v2Shell()
                          : context.isTablet
                          ? _TabletLayout(
                              isLongPressed: isLongPressed,
                              location: location,
                              dest: dest,
                              currentIndex: currentIndex,
                              route: route,
                              ref: ref,
                              buildNavigationWidgetsDesktop:
                                  _buildNavigationWidgetsDesktop,
                              child: shellChild,
                            )
                          : shellChild,
                      bottomNavigationBar: isV2 || context.isTablet
                          ? null
                          : _MobileBottomNavigation(
                              isLongPressed: isLongPressed,
                              location: location,
                              currentIndex: currentIndex,
                              dest: dest,
                              route: route,
                              ref: ref,
                              buildNavigationWidgetsMobile:
                                  _buildNavigationWidgetsMobile,
                              onDestinationSelected: onMobileDest,
                            ),
                    ),
                  ),
```

> **Kiểm tra Old Version & Shiori:** Khi `_uiStyle == YomiUiStyle.classic` hoặc `YomiUiStyle.modern`, `isV2` là `false` → nhánh `body` và `bottomNavigationBar` chạy đúng `_TabletLayout` / `_MobileBottomNavigation` như 0.6.2, không thay đổi bất kỳ hành vi nào.

---

## 3. Nối vào lưới thư viện: `overlay\lib\modules\library\widgets\library_gridview_widget.dart`

### 3.1. Kiểm chứng ký hiệu thật hiện có
- Dòng 9: `import 'package:mangayomi/utils/platform_utils.dart';`
- Dòng 10: `import 'package:mangayomi/yomihub/ui/ui_style.dart';`
- Dòng 11: `import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_manga_card.dart';`
- Dòng 16: `import 'package:mangayomi/modules/widgets/gridview_widget.dart';`
- Dòng 54–56: `final gridSize = ref.watch(libraryGridSizeStateProvider(itemType: widget.itemType));`
- Dòng 57–60: `return GridViewWidget(gridSize: gridSize, childAspectRatio: widget.isComfortableGrid ? 0.642 : 0.69, itemCount: widget.entriesManga.length, itemBuilder: ...)`
- Dòng 66: `if (YomiUi.isV2 && !isTv)` (trước đây bỏ qua `Mv2MangaCard` trên TV và dùng `GridViewWidget` khoảng cách 0 trên desktop/tablet)

### 3.2. Thay đổi cụ thể trong `library_gridview_widget.dart`

1. **Thêm import**:
```dart
import 'package:mangayomi/yomihub/ui/mangayomi_v2/mv2_adaptive.dart';
```

2. **Tại `_LibraryGridViewWidgetState.build` (dòng 51–100)**:
   Khi `YomiUi.isV2` được chọn, dùng `Mv2AdaptiveGrid` + `Mv2MangaCard` trước `GridViewWidget` cho cả điện thoại, tablet, Windows và TV (với `autofocus: isTv && index == 0` để D-pad từ `Mv2AdaptiveRail` bấm Phải vào thẳng ô đầu tiên). Nhánh `if (YomiUi.isV2 && !isTv)` cũ (dòng 66–99) bên trong `GridViewWidget` được gỡ bỏ vì `YomiUi.isV2` đã xử lý ở trên; khi `!YomiUi.isV2` (Old Version & Shiori) giữ nguyên hoàn toàn `GridViewWidget` + `CoverViewWidget` (dòng 100–216):

```dart
        final gridSize = ref.watch(
          libraryGridSizeStateProvider(itemType: widget.itemType),
        );
        if (YomiUi.isV2) {
          return Mv2AdaptiveGrid(
            gridSize: gridSize,
            isComfortableGrid: widget.isComfortableGrid,
            isCoverOnly: widget.isCoverOnlyGrid,
            itemCount: widget.entriesManga.length,
            itemBuilder: (context, index) {
              final entry = widget.entriesManga[index];
              return Consumer(
                builder: (context, ref, child) => Mv2MangaCard(
                  title: entry.name ?? '',
                  image: resolveCoverImage(entry, ref),
                  unreadCount: entry.unreadChaptersCount(widget.settings),
                  isLocal:
                      widget.localSource && (entry.isLocalArchive ?? false),
                  languageLabel:
                      widget.language && (entry.lang?.isNotEmpty ?? false)
                          ? entry.lang!.toUpperCase()
                          : null,
                  sourceLabel: widget.sourceBadge ? entry.source : null,
                  isComfortableGrid: widget.isComfortableGrid,
                  isCoverOnly: widget.isCoverOnlyGrid,
                  isSelected: widget.mangaIdsList.contains(entry.id),
                  autofocus: isTv && index == 0,
                  onTap: () => onTapEntry(
                    isLongPressed: ref.read(isLongPressedStateProvider),
                    ref: ref,
                    context: context,
                    entry: entry,
                  ),
                  onLongPress: () => handleLongOrSecondaryTap(
                    ref.read(isLongPressedStateProvider),
                    ref,
                    entry,
                  ),
                  onSecondaryTap: () => handleLongOrSecondaryTap(
                    ref.read(isLongPressedStateProvider),
                    ref,
                    entry,
                  ),
                ),
              );
            },
          );
        }
```

---

## 4. Ghi chú tương thích các tệp liên quan (không cần sửa)

- **`overlay\lib\modules\more\settings\appearance\providers\theme_provider.dart`** (dòng 57–59, 90–98): đã gọi `Mv2Theme.light` / `Mv2Theme.dark` khi `ref.watch(yomiUiStyleProvider) == YomiUiStyle.mangayomiV2`; bên trong `mv2_theme.dart` (dòng 692, 768–773) đã tự áp `Mv2Density.resolve()` (`tv` / `desktop` / `phone`), `_applyTvFocus` và `applyLiquidGlass`.
- **`overlay\lib\yomihub\ui\ui_style.dart`** (dòng 21, 43, 46): `YomiUi.isV2` trả `style == YomiUiStyle.mangayomiV2`, `YomiUi.isModern` vẫn `true` cho V2.
- **`overlay\lib\yomihub\library\library_hub.dart`** (dòng 92–127, 132–140, 180–184): `buildMainNav`, `navKeyForLocation`, `YomiLibraryHub.resolve` tiếp tục hoạt động y nguyên với `Mv2AdaptiveNavShell`.
- **`overlay\lib\modules\library\library_screen.dart`** (dòng 136–140): trên Android TV khi `tvHomeStyleProvider` đang bật ở mục Anime, vẫn giữ `TvAnimeHomeView`; nếu tắt `tvHomeStyleProvider` (hoặc trên các thư viện lưới khác), `LibraryGridViewWidget` sẽ tự dùng `Mv2AdaptiveGrid` + `Mv2MangaCard`. Dòng 222–225 (`navBarInset` + `RestoreBottomPadding`) hoạt động bình thường với `Mv2FloatingNavScope(enabled: false)` từ `Mv2AdaptiveNavShell`.
- **(Tùy chọn phụ sau này)** `overlay\lib\modules\widgets\cover_grid_skeleton.dart` hoặc `overlay\lib\modules\manga\home\manga_home_screen.dart` (dòng 950) có thể dùng `Mv2AdaptiveGridSkeleton` / `Mv2AdaptiveGrid` khi `YomiUi.isV2` nếu muốn đồng bộ thêm màn duyệt nguồn.

---

## 5. Gợi ý unit / widget test kiểm chứng sau tích hợp

Tạo tệp test mới trong `overlay\test\yh_063_mv2_adaptive_test.dart` kiểm tra:
1. `Mv2Adaptive.shouldUseRail`: `true` với `width >= 600`, `isTvOverride: true`, `isDesktopOverride: true`; `false` với điện thoại `390x844`.
2. `Mv2AdaptiveRail`: hiển thị bo góc + nhãn + chỉ báo viên thuốc; bấm nút `Thu gọn thanh bên` / `Mở rộng thanh bên` đổi chế độ hiển thị và kích thước mượt không overflow.
3. D-pad TV trong `Mv2AdaptiveNavShell` (`isTvOverride: true`): autofocus vào tab đang chọn, hiển thị viền focus + phóng to nhẹ khi focus, `ArrowRight` chuyển focus vào nội dung và `ArrowLeft` từ mép trái nội dung quay lại đúng tab của rail (cả LTR và RTL).
4. `Mv2AdaptiveGridSpec.resolve` & `Mv2AdaptiveGrid` + `Mv2MangaCard`: số cột co giãn hợp lý ở các bề rộng `390`, `700`, `1024`, `1440`, `1920`, không tràn `RenderFlex` khi `isComfortableGrid: true` với `typeScale: 1.33` (TV).
