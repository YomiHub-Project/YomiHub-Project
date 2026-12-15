# AAR yh23 (Android 6 / build23) – cách dựng lại (Claude, 15/12/2026 19:45)
Bị xoá ở đợt dọn 15/12 14:38 (quy tắc dọn "tệp nhị phân trong audit cũ"); dựng lại từ bản gốc trong bộ đệm Gradle:
- Gốc: `D:\A.I Project\yh\gradle-home\caches\modules-2\files-2.1\com.wireguard.android\tunnel\1.0.20260102\…\tunnel-1.0.20260102.aar`, `…\info.guardianproject\tor-android\0.4.9.13\…\tor-android-0.4.9.13.aar` (cả hai `minSdkVersion="24"`).
- `wg/tunnel-1.0.20260102-yh23.aar`: `AndroidManifest.xml` minSdk 24→23; trong `classes.jar` 2 lớp `com/wireguard/android/backend/GoBackend.class`, `GoBackend$VpnService.class` đổi chuỗi constant pool `java/util/concurrent/CompletableFuture` → `com/kodjodevf/mangayomi/YhA6Future` (`python3 scripts/build/a6_cp_remap.py remap <in> <out> java/util/concurrent/CompletableFuture com/kodjodevf/mangayomi/YhA6Future`; kiểm `javap -v -c`; phương thức dùng: `<init>()V`, `get(JTimeUnit)Object`, `isDone()Z`, `complete(Object)Z`, `newIncompleteFuture()` – đều có trong `wg/YhA6Future.kt`). Các lớp config dùng Optional/stream được core library desugaring của build23 xử lý.
- `tor/tor-android-0.4.9.13-yh23.aar`: chỉ đổi minSdk 24→23.

| Tệp | Kích thước | SHA-256 |
|---|---|---|
| wg/tunnel-1.0.20260102-yh23.aar | 5928525 | 9b47587ae644f5ecdeb488ddd626d7eb16a421391af5df5a3a3d8afc54905ac5 |
| tor/tor-android-0.4.9.13-yh23.aar | 13289763 | 4dcb6e9ea55f970cd7fea079864ae86021f3e7764efefa941ac136b4a749c094 |

**KHÔNG xoá thư mục này** (đầu vào dựng APK Android 6) – xem A.I Brain 07.
