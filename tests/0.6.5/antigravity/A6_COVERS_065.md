# Báo cáo kiểm tra ảnh bìa & TLS trên AVD Android 6.0 (OOS_Android6_API23) — YomiHub 0.6.5

- **Thời điểm thực hiện**: `25/11/2026 09:55 – 10:06` (giờ hệ thống).
- **Thiết bị / bản dựng**: `emulator-5554` (`OOS_Android6_API23`, Android 6.0 API 23 `x86_64`), gói `com.yomihub.app` bản `YomiHub-0.6.5-android6-x86_64.apk` (đã cài ở Đợt 7). **Không chạm Note 9 (`281038ac31217ece`).**
- **Biện pháp tiết kiệm RAM**: Đã tắt AVD sau khi hoàn tất (`adb -s emulator-5554 emu kill` lúc `10:06`, `adb devices` chỉ còn máy thật ở trạng thái không đụng tới).

---

## 1. Kết quả kiểm tra tải ảnh bìa (chờ 60 giây mỗi nguồn)

| Nguồn kiểm tra | Thời gian chờ | Tiền cảnh (`fg=`) | Kết quả hiển thị thực tế | Ảnh bằng chứng |
|---|---|---|---|---|
| **ComicK (Kotatsu)** | 60 giây | `mResumedActivity: ActivityRecord{e20d7ab u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t63}` | **Tải đủ 4/4 ảnh bìa sắc nét** (*Online Game: Divine Knight...*, *Currently Filming*, *Invincible Mumu*, *Global Job Change...*). Không còn ô giữ chỗ trống. | `audit\audit-0.6.5\evidence\android6_v3\a6_05_covers_comick.png` |
| **MangaDex (Kotatsu)** | 60 giây | `mResumedActivity: ActivityRecord{e20d7ab u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t63}` | **Không tải được danh sách truyện** (màn hình báo lỗi `Error: Lỗi phản hồi từ nguồn Kotatsu: HTTP 500: {"error":"Handshake failed"} at call (<eval>:38:22)`), kèm 2 nút *Làm mới* / *Webview*. | `audit\audit-0.6.5\evidence\android6_v3\a6_05_covers_mangadex.png` |
| **MangaDex** *(Kiritokmn 0.0.9 — đối chứng)* | 60 giây | `mResumedActivity: ActivityRecord{e20d7ab u0 com.yomihub.app/com.kodjodevf.mangayomi.MainActivity t63}` | **Không tải được danh sách truyện** (màn hình báo lỗi `Error: HTTP 0 https://mangadex.org/ at check (<eval>:46:6896)`), kèm 2 nút *Làm mới* / *Webview*. | `audit\audit-0.6.5\evidence\android6_v3\a6_05_covers_mangadex_dart.png` |

---

## 2. Trích đoạn `logcat` thực tế liên quan TLS / CA / ảnh (≤ 40 dòng)

Thu được trên `emulator-5554` khi khởi động YomiHub và mở ComicK (`task-2036` / `task-2042`):

```text
11-25 09:55:58.466  3005  3005 I YomiA6Tls: TMPDIR = /data/user/0/com.yomihub.app/cache
11-25 09:55:58.548  3005  3005 I YomiA6Tls: Android 23: thêm 121 CA gốc đóng gói vào kho tin cậy Java
11-25 09:55:58.788  3005  3005 I flutter : [YomiA6Tls] Dart: them 121 CA goc dong goi (SDK < 24)
11-25 09:55:58.795  3005  3005 W linker  : /data/app/com.yomihub.app-1/lib/x86_64/libsubsampling_scale_image_view.so: unused DT entry: type 0x1d arg 0xac
11-25 09:55:58.795  3005  3005 I flutter : [YomiA6Native] thu muc lib = /data/app/com.yomihub.app-1/lib/x86_64; da nap truoc: libqjs.so, libsubsampling_scale_image_view.so
11-25 09:55:58.951  3005  3005 I flutter : IsarCore using libmdbx: v0.13.8-temp-upstream-fix
11-25 09:56:25.049  3005  3197 I WebViewFactory: Loading com.android.webview version 44.0.2403.119 (code 246011960)
11-25 09:56:25.159  3005  3197 W System  : ClassLoader referenced unknown path: /system/app/webview/lib/x86_64
11-25 09:57:31.825  1925  2313 W Conscrypt: Could not set socket write timeout: java.net.SocketException: Socket closed
```

*(Lưu ý: dòng `Conscrypt` từ PID `1925` là `PrebuiltGmsCore` hệ thống, không phải tiến trình `3005` của YomiHub; không thấy ngoại lệ `CERT_AUTHORITY_INVALID` hay lỗi handshake của `YomiA6Tls` khi ComicK tải 4 ảnh bìa).*

---

## 3. Phân tích nguyên nhân & Kết luận kỹ thuật

1. **Bìa ComicK trên Android 6.0 hoạt động bình thường, KHÔNG lỗi SSL/TLS**:
   - Vá TLS cho Android 6 (`YomiA6Tls`) đã thực thi đúng trên cả tầng Java lẫn Dart (`121 CA gốc đóng gói` được nạp khi `SDK < 24`).
   - Khi chờ đủ 60 giây trên máy ảo dùng phần mềm SwiftShader, cả 4/4 bìa ComicK hiển thị đầy đủ (`a6_05_covers_comick.png`). Việc ảnh `a6_03` ở Đợt 7 chưa hiện bìa chỉ vì thời điểm chụp quá sớm (~vài giây sau khi mở nguồn, ảnh bìa chưa kịp tải/giải mã xong).

2. **Tại sao cả hai nguồn `MangaDex` và `MangaDex (Kotatsu)` đều lỗi `Handshake failed` / `HTTP 0 https://mangadex.org/`?**
   - Kiểm tra đối chứng trực tiếp từ chính máy chủ **Windows host** (cùng mạng ISP, không qua Android 6) bằng `curl.exe -vI` cho thấy:
     - `nslookup mangadex.org` $\rightarrow$ `45.129.229.1`, `45.129.229.2`.
     - `https://api.mangadex.org/ping` và `https://uploads.mangadex.org/` (cùng IP `45.129.229.2`) bắt tay TLS thành công ngay (`HTTP/1.1 405 Method Not Allowed`).
     - Riêng `https://mangadex.org/` (cùng IP `45.129.229.2`, chỉ khác tên miền SNI) bị ngắt kết nối ngay trong pha TLS handshake **ngay trên Windows 11**: `curl: (35) schannel: failed to receive handshake, SSL/TLS connection failed`.
   - **Kết luận nguyên nhân gốc**: Đây là **chặn SNI ở tầng mạng/ISP đối với tên miền `mangadex.org`**, không phải lỗi thiếu chứng chỉ ISRG/Let's Encrypt của Android 6.0 hay lỗi đóng gói của YomiHub `android6-x86_64`. Tuy nhiên:
     - Tiện ích `MangaDex` gốc và `MangaDex (Kotatsu)` đều gửi yêu cầu tới `https://mangadex.org/` nên bị ngắt ngay bước handshake nếu mạng hiện tại không dùng DNS/VPN/proxy vượt SNI.
     - Ngoài ra, lưu ý phụ từ logcat: Android WebView hệ thống trên AVD Android 6 (`version 44.0.2403.119`) rất cũ — nếu nguồn cần mở `Webview` xác thực Cloudflare hoặc trang web dùng TLS 1.3 / JS hiện đại, WebView v44 trên Android 6 sẽ gặp giới hạn hệ điều hành.
