# A7 — Sao lưu/khôi phục cách hiển thị & sắp xếp riêng từng Danh Mục (thiết kế, YomiHub 0.6.5 r3)

Chỉ đọc mã (git grep/đọc tệp), không sửa overlay/docs/src, không chạy flutter. Mọi khẳng định kèm `tệp:dòng` (đường dẫn tính từ gốc dự án).

## 1. Hiện trạng (bằng chứng)

1. **Model `Category` không có trường hiển thị/sắp xếp**: chỉ có `id, clientId, name, forManga, pos, hide, shouldUpdate, forItemType, updatedAt` — `overlay/lib/models/category.dart:8-19`; `toJson/fromJson` cũng chỉ gồm các trường đó — `category.dart:32-60`.
2. **App KHÔNG có cài đặt hiển thị/sắp xếp theo từng danh mục.** Cả hai đều lưu **toàn cục theo loại nội dung (itemType)** trong `Settings`:
   - Kiểu hiển thị: `LibraryDisplayTypeState.build` đọc `settings.displayType` / `animeDisplayType` / `novelDisplayType` theo itemType — `overlay/lib/modules/library/providers/library_state_provider.dart:16-27`; ghi ở `:42-58` (`settingsRepository.save`).
   - Sắp xếp: `SortLibraryMangaState` đọc `settings.sortLibraryManga / sortLibraryAnime / sortLibraryNovel` — `library_state_provider.dart:700-713`; ghi `:716-733`. Kiểu dữ liệu `SortLibraryManga{index, reverse}` — `overlay/lib/models/settings.dart:1332-1342`.
   - Cỡ lưới: `libraryGridSizeStateProvider(itemType:)` — `overlay/lib/modules/library/widgets/library_settings_sheet.dart:650`.
   - Các widget dùng chung một giá trị cho mọi tab danh mục: `LibraryBody` nhận một `displayType` duy nhất (`overlay/lib/modules/library/widgets/library_body.dart:37,60`) và sắp xếp bằng `sortLibraryMangaStateProvider(itemType, settings)` không có tham số danh mục (`library_body.dart:73`, `:216`); tab danh mục chỉ lọc `m.categories?.contains(categoryId)` (`library_body.dart:90-92`, `:223`) với `categoryId` truyền từ `library_screen.dart:434,539`.
   - Bảng cài đặt (`library_settings_sheet.dart:338-398`) cũng chỉ gọi provider theo itemType.
3. Kết luận: **"hiển thị riêng từng danh mục" hiện chưa tồn tại** trong app; A7 gồm 2 phần: (a) tính năng lưu theo danh mục (nếu chủ dự án muốn), (b) sao lưu/khôi phục nó. Phần toàn cục hiện đã được sao lưu sẵn vì nằm trong `Settings` (`overlay/lib/modules/more/data_and_storage/providers/backup.dart:191-192`, chỉ khôi phục ở nhánh replace "device config", xem chú thích `restore.dart:252-255`).
4. **Đường sao lưu YomiHub Extras**: `YomiBackupExtras.collect` ghi mọi khóa của các hộp Hive trong `boxes` (gồm `yomihub_prefs`) — `overlay/lib/yomihub/backup/yomi_backup_extras.dart:21-35,87-111`; `restore` `box.put` từng khóa — `:152-175`; gọi từ `backup.dart:224` và `restore.dart:481-485` (chỉ khi `full`). Chú thích `overlay/lib/yomihub/prefs/yomi_prefs.dart:10`: "Every key here is included in backups". Tiền lệ khóa cần ánh xạ id: `mergedChapterOrigins` bị bỏ qua ở `yomi_backup_extras.dart:163-165` và phục hồi riêng với `idMap` (`restore.dart:475-480`, `yomihub/merge/chapter_origins.dart:11-12`).
5. **Vấn đề id danh mục khi khôi phục**:
   - Nhánh *thay thế*: `categoryRepository.clearSync(); putAllSync(categories)` — id giữ nguyên từ JSON (`Category.fromJson` đọc `id`, `category.dart:25`; `restore.dart:430-433`).
   - Nhánh *gộp*: tạo `oldToNewCategoryId`, khớp theo `(name, forItemType)`, danh mục mới bị `id = null` rồi cấp id mới — `restore.dart:585-601`. Bản đồ này chỉ là biến cục bộ, không trả ra ngoài (hàm chỉ trả `Map<int,int>` id chương, `restore.dart:575`).
   ⇒ **Khóa theo `id` danh mục sẽ sai khi gộp**; nên khóa theo cặp ổn định `(forItemType, name)` — đúng tiêu chí hàm gộp đã dùng.

## 2. Đề xuất định dạng lưu

Không đụng schema Isar (tránh `build_runner`/migration và không làm hỏng bản sao lưu cũ). Dùng hộp **`yomihub_prefs`** có sẵn trong `boxes` → **tự động nằm trong sao lưu, đồng bộ đám mây** mà không sửa danh sách `boxes`.

Khóa Hive `categoryDisplay` (giá trị là Map JSON-an-toàn, qua `_safe` ở `yomi_backup_extras.dart:39-50`):

```json
{
  "v": 1,
  "items": {
    "0|Yêu thích": {"display": 1, "sort": {"index": 3, "reverse": true}, "grid": 4},
    "1|Đang xem":  {"display": 3}
  }
}
```

- Khóa = `"<ItemType.index>|<tên danh mục>"` (ItemType index như `forItemType.index` ở `category.dart:55`).
- Giá trị: `display` = `DisplayType.index` (như `settings.dart:1052`), `sort` = `SortLibraryManga.toJson()` (`settings.dart:1341`), `grid` = cỡ lưới; mọi trường tùy chọn; thiếu ⇒ dùng cài đặt toàn cục (hành vi hiện tại).
- Danh mục "Mặc định/Tất cả" (không có `Category`) dùng khóa `"<itemType>|*"`.

Đoạn mã đề xuất (tệp mới `overlay/lib/yomihub/library/category_display_store.dart`):

```dart
class CategoryDisplayStore {
  static const _key = 'categoryDisplay';
  static String keyOf(Category c) => '${c.forItemType.index}|${c.name}';

  static Map<String, dynamic> _items() {
    final m = YomiPrefs.get<Map>(_key, const {})['items'];
    return m is Map ? Map<String, dynamic>.from(m) : <String, dynamic>{};
  }

  static Map<String, dynamic>? of(Category c) {
    final v = _items()[keyOf(c)];
    return v is Map ? Map<String, dynamic>.from(v) : null;
  }

  static Future<void> put(Category c, Map<String, dynamic> v) async {
    final items = _items()..[keyOf(c)] = v;
    await YomiPrefs.put(_key, {'v': 1, 'items': items});
  }

  /// Gọi khi đổi tên / xóa danh mục (nơi gọi categoryRepository.putSync/delete).
  static Future<void> rename(Category c, String newName) async {
    final items = _items();
    final v = items.remove(keyOf(c));
    if (v != null) {
      items['${c.forItemType.index}|$newName'] = v;
      await YomiPrefs.put(_key, {'v': 1, 'items': items});
    }
  }
}
```

(`YomiPrefs.get/put` là API sẵn có tại `yomihub/prefs/yomi_prefs.dart`, được import ở `yomi_backup_extras.dart:6`; cần xác nhận tên hàm ghi khi cài đặt.)

Đọc: `LibraryBody` (tab danh mục) ưu tiên `CategoryDisplayStore.of(category)?['display']` trước `displayType` toàn cục (`library_body.dart:37,142`); sắp xếp tương tự thay cho `sortLibraryMangaStateProvider` (`library_body.dart:73,216`). Ghi: `library_settings_sheet.dart:338-398` ghi vào store khi đang ở tab danh mục cụ thể.

## 3. Sao lưu

Không cần sửa `collect()`: `yomihub_prefs` đã được dump toàn bộ khóa (`yomi_backup_extras.dart:98-109`), nên `categoryDisplay` đi cùng trong `backup['yomihub']['boxes']['yomihub_prefs']['categoryDisplay']`. Công tắc: nếu muốn tách, thêm `if (name == 'yomihub_prefs')` lọc khóa theo cờ như `backupBooru` (`:90`) — không bắt buộc.

## 4. Khôi phục & tương thích

| Tình huống | Hành vi |
|---|---|
| Bản sao lưu cũ (không có khóa `categoryDisplay`) | `restore` không đụng khóa; danh mục dùng cài đặt toàn cục — **không lỗi** (vòng lặp chỉ `put` các khóa có mặt, `yomi_backup_extras.dart:161-167`). |
| Bản sao lưu mới nạp vào app cũ (≤0.6.5 trước A7) | Khóa lạ trong hộp Hive được bỏ qua hoàn toàn khi hiển thị; vô hại. |
| Khôi phục *thay thế* | `box.put` ghi đè `categoryDisplay`; khóa theo tên nên khớp danh mục vừa nạp (`restore.dart:430-433`). |
| Khôi phục *gộp* | **Vấn đề**: `box.put` sẽ ghi đè toàn bộ khóa của máy hiện tại. Cần xử lý riêng như `mergedChapterOrigins`: thêm vào chỗ bỏ qua ở `yomi_backup_extras.dart:163-165` và gộp từng mục (ưu tiên mục đã có trên máy), chỉ giữ mục có danh mục tương ứng tồn tại hoặc vừa được tạo. |

Đoạn mã đề xuất trong `restore`:

```dart
if (name == 'yomihub_prefs' && kv.key == 'categoryDisplay') {
  await CategoryDisplayStore.mergeFrom(kv.value, replace: !merge);
  continue;
}
```
(`restore(Map extras)` hiện chưa nhận cờ `merge` — thêm tham số `{bool merge = false}` và truyền từ `restore.dart:483`.)

```dart
static Future<void> mergeFrom(dynamic incoming, {required bool replace}) async {
  final src = incoming is Map ? incoming['items'] : null;
  if (src is! Map) return;
  final items = replace ? <String, dynamic>{} : _items();
  for (final e in src.entries) {
    if (e.value is! Map) continue;
    items.putIfAbsent('${e.key}', () => Map<String, dynamic>.from(e.value as Map));
  }
  // Loại mục mồ côi: danh mục không tồn tại
  final valid = categoryRepository.getAll().map(keyOf).toSet();
  items.removeWhere((k, _) => !k.endsWith('|*') && !valid.contains(k));
  await YomiPrefs.put(_key, {'v': 1, 'items': items});
}
```

Lưu ý thứ tự: `YomiBackupExtras.restore` chạy **sau** khi DB danh mục đã nạp (`restore.dart:430-433,481-485`), nên lọc mồ côi theo `categoryRepository.getAll()` là đúng. Đồng thời `restore` chỉ chạy khi `full` (`restore.dart:481`): khôi phục không-full sẽ không nạp cài đặt hiển thị — chấp nhận được, ghi vào tài liệu.

## 5. Rủi ro / kiểm thử cần chạy (chưa chạy — chưa có bằng chứng "ĐẠT")

- Đổi tên/xóa danh mục phải gọi `rename/remove` (tìm chỗ gọi `categoryRepository.putSync`; chưa khảo sát hết).
- Hai danh mục cùng tên cùng loại: khóa trùng (restore gộp đã coi chúng là một, `restore.dart:590-592`).
- Đồng bộ cloud (`services/sync/sync_entity_applier.dart:146-188` ánh xạ danh mục theo `clientId`) không mang `categoryDisplay`; chỉ sao lưu hộp Hive mang nó.
- Test đề xuất: (1) backup→restore thay thế, (2) restore gộp vào máy đã có cài đặt khác, (3) nạp tệp sao lưu 0.6.4 không có khóa, (4) đổi tên danh mục rồi restore.
- Phương án thay thế (không khuyến nghị): thêm trường `displayType/sortIndex/sortReverse` vào `Category` (+ `fromJson/toJson`, chạy build_runner, migration Isar); sao lưu tự động theo `backup.dart:152` nhưng đổi schema và `category.g.dart` — rủi ro cao hơn.
