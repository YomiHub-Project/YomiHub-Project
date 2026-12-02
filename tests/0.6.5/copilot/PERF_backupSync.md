# PERF — màn Sao Lưu & Đồng Bộ (`/backupSync`), khung hình 1,2–2,4 s

Phạm vi: chỉ đọc mã (đường dẫn tính từ `overlay/lib/modules/more/data_and_storage/`). Chưa chạy/đo trên máy (cấm chạy flutter) → các kết luận dưới đây là **suy luận từ mã**, chưa có bằng chứng profile; cần đo lại bằng DevTools sau khi sửa.

## Nguyên nhân gốc

### 1. (Chính) Màn `/backupSync` vẫn quét toàn bộ thư mục cache dù không hiển thị kết quả
- `data_and_storage.dart:42` — `ref.watch(totalChapterCacheSizeStateProvider)` nằm ở đầu `build`, **không phụ thuộc `backupSync`**.
- Giá trị này chỉ dùng ở `data_and_storage.dart:613` (`if (!backupSync) ...[`) → dòng 628–631. Trong chế độ `backupSync == true` kết quả bị bỏ.
- `providers/storage_usage.dart:12-18` — `build()` gọi `_getTotalDiskSpace()` ngay khi provider được watch lần đầu → mỗi lần mở `/backupSync` (provider autoDispose) lại quét đệ quy `cacheimagemanga` + `chapter_disk_cache` (`storage_usage.dart:50-56`).

### 2. `lengthSync()` từng tệp trên luồng UI
- `storage_usage.dart:61-75` — `directory.list(recursive: true).fold(...)` rồi `file.lengthSync()` (dòng 69) cho **mỗi tệp**. Cache ảnh manga có thể hàng chục nghìn tệp → mỗi lần là một syscall `stat` đồng bộ chặn isolate chính; `list()` bất đồng bộ nhưng callback `fold` chạy trên main isolate xen kẽ với vẽ khung hình → hiện tượng khung hình 1,2–2,4 s (đặc biệt trên thẻ nhớ/eMMC chậm như Note 9).
- Khi `clearCache` (dòng 22-45) xong, trạng thái chỉ gán thủ công; không có cache/tái dùng kết quả giữa các lần mở màn hình.

### 3. `existsSync()` trong `build` (phụ, nhỏ hơn nhưng lặp theo mỗi rebuild)
- `data_and_storage.dart:186` (`Directory(downloadLocationState.$2).existsSync()`) — nằm trong nhánh `!backupSync`, không ảnh hưởng `/backupSync`.
- `data_and_storage.dart:494` (`Directory(autoBackupLocation.$2).existsSync()`) — **nằm trong nhánh `backupSync`** (nhánh bắt đầu ở dòng 232), chạy mỗi lần widget rebuild. Một syscall nhưng trên đường dẫn thẻ SD tháo ra có thể treo vài chục–trăm ms; `build` còn rebuild mỗi khi 8 provider được watch (dòng 39-48) hoặc `YomiPrefs.changes` (dòng 59, 345, 548…) đổi.

### 4. Không phải nguyên nhân (đã loại trừ)
- Các việc nặng của sao lưu đã chạy trong isolate: `providers/backup.dart:251`, `backup_decoder.dart:79`, `backup_format.dart:74,112` (`Isolate.run`). `backup_format.dart:46` dùng `statSync` nhưng chỉ khi người dùng thao tác, không ở `build` (chưa kiểm tra luồng gọi chi tiết — mức tin cậy vừa).
- `backup.dart:64` `lengthSync` chỉ sau khi tạo zip, một tệp.

## Đề xuất sửa (diff)

### Sửa A — không watch kích thước cache khi ở màn Sao Lưu (hiệu quả lớn nhất, ít rủi ro)
```diff
--- a/overlay/lib/modules/more/data_and_storage/data_and_storage.dart
+++ b/overlay/lib/modules/more/data_and_storage/data_and_storage.dart
@@ build @@
-    final totalChapterCacheSize = ref.watch(totalChapterCacheSizeStateProvider);
+    // Chỉ ccần ở "Dữ liệu và bộ nhớ" (xem khối !backupSync cuối build);
+    // watch ở /backupSync sẽ kích hoạt quét toàn bộ cache vô ích.
+    final totalChapterCacheSize =
+        backupSync ? '' : ref.watch(totalChapterCacheSizeStateProvider);
```
(`totalChapterCacheSize` dùng tại dòng 631 chỉ trong khối `!backupSync`, nên giá trị rỗng an toàn.)

### Sửa B — quét kích thước trong isolate, dùng `stat` thay vì `lengthSync` trên main isolate
```diff
--- a/overlay/lib/modules/more/data_and_storage/providers/storage_usage.dart
+++ b/overlay/lib/modules/more/data_and_storage/providers/storage_usage.dart
@@
 import 'dart:io';
+import 'dart:isolate';
@@ class TotalChapterCacheSizeState
-  Future<int> _getTotalDiskSpace() async {
-    try {
-      final imageCacheSize = await _getdirectorySize(
-        await _storage.getCacheDirectory('cacheimagemanga'),
-      );
-      final chapterCacheSize = await _getdirectorySize(
-        await _storage.getCacheDirectory('chapter_disk_cache'),
-      );
-      return imageCacheSize + chapterCacheSize;
-    } catch (_) {}
-    return 0;
-  }
-
-  Future<int> _getdirectorySize(Directory directory) async {
-    try {
-      if (await directory.exists()) {
-        return await directory
-            .list(recursive: true, followLinks: false)
-            .where((entity) => entity is File)
-            .cast<File>()
-            .fold(0, (total, file) {
-              return total + file.lengthSync();
-            });
-      }
-    } catch (_) {}
-    return 0;
-  }
+  Future<int> _getTotalDiskSpace() async {
+    try {
+      final paths = [
+        (await _storage.getCacheDirectory('cacheimagemanga')).path,
+        (await _storage.getCacheDirectory('chapter_disk_cache')).path,
+      ];
+      // Toàn bộ liệt kê + stat chạy ngoài luồng UI.
+      return await Isolate.run(() => paths.fold<int>(0, (t, p) => t + _dirSize(p)));
+    } catch (_) {}
+    return 0;
+  }
+}
+
+int _dirSize(String path) {
+  var total = 0;
+  try {
+    final d = Directory(path);
+    if (!d.existsSync()) return 0;
+    for (final e in d.listSync(recursive: true, followLinks: false)) {
+      if (e is File) {
+        try { total += e.lengthSync(); } catch (_) {}
+      }
+    }
+  } catch (_) {}
+  return total;
+}
```
Lưu ý: `_storage.getCacheDirectory` phải gọi ở main isolate (dùng plugin path_provider) — đúng như diff; chỉ truyền `String` vào isolate. Cần đóng lại `class` ở đúng vị trí khi áp dụng (diff trên rút gọn `}` của lớp).

### Sửa C — cache kết quả (tránh quét lại mỗi lần mở)
```diff
@@ class TotalChapterCacheSizeState
+  static int? _cachedBytes;
+  static DateTime? _cachedAt;
   @override
   String build() {
+    final c = _cachedBytes, at = _cachedAt;
+    if (c != null && at != null &&
+        DateTime.now().difference(at) < const Duration(minutes: 5)) {
+      return c.formattedFileSize();
+    }
     _getTotalDiskSpace().then((value) {
       if (!ref.mounted) return;
+      _cachedBytes = value;
+      _cachedAt = DateTime.now();
       state = value.formattedFileSize();
     });
     return "0.00 B";
   }
@@ clearCache (sau khi xoá)
+      _cachedBytes = 0;
+      _cachedAt = DateTime.now();
```
Nên đặt `_cachedBytes = null` khi đọc ảnh mới ghi vào cache nếu muốn số liệu chính xác; chấp nhận sai lệch tối đa 5 phút cho màn thông tin.

### Sửa D — bỏ `existsSync` khỏi `build` ở `data_and_storage.dart:494`
Chuyển thành provider bất đồng bộ có cache theo đường dẫn:
```diff
+final _dirExistsProvider = FutureProvider.autoDispose.family<bool, String>(
+  (ref, path) => Directory(path).exists(),
+);
@@ dòng 492-495
-                    final missing = autoBackupLocation.$2.isNotEmpty &&
-                        !Directory(autoBackupLocation.$2).existsSync();
+                    final missing = autoBackupLocation.$2.isNotEmpty &&
+                        ref.watch(_dirExistsProvider(autoBackupLocation.$2))
+                            .maybeWhen(data: (e) => !e, orElse: () => false);
```
Áp dụng tương tự cho dòng 186 (ít cấp thiết hơn vì ở nhánh `!backupSync`).

## Thứ tự ưu tiên & cách kiểm chứng
1. Sửa A (1 dòng, loại bỏ nguyên nhân chính) → 2. Sửa B+C (cho màn "Dữ liệu và bộ nhớ") → 3. Sửa D.
Kiểm chứng (chưa làm, chờ người có máy): mở DevTools Performance → vào `/backupSync` với cache lớn (≥10k tệp); mong đợi không còn khung hình >100 ms; xác nhận số kích thước ở "Dữ liệu và bộ nhớ" vẫn đúng và `clearCache` về `0.00 B`.

## Giới hạn
- Chưa đo thực tế; số lượng tệp trong cache và thời gian trên Note 9 là giả định.
- Chưa duyệt các widget con ngoài tệp này (ví dụ màn sao lưu đám mây) — log chỉ chỉ ra `/backupSync`; nếu sau sửa A vẫn chậm, cần profile thêm các `ListTile` ở dòng 232–612.
