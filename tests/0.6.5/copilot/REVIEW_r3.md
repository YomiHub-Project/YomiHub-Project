# REVIEW_r3 — Review mã mới YomiHub 0.6.5 (đợt 3)

Phạm vi: 13 tệp trong brief (đường dẫn tính từ `overlay/lib/`). Chỉ đọc mã; chưa chạy flutter/dart nên **mọi kết luận dựa trên đọc mã, chưa chạy thử**. Dòng = số dòng hiện tại của tệp. Không có bí mật nào được ghi vào báo cáo.

## Tổng hợp

| Mức | Số |
|---|---|
| Nghiêm trọng | 2 |
| Vừa | 14 |
| Nhỏ | 33 |
| **Tổng** | **49** |

Tệp không phát hiện lỗi: `library_app_bar.dart` (chỉ đọc dòng 240–241 + import dòng 25: `if (!isSearch) const YomiQuickBackupButton()` — dùng đúng; lỗi nằm ở `quick_backup.dart`, xem V3).

---

## NGHIÊM TRỌNG

### N1. Sao lưu đám mây thủ công và "Gửi sang ứng dụng khác" luôn gồm mục nhạy cảm
- `yomihub/cloud/cloud_backup_screen.dart:60` (`list: List.generate(11, (i) => i)`) + `modules/more/data_and_storage/providers/backup.dart:227` (`includeSensitive: list.contains(8)`).
- `_makeBackup()` tạo bản có đủ mục 0..10, gồm mục 8 ⇒ `YomiBackupExtras.collect(includeSensitive: true)` ghi token tracker, `warpAccount`, `proxyPassword`, `proxyUrl`, `creds` vào tệp rồi đẩy lên Drive/OneDrive/Dropbox/WebDAV/Telegram, hoặc chia sẻ qua Zalo/Gmail… (`_uploadNow`, nút "Tải bản sao lưu mới lên", `_shareToApps`). Hành vi này khác với sao lưu tự động (theo mục người dùng chọn) và khác mô tả trên màn hình.
- Sửa: dùng đúng danh sách mục người dùng đã chọn, loại mục 8 trừ khi người dùng bật rõ.
```diff
-      list: List.generate(11, (i) => i),
+      list: ref.read(backupFrequencyOptionsStateProvider).where((i) => i != 8).toList(),
```
(hoặc thêm cờ riêng "kèm dữ liệu nhạy cảm" mặc định tắt cho đường đám mây/chia sẻ).

### N2. Khóa API SauceNAO nằm trong bản sao lưu (kể cả khi không bật "nhạy cảm")
- `yomihub/backup/yomi_backup_extras.dart:37` — `_sensitiveKeys` không có `saucenaoApiKey` (`reverse_image_search.dart:25`, lưu trong `yomihub_prefs`, hộp luôn được sao lưu, dòng 104–107). Kết hợp N1 ⇒ khóa API đi lên đám mây dạng rõ.
- Sửa:
```diff
-  static const _sensitiveKeys = {'warpAccount', 'proxyPassword', 'proxyUrl', 'creds'};
+  static const _sensitiveKeys = {'warpAccount', 'proxyPassword', 'proxyUrl', 'creds', 'saucenaoApiKey'};
```
Nên rà thêm mọi khóa bí mật khác trong `yomihub_prefs`/`yomihub_browser` (chưa kiểm tra hết các khóa — cần soát tay).

---

## VỪA

### V1. Lộ khóa API SauceNAO vào nhật ký
- `yomihub/search/reverse_image_search.dart:78` đặt `api_key` trong query; `:90` ghi `$e`. `http.ClientException`/`SocketException` thường chứa URI đầy đủ ⇒ khóa vào log (và log có thể gửi đi báo lỗi).
- Sửa: gửi khóa bằng form field và che chuỗi lỗi.
```diff
-      AppLogger.log('[Tìm ảnh] SauceNAO thất bại: $e', logLevel: LogLevel.warning);
+      AppLogger.log('[Tìm ảnh] SauceNAO thất bại: ${'$e'.replaceAll(RegExp(r'api_key=[DA-AN]'), 'api_key=[DA-AN]')}', logLevel: LogLevel.warning);
```
(và `..fields['api_key'] = key` thay cho query nếu API chấp nhận).

### V2. Hình thu nhỏ và link kết quả bỏ qua đường VPN/Tor; `Uri.parse` không an toàn
- `reverse_image_search.dart:216` `Image.network(m.thumbnail)` gọi trực tiếp (không qua `yomiDartHttpClient()` như lúc tải lên, dòng 70) ⇒ lộ IP khi đang bật VPN/Tor và bị chặn ở mạng VN. `:223` `Uri.parse(m.urls.first)` ném `FormatException` nếu URL xấu, và không kiểm tra scheme (dữ liệu từ máy chủ ngoài).
```diff
-                      : () => launchUrl(Uri.parse(m.urls.first), mode: LaunchMode.externalApplication),
+                      : () {
+                          final u = Uri.tryParse(m.urls.first);
+                          if (u != null && (u.scheme == 'http' || u.scheme == 'https')) {
+                            launchUrl(u, mode: LaunchMode.externalApplication);
+                          }
+                        },
```
Với thumbnail: tải bằng cùng client rồi `Image.memory`, hoặc bỏ thumbnail khi VPN bật.

### V3. `ref` dùng sau nhiều `await` trong sao lưu nhanh
- `yomihub/backup/quick_backup.dart:74,79,81` (`targetDirectory(ref)`, `ref.read(doBackUpProvider…)`): nếu người dùng rời Thư Viện khi sao lưu đang chạy, `WidgetRef` đã dispose ⇒ ném `Bad state: Cannot use "ref" after the widget was disposed`; sao lưu báo lỗi giả, `BotToast` hiện thất bại. Dialog xác nhận (dòng 58) cũng ở trước.
- Sửa: lấy các giá trị cần trước mọi `await` hoặc dùng `ProviderContainer`:
```diff
-  static Future<String?> run(WidgetRef ref, BuildContext context) async {
+  static Future<String?> run(WidgetRef ref, BuildContext context) async {
+    final container = ProviderScope.containerOf(context, listen: false);
 ...
-      final dir = await targetDirectory(ref);
+      final dir = await targetDirectory(container);   // đổi chữ ký: nhận ProviderContainer
 ...
-      await ref.read(doBackUpProvider(list: ref.read(backupFrequencyOptionsStateProvider), ...).future);
+      await container.read(doBackUpProvider(list: container.read(backupFrequencyOptionsStateProvider), ...).future);
```

### V4. Thông báo "Đã sao lưu" trong khi tải lên đám mây vẫn chạy ngầm/có thể lỗi
- `quick_backup.dart:91–95` + `backup.dart:68` (`unawaited(uploadInBackground(...))`). Người dùng thấy thành công, lỗi đám mây chỉ nằm ở `lastResults`/log. Gợi ý: sau `doBackUp`, nếu có dịch vụ bật tự động, chờ `lastResults` hoặc hiện "Đang tải lên đám mây…" và báo kết quả; ít nhất ghi rõ trong toast "(đám mây: xem Sao lưu đám mây)".

### V5. Khôi phục `yomihub_vpn` ghi đè cờ crash-guard của Tor
- `yomi_backup_extras.dart:100–107` (collect) và `:166` (restore: `box.put` mọi khóa). Hộp `yomihub_vpn` chứa `torStartPending`/`torCrashStrikes` (`vpn_service.dart:554,561,679`). Bản sao lưu tạo lúc Tor đang khởi động (cờ = true) sẽ làm lần mở sau khi khôi phục bị coi là "Tor làm app thoát" ⇒ tính strike/tắt Tor oan.
```diff
+  static const _runtimeKeys = {'torStartPending', 'torCrashStrikes'};
 ...
-          for (final k in box.keys)
-            if (includeSensitive || !_sensitiveKeys.contains('$k'))
+          for (final k in box.keys)
+            if (!_runtimeKeys.contains('$k') && (includeSensitive || !_sensitiveKeys.contains('$k')))
 ...
+            if (_runtimeKeys.contains('${kv.key}')) continue;   // trong restore
```

### V6. Khôi phục kho tiện ích không đổi địa chỉ cũ → trùng kho
- `yomi_backup_extras.dart:131–140`: `merge` so sánh `_norm(r.jsonUrl)` mà không qua `BuiltinExtensions.migrateUrl`. Bản sao lưu cũ (trước 0.6.5) chứa `kiritokmn1403/...` và `…/mangayomi/<type>.json`; khôi phục sau khi `_migrate065` đã chạy (cờ `repo_migrated_065` đã đặt, `builtin_extensions.dart:478`) sẽ thêm lại kho cũ (trùng với kho mới) và không bao giờ được di chuyển nữa. Tương tự `extensions` đã cài (`sourceCodeUrl`).
```diff
-          final known = list.map((e) => _norm(e.jsonUrl)).toSet();
+          final known = list.map((e) => _norm(BuiltinExtensions.migrateUrl(e.jsonUrl ?? ''))).toSet();
 ...
-              final r = Repo.fromJson(Map<String, dynamic>.from(j));
-              if (_norm(r.jsonUrl).isEmpty || !known.add(_norm(r.jsonUrl))) {
+              var r = Repo.fromJson(Map<String, dynamic>.from(j));
+              final nu = BuiltinExtensions.migrateUrl(r.jsonUrl ?? '');
+              if (_norm(nu).isEmpty || !known.add(_norm(nu))) {
                 continue;
               }
+              r = Repo(name: r.name, website: r.website == null ? null : BuiltinExtensions.migrateUrl(r.website!), jsonUrl: nu, hidden: r.hidden);
```
(thêm import `builtin_extensions.dart`).

### V7. Lịch sử trình duyệt đi theo mọi bản sao lưu (kể cả lên đám mây) mặc định bật
- `yomi_backup_extras.dart:95`: `backupBrowserHistory` mặc định `true`, hộp `yomihub_browser_history` không bị lọc theo `includeSensitive`. Cùng N1 ⇒ lịch sử duyệt web rời máy. Đề xuất: mặc định `false` cho đường đám mây/chia sẻ, hoặc coi là mục nhạy cảm (`if (!includeSensitive && name == 'yomihub_browser_history') continue;`) — cần chủ dự án quyết (đổi hành vi mặc định).

### V8. Tiếp tục tải lên Google Drive sau lỗi 308 không có `Range` sai vị trí
- `cloud_backup_service.dart:464–465`: `range == null ? end : …`. Với phản hồi 308 không có header `Range`, Google chưa nhận byte nào ⇒ phải gửi lại từ 0, không phải `end`. Hiện bỏ qua chunk ⇒ tệp hỏng hoặc 400.
```diff
-          pos = range == null ? end : int.parse(range.split('-').last) + 1;
+          pos = range == null ? 0 : int.parse(range.split('-').last) + 1;
```
(và chặn vòng lặp vô hạn: đếm số lần 308 không tiến triển).

### V9. Tên tệp từ máy chủ dùng thẳng làm đường dẫn khi tải về
- `cloud_backup_service.dart:513` (Drive), `:626/:734` (OneDrive/Dropbox, tương tự), `:876` (WebDAV, tên lấy từ `Uri.decodeComponent(href.split('/').last)` dòng 859 → `%2F`/`..` thành `/`), `:1492` (Telegram `file.name`). `p.join(into.path, f.name)` với tên chứa `../` ghi ra ngoài thư mục tạm.
```diff
-    final out = File(p.join(into.path, f.name));
+    final out = File(p.join(into.path, p.basename(f.name.replaceAll('\\', '/'))));
```
Áp dụng cho mọi `download`.

### V10. Tệp sao lưu tạm không bao giờ bị xóa
- `cloud_backup_screen.dart:58–62` (`_makeBackup`), `:187` (chia sẻ), `:222` (tải về để khôi phục), `cloud_backup_service.dart:1608` (`tempDir`). Mỗi lần bấm tạo thêm một bản đầy đủ (chứa dữ liệu nhạy cảm, xem N1) trong `…/yomihub_cloud` vĩnh viễn.
```diff
   Future<void> _uploadNow() async {
     await _guard(() async {
       final path = await _makeBackup();
-      final res = await svc.uploadInBackground(path, onlyAuto: false);
+      final res = await svc.uploadInBackground(path, onlyAuto: false);
+      try { await File(path).delete(); } catch (_) {}
```
(tương tự các đường khác; thêm dọn thư mục tạm lúc `CloudBackupService.load()`).

### V11. Không có timeout cho Drive/OneDrive/Dropbox/WebDAV; tải lên tuần tự có thể treo
- `cloud_backup_service.dart:115` (`_client = http.Client()` dùng chung), các `_client.post/put/send` (ví dụ 147, 420, 446, 826) không `.timeout`. Chỉ Telegram có timeout. `uploadInBackground` (1576–1592) chạy tuần tự ⇒ một dịch vụ treo chặn các dịch vụ sau và giữ tác vụ `unawaited` mãi.
```diff
-      final r = await _client.put(session, headers: {...}, body: bytes);
+      final r = await _client.put(session, headers: {...}, body: bytes).timeout(const Duration(minutes: 3));
```
và bọc `pr.upload(File(path)).timeout(const Duration(minutes: 20))` trong `uploadInBackground`.

### V12. `yomiSwitchMap` — luồng không bao giờ kết thúc, lỗi đồng bộ và rò rỉ khi hủy
- `perf/updates_preload.dart:88–95`: `source.listen` không có `onDone` ⇒ khi `source` kết thúc, `c` không đóng (provider treo ở trạng thái "đang tải"); inner kết thúc cũng không được xử lý.
- `:91` `map(v)` ném đồng bộ ⇒ lỗi rơi vào zone, không vào `c.addError`; `inner` cũ đã bị hủy.
- `:105–108` `onCancel`: nếu `inner.cancel()` ném lỗi thì `outer.cancel()` không chạy ⇒ rò rỉ subscription nguồn.
- `:97–104` pause/resume: inner mới tạo trong lúc đang pause (sự kiện outer đã xếp hàng) không bị pause ⇒ phát dữ liệu khi controller đang tạm dừng (được đệm, nhưng không tôn trọng backpressure); `old?.cancel()` (dòng 92) không `await`, lỗi hủy không được bắt.
- Sửa đề xuất:
```diff
 Stream<R> yomiSwitchMap<T, R>(Stream<T> source, Stream<R> Function(T) map) {
   StreamSubscription<T>? outer;
   StreamSubscription<R>? inner;
+  var outerDone = false;
   late final StreamController<R> c;
   c = StreamController<R>(
     onListen: () {
       outer = source.listen(
         (v) {
           final old = inner;
-          inner = map(v).listen(c.add, onError: c.addError);
-          old?.cancel();
+          inner = null;
+          unawaited(old?.cancel().catchError((_) {}) ?? Future.value());
+          try {
+            final s = c.isPaused;
+            inner = map(v).listen(c.add, onError: c.addError, onDone: () {
+              inner = null;
+              if (outerDone) c.close();
+            });
+            if (s) inner!.pause();
+          } catch (e, st) {
+            c.addError(e, st);
+          }
         },
         onError: c.addError,
+        onDone: () {
+          outerDone = true;
+          if (inner == null) c.close();
+        },
       );
     },
     onPause: () { outer?.pause(); inner?.pause(); },
     onResume: () { outer?.resume(); inner?.resume(); },
     onCancel: () async {
-      await inner?.cancel();
-      await outer?.cancel();
+      try { await inner?.cancel(); } finally { await outer?.cancel(); }
     },
   );
   return c.stream;
 }
```
Lưu ý: nếu `source` là broadcast, `c` đơn-đăng-ký vẫn ổn với một người nghe; cần kiểm tra nơi gọi (isar_providers.dart) không nghe hai lần. Chưa chạy thử.

### V13. Bộ đệm `kUpdateMangaCache` có thể bị ghi đè bởi lần nạp cũ
- `perf/updates_preload.dart:49–58`: sau `await isar.mangas.getAll` mới `clear()+addAll`. Khi dùng với `yomiSwitchMap`, lần nạp của sự kiện cũ vẫn chạy tiếp (hủy subscription không hủy Future đang chạy) và có thể ghi đè dữ liệu của sự kiện mới hơn ⇒ UI hiện manga cũ/thiếu một lúc. Sửa: số thế hệ.
```diff
+int _cacheGen = 0;
 Future<List<Update>> preloadUpdateChapters(...) async {
+  final gen = ++_cacheGen;
 ...
-    kUpdateMangaCache
-      ..clear()
-      ..addAll(fresh);
+    if (gen == _cacheGen) {
+      kUpdateMangaCache..clear()..addAll(fresh);
+    }
```

### V14. Mã QR dài: giới hạn 2900 ký tự sai với mức sửa lỗi M
- `qr/qr_screen.dart:434` (kiểm tra `data.length > 2900`) vs `:454` (`QrErrorCorrectLevel.M`). QR v40-M chứa tối đa 2331 byte (2953 byte chỉ ở mức L). Chuỗi 2332–2900 ký tự (hoặc ít hơn nếu có tiếng Việt, vì tính theo byte UTF-8) làm `QrImageView` báo lỗi/hiển thị trống.
```diff
-              child: data.length > 2900
+              child: utf8.encode(data).length > 2331
```
(thêm `import 'dart:convert';`; cập nhật văn bản thông báo "~2.300 byte").

---

## NHỎ

### n1. Trùng URL khi tạo QR "Kho tiện ích của tôi"
- `qr_screen.dart:273–278`: sau di chuyển 0.6.5 cả ba loại (manga/anime/novel) trỏ cùng `repo/index.json` ⇒ URL lặp 3 lần trong một mã QR (dài, dễ vượt giới hạn V14). `…].toSet().toList()`.

### n2. `res.isEmpty` có thể là null-deref
- `qr_screen.dart:105–106`: `FilePicker.pickFiles` (API đang dùng) — nếu trả về `null` khi người dùng hủy thì `res.isEmpty` ném lỗi. Cần đối chiếu phiên bản `file_picker` trong `pubspec`; nếu nullable: `final path = res == null || res.isEmpty ? null : res.first.path;`. (Chưa kiểm tra được vì không chạy flutter.)

### n3. Giải mã ảnh QR trên luồng UI, bỏ qua alpha
- `qr_screen.dart:124–134`: `decodeImage` + vòng lặp pixel đồng bộ trên UI isolate (ảnh lớn ⇒ giật); PNG trong suốt (alpha 0, RGB đen) bị đọc sai. Dùng `compute`/`Isolate.run`, và trộn nền trắng theo alpha.

### n4. `analyzeImage` không bọc try/catch
- `qr_screen.dart:110`: lỗi plugin làm `_fromImage` ném ngoại lệ chưa bắt; bọc `try { … } catch (_) {}` rồi rơi xuống `_decodeFile`.

### n5. Mã vừa quét hiển thị nguyên văn kể cả cấu hình VPN/khóa
- `qr_screen.dart:371`: `_last` (có thể là chuỗi `vless://…`, WireGuard `[Interface]` kèm PrivateKey) hiện trên màn hình; nên che khi `_vpnType(_last!) != null`.

### n6. Biểu thức chính quy `repo index` quá rộng
- `qr_screen.dart:155–158`: khớp bất kỳ URL http(s) nào *chứa* `index.json` ở bất cứ đâu (cả trong query), không neo cuối/đường dẫn. Vẫn có hộp xác nhận nên mức nhỏ; nên dùng `Uri.path`.

### n7. Hai chuỗi `Uri.parse` chưa an toàn + `launchUrl` không chờ
- `cloud_backup_screen.dart:105,118`: `Uri.parse(prompt.url!)` có thể ném; dòng 105 không `await`. Dùng `Uri.tryParse` và kiểm tra scheme https.

### n8. `Navigator.maybePop` có thể đóng nhầm màn hình
- `cloud_backup_screen.dart:114` + `_showDeviceCode` (127–148): hộp thoại `barrierDismissible: false` vẫn bị nút Back của Android đóng; sau đó `maybePop()` đóng luôn **màn hình Sao lưu đám mây**. Sửa: bọc `PopScope(canPop: false, …)` trong hộp thoại, hoặc giữ `NavigatorState`/route của hộp thoại để đóng đúng.

### n9. Không `dispose` TextEditingController
- `cloud_backup_screen.dart:66` (`ctrls`), `:155` (`_askCode`); rò rỉ nhỏ. Dispose sau khi dialog đóng.

### n10. "Ngắt kết nối" không hỏi lại, không thu hồi token
- `cloud_backup_screen.dart:371–375`: một chạm xóa kết nối (mất token Telegram/OAuth, phải nhập lại). Thêm hộp xác nhận.

### n11. Hiển thị `r.error` thô trong "Lần tải lên gần nhất"
- `cloud_backup_screen.dart:270`, và `cloud_backup_service.dart:127` (đính kèm tới 300 ký tự thân phản hồi). Có thể chứa chi tiết nội bộ/URL; cắt ngắn và qua bộ che (như `_mask` của Telegram) trước khi hiển thị/ghi log.

### n12. Làm mới token không có khóa; `invalid_grant` không dọn token
- `cloud_backup_service.dart:141–162`: sao lưu thủ công + tự động cùng làm mới ⇒ hai yêu cầu song song (MS/Dropbox có thể xoay refresh token). Dùng `Future` dùng chung (`_refreshing ??= …`). Khi nhận `invalid_grant` nên xóa `refresh_token` để UI hiện "Chưa kết nối" thay vì lỗi lặp.

### n13. Giải mã JSON không bắt lỗi trong thăm dò thiết bị
- `cloud_backup_service.dart:206`: `jsonDecode` ném `FormatException` khi máy chủ trả HTML (proxy/captive portal). Bọc try và coi như lỗi mạng.

### n14. WebDAV: cho phép http thường và đọc cả tệp vào RAM
- `cloud_backup_service.dart:811–821` (Basic auth qua `http://`), `:845` (`readAsBytes`). Cảnh báo/chặn `http://` (trừ mạng LAN), truyền tệp theo luồng.

### n15. Telegram: tệp tải về dở dang không bị xóa
- `cloud_backup_service.dart:1494–1505`: khi lỗi giữa chừng, `dest` còn lại; `performRestore` có thể bị gọi với tệp thiếu? (có kiểm tra kích thước ở 1506–1512, nhưng chỉ khi thành công). Thêm `try { await dest.delete(); } catch (_) {}` trong nhánh `catch`.

### n16. Dọn dẹp đám mây: tệp không có `modified` bị coi là cũ nhất
- `cloud_backup_service.dart:112`: `DateTime(0)` ⇒ nếu một dịch vụ không trả thời gian, bản **mới** có thể bị xóa trước. Fallback: phân tích dấu thời gian trong tên (`yomihub_YYYY-MM-DD_HH_mm_ss…`, cùng regex ở `auto_backup.dart:126`). Ngoài ra lệnh xóa áp dụng cho cả bản của thiết bị khác trong cùng thư mục — nên ghi rõ trong giao diện.

### n17. VPN: bộ đếm `torCrashStrikes` không hết hạn
- `vpn/vpn_service.dart:561–573`: strike 1 được lưu mãi mãi. Nếu sau đó người dùng tắt Tor/đổi cấu hình rồi nhiều ngày sau một lần hệ thống giết app lúc Tor khởi động, strike thành 2 ⇒ Tor bị tắt oan. Nên lưu kèm thời điểm và bỏ qua nếu cũ hơn ~1 giờ/24 giờ, hoặc đặt về 0 trong `setTorEnabled` (dòng 697). Ngoài ra `_put` (610) không `flush`: dòng 563/570 chỉ an toàn nhờ `_armTorGuard` (681) flush sau đó; nếu `startTor` không chạy (Tor đang tắt) giá trị có thể mất khi app bị giết — ghi chú.
```diff
+      final ts = (b.get('torCrashStrikeAt', defaultValue: 0) as int?) ?? 0;
+      final fresh = DateTime.now().millisecondsSinceEpoch - ts < 3600 * 1000;
-      final strikes = (b.get('torCrashStrikes', defaultValue: 0) as int? ?? 0) + 1;
+      final strikes = (fresh ? (b.get('torCrashStrikes', defaultValue: 0) as int? ?? 0) : 0) + 1;
+      await _put('torCrashStrikeAt', DateTime.now().millisecondsSinceEpoch);
```
(Logic hiện tại khác đúng ý: strike 1 → thử lại + WARNING; strike 2 liên tiếp → tắt Tor; `_clearTorGuard`/timer 25 s đặt lại về 0 — đã đọc dòng 553–575, 670–693 và hợp lệ.)

### n18. `migrateUrl`: regex thiếu ranh giới → viết lại nhầm kho khác
- `extensions/builtin_extensions.dart:409`: dấu `.` chưa escape; không có ranh giới ở hai đầu ⇒ khớp `…github.com/kiritokmn1403/Kiritokmn---Extension-Repo-fork` (kho phái sinh) và host kết thúc bằng `github.com` (vd `evilgithub.com`). `:413` `_perTypeIndex` viết lại **mọi** URL có đuôi `/Kiritokmn---Extension-Repo/main/repo/mangayomi/<type>.json` kể cả bản fork của người khác.
```diff
-    r'(raw\.githubusercontent\.com|github\.com)/kiritokmn1403/Kiritokmn---Extension-Repo',
+    r'(?<![\w.-])(raw\.githubusercontent\.com|github\.com)/kiritokmn1403/Kiritokmn---Extension-Repo(?=[/?#]|$)',
 ...
-    r'/Kiritokmn---Extension-Repo/main/repo/mangayomi/(anime|manga|novel)(_index)?\.json$',
+    r'/YomiHub-Project/Kiritokmn---Extension-Repo/main/repo/mangayomi/(anime|manga|novel)(_index)?\.json$',
```
(áp dụng `_perTypeIndex` sau bước đổi chủ sở hữu, nên chỉ kho chính thức bị ảnh hưởng.)

### n19. `migrateRepos` mất cờ `hidden` của bản trùng bị loại
- `builtin_extensions.dart:458–461`: giữ bản đầu, bỏ bản sau; nếu bản đầu `hidden=false`, bản sau `hidden=true` thì mất lựa chọn ẩn. Mức nhỏ; hợp nhất `hidden` (`||`/ưu tiên bản người dùng đã ẩn). Ngoài ra `_migrate065` (`:490`) chỉ chạy cho tiện ích **đã cài** — tiện ích chưa cài cập nhật theo kho nên ổn.

### n20. `splitInput` tách quá tay và nhận mọi scheme
- `repos/repo_importer.dart:43`: tách theo `, ; | · •` làm hỏng URL hợp lệ có dấu `,`/`;`/`|` trong query/đường dẫn. `:55` regex scheme chấp nhận `file://`, `javascript:` (không kèm `//` thì không, nhưng `ftp://`, `file://` có) → đưa vào `resolve`. Không bỏ dấu câu cuối khi dán từ Markdown/chat (`)`, `.`, `>`, `"`).
```diff
-    for (var part in parts) {
+    for (var part in parts) {
+      part = part.replaceAll(RegExp(r'''^[<("'\[]+|[>)"'\].,;]+$'''), '');
+      if (part.isEmpty) continue;
 ...
+      final sch = Uri.tryParse(part)?.scheme.toLowerCase() ?? '';
+      if (sch.isNotEmpty && !const {'http', 'https', 'tachiyomi', 'aniyomi', 'mihon', 'lnreader', 'yomihub'}.contains(sch)) continue;
```
(Danh sách scheme cần khớp `fromDeepLink`; chưa đọc hàm đó.) Cũng `lastFull.lastIndexOf('/')` (dòng 53) sai nếu `lastFull` có query chứa `/`.

### n21. `classify`: một số từ khóa "Quốc gia" còn nằm ở Danh Mục → "Pays d'origine" thành Danh Mục
- `filters/filter_v2_classifier.dart:299` (`'pays', 'origine'`), `:298` (`'origen'`), `:302` (`'страна', 'происхождение'`), `:294/:297/:301` (`国家/地区/país/국가`) nằm trong `FilterV2Section.category`. Do `_matchText` (408–430) chọn từ khóa **dài nhất** (hòa thì theo `_classifyOrder`), tên "Pays d'origine" khớp `origine` (7 ký tự, Danh Mục) thắng `pays` (4, Quốc Gia); "Происхождение" cũng vào Danh Mục. Chuyển các từ này sang `country`:
```diff
   FilterV2Section.country: [
 ...
+    'origine', 'pays d origine', 'país de origem', 'país de origen', 'происхождение', 'страна происхождения', '原産国', '産地', '출신 국가',
   ],
```
và xóa chúng khỏi danh sách `category` (dòng 294, 297–299, 301–302) để tránh trùng lặp chết.

### n22. Suy luận Quốc Gia theo giá trị lựa chọn chưa có
- `filter_v2_classifier.dart:469–489` (`_inferFromSelectValues`) chỉ đoán theo từ khóa của nhãn; bộ lọc tên chung (vd "Origin" hay "Type" với giá trị Japan/Korea/China) không được nhận là Quốc Gia, và các tiện ích đặt tên lạ rơi vào "Khác". Gợi ý: thêm danh sách tên quốc gia (Japan/Nhật Bản, Korea/Hàn Quốc, China/Trung Quốc, Việt Nam, Manga/Manhwa/Manhua (chú ý: đây là *loại*, không phải nước)) và nhận Quốc Gia khi ≥2 giá trị khớp.

### n23. Chú thích lỗi thời "9 ô"
- `filter_v2_classifier.dart:3` ("9 ô thẻ cố định"), `:517` ("9 ô thiết kế"), nay là 10 nhóm chính (+ "Khác"). Chỉ sửa chú thích.

### n24. Lộ tên khóa/nội dung cho hộp tìm ảnh trên màn hình hẹp
- `reader/widgets/image_actions_dialog.dart:~95–120`: thêm nút thứ 4 vào `Row` với `Expanded` + `padding 15` (`_ActionButton`, ~dòng 196): trên màn hình ≤360 dp mỗi nút còn ~60 dp cho icon + nhãn ("Đặt làm bìa", "Chia sẻ", "Lưu", "Tìm ảnh") ⇒ nguy cơ tràn chữ/xuống dòng. Giảm `padding` còn `EdgeInsets.symmetric(horizontal: 6, vertical: 15)` hoặc `FittedBox`/`maxLines: 1` cho nhãn. Ngoài ra `ImageActionsDialog.show` (dòng ~36–50) lấy `imageUrl: data.pageUrl?.url` — URL ảnh có thể chứa token phiên; Lens chỉ nhận URL công khai (đã chặn non-http ở `reverse_image_search.dart:30`), nhưng nên hỏi xác nhận trước khi mở trình duyệt nếu URL có query dài.

### n25. SauceNAO: ảnh lớn và mã trạng thái dương
- `reverse_image_search.dart:68–82`: không thu nhỏ ảnh; trang truyện >15 MB bị từ chối (HTTP 413) → thông báo chung "SauceNAO HTTP 413". Nên nén/resize (≤ ~4 MB, cạnh dài ≤ 2000px) trước khi gửi (cũng giảm dữ liệu gửi đi). `:45` chỉ coi `status < 0` là lỗi; `status > 0` (lỗi phía máy chủ SauceNAO, ví dụ giới hạn tìm kiếm) trả danh sách rỗng "Không có kết quả" gây hiểu nhầm — xử lý `status != 0` hiển thị `header['message']`.

### n26. `openLens` không báo lỗi
- `reverse_image_search.dart:34–38,180`: `launchUrl` có thể trả `false`/ném lỗi (không có trình duyệt) mà UI không phản hồi; `onTap` không `await`. Hiện SnackBar khi thất bại. Mức nhỏ.

### n27. `YomiQuickBackup` chạy song song với sao lưu tự động
- `quick_backup.dart:32` (`_running` chỉ chặn nhấn đúp), không chặn khi `auto_backup.dart:108–116` đang chạy ⇒ hai bản cùng ghi vào `autobackup`, `pruneOldBackups` chạy chồng. Dùng chung một khóa (vd `static bool backupBusy` ở `auto_backup.dart`).

### n28. Nút Sao Lưu: `ValueListenableBuilder` trên `YomiPrefs.changes`
- `quick_backup.dart` (`YomiQuickBackupButton.build`): xây lại mỗi khi bất kỳ khóa YomiPrefs nào đổi. Chi phí nhỏ; nên dùng `ValueListenableBuilder` + `select`/lọc theo khóa `libraryBackupButton` nếu `changes` mang khóa.

### n29. `_fromImage` và `_onCode` đồng thời với camera
- `qr_screen.dart:372` (`onTap: () => _handle(_last!)`) gọi `_handle` không đặt `_handling`, camera vẫn chạy ⇒ có thể bật hộp thoại thứ hai khi quét tiếp. Dùng `_onCode(_last)`.

### n30. VPN deep link / `_vpnType` OpenVPN
- `qr_screen.dart:204–206`: regex `^\s*client\s*$` với `multiLine: true` có thể khớp dòng trống phía trên (vì `\s*` ăn xuống dòng) nhưng vẫn cần `remote `; rủi ro thấp. Giữ nguyên, ghi nhận.

### n31. `_safe` bỏ lỗi im lặng
- `yomi_backup_extras.dart:116` (`catch (_) {}` quanh từng hộp) và `:167` (restore): hộp lỗi bị bỏ qua không log ⇒ người dùng nghĩ đã sao lưu/khôi phục đủ. Ghi `AppLogger` tên hộp lỗi (không ghi nội dung).

### n32. Mutex tải lên + `lastResults` ghi đè
- `cloud_backup_service.dart:1576–1592`: hai lần `uploadInBackground` chồng nhau (sao lưu nhanh + tự động) chạy song song cùng dịch vụ và `lastResults` bị ghi đè lẫn nhau. Dùng hàng đợi (`Future` tuần tự).

### n33. Chuỗi `tr()` chứa chỗ giữ chỗ
- Không phát hiện lỗi i18n; ghi nhận: các chuỗi mới ở `reverse_image_search.dart` và `quick_backup.dart` dùng `tr` đúng; không có bản dịch tiếng Anh được kiểm tra (chưa đọc `yomi_tr.dart`).

---

## Ghi chú phạm vi / giới hạn
- `cloud_backup_service.dart` (1613 dòng) và `vpn_service.dart` (1418 dòng) chỉ đọc kỹ các phần liên quan: Service dòng 1–230, 405–530, 795–880, 1127–1260, 1340–1613 (Google Drive, WebDAV, Telegram, dịch vụ chung); OneDrive/Dropbox/MediaFire/Rclone chỉ rà theo cùng mẫu (chưa đọc từng dòng). `vpn_service.dart` đọc 535–700.
- `library_app_bar.dart` đọc dòng 1–25 và 240–241, 306; không rà toàn bộ 428 dòng.
- Chưa chạy `flutter analyze`/test (quy tắc brief). Các điểm "cần đối chiếu" (n2 phiên bản `file_picker`, V12 nơi gọi `yomiSwitchMap`) chưa xác minh.
- Mọi đề xuất diff là đề xuất — chưa áp dụng vào mã.
