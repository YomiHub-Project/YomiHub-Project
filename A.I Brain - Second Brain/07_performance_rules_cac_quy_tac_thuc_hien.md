# Các quy tắc thực hiện (bắt buộc)

## Mã & dữ liệu
1. Chỉ sửa trong `overlay/`; đồng bộ sang bản dựng bằng script, không sửa bản sao rồi bỏ quên overlay.
2. Giữ dữ liệu người dùng và bản gốc: không thao tác phá hủy thư viện thật; kiểm thử sao lưu/hợp nhất bằng dữ liệu tạm hoặc đổi tên thư mục dữ liệu.
3. Không chạy script dọn/mirror trước khi kiểm tra phạm vi xóa/ghi đè. Thư mục cần xóa thì chuyển vào `_to_delete/`.
4. Sau khi tác nhân bị ngắt giữa chừng: chạy analyze + test các tệp đã đổi trước khi dựng.
5. Mỗi khẳng định tính năng (README, trang chủ, mô tả cửa hàng) phải kiểm bằng grep mã (`overlay/lib`, Kotlin) trước khi đăng.

## Bảo mật
6. Không ghi mật khẩu, token, Client Secret, keystore (`yomihub-release.jks`, `keystore-password.txt`), tài khoản trong sheet Excel vào ghi chú, log chia sẻ, Second Brain hay GitHub. `secrets/`, `logs/`, `*.log`, `output/`, `evidence/` đã bị `.gitignore`.
7. Không nhập mật khẩu/mã xác minh, không giải CAPTCHA/Cloudflare thay chủ dự án; không tự tạo tài khoản – chủ dự án tự đăng ký/đăng nhập.
8. Không bổ sung liên kết công cụ tấn công (hack Wi-Fi, WPS, AMSI bypass…) vào "Dự án GitHub đã sử dụng".

## Phát hành & công khai
9. Đăng công khai (GitHub Release, push repo tiện ích, gửi duyệt APKPure, bật Pages) cần chủ dự án xác nhận rõ trong lượt chat; chủ dự án đã cho phép tự push tiến độ (commit có chọn lọc) lên GitHub.
10. Ảnh công khai không chứa bìa 18+ hoặc nội dung có bản quyền.
11. Xếp hạng nội dung trung thực (YomiHub: Mature 17+ vì người dùng có thể thêm nguồn 18+; `showNSFW` mặc định tắt).

## Ghi chép & báo cáo
12. Đọc toàn bộ Second Brain (00–13) + `AGENTS.md` + `TECHNICAL_UPDATE_NOTES.md` trước khi làm.
13. Sau mỗi bước ghi tiến độ; sau mỗi đợt cập nhật ghi chú kỹ thuật (không xóa lịch sử thất bại) và Second Brain đúng tệp.
14. Không chấp nhận "ĐẠT" khi chưa có bằng chứng thật (xem 05).
15. Báo cáo chủ dự án bằng tiếng Việt, mỗi bước 1 câu; nói rõ việc chủ dự án cần tự làm.
16. Tắt lịch hẹn/tiến trình nền khi xong việc (lịch nhắc, autosave, theo dõi của Antigravity).
17. Cuối mỗi phiên: thêm mục vào nhật ký phiên (12) và làm bước bàn giao (11).
18. **Tự lưu tiến độ 3 phút/lần** (yêu cầu chủ dự án 19/11/2026 11:34, thay mức 5 phút đặt lúc 09:24): `scripts/autosave/autosave_progress_<ver>.ps1` chạy nền từ đầu đến khi xong đợt; dừng bằng `jobs/STOP_AUTOSAVE_<ver>`.
19. Tác nhân (Antigravity/Claude) KHÔNG được liệt kê/tìm đệ quy cả `D:\A.I Project`, `D:\yh`, `src/`: 19/11 ba lệnh `ls -R`/`Get-ChildItem -Recurse` của Antigravity làm nghẽn ổ đĩa 1,5 giờ. Khi máy chậm: liệt kê cmd/PowerShell nền (Win32_Process + CommandLine) và dừng tiến trình thừa trước khi kết luận.
20. **Tự lưu tiến độ (0.6.1)**: 19/11 17:18 chủ dự án đặt 5 phút/lần, 20:08 đổi lại **3 phút/lần** – `scripts/autosave/autosave_progress_061.ps1`, dừng bằng `jobs/STOP_AUTOSAVE_061`. Mỗi lần chủ dự án đổi nhịp: sửa `Start-Sleep`, dừng tiến trình cũ (Win32_Process theo CommandLine) rồi chạy lại.
21. **Mã phát hành = mã đã dựng**: sửa phát sinh SAU bước sync của dây chuyền mà không dựng lại → cất vào `audit/audit-<ver>/pending_<ver+1>/`, trả `overlay/` về bản trong thư mục dựng (so `cmp`) để mã đẩy lên GitHub khớp tệp cài.

## Website (chủ dự án 20/11/2026)
22. Website gồm đúng 4 trang **Trang Chủ · Tải Về · Hướng Dẫn · Chính Sách** với cùng menu mấu đánh dấu trang, chuyển trang liền mạch; thiết kế lấy **logo ứng dụng** (`icon-512.png` = icon launcher thật) và **banner ứng dụng** (`assets/logo/tv_banner.png`, gradient #5a2cb6 → #2371e1 → #00bda6) làm nền tảng.
23. Link bản cài CHỈ nằm ở trang Tải Về; Trang Chủ chỉ có nút dẫn sang `download.html`.
24. `privacy.html` giữ nguyên URL (Google OAuth); đổi giao diện phải giữ nguyên văn mọi đoạn chính sách (kiểm bằng so sánh văn bản).
25. Không tải tài nguyên từ máy chủ ngoài trên website (phông tự lưu trữ; ngoại lệ duy nhất: script đọc API GitHub Releases).
26. Mã SHA-256, dung lượng, tên menu trên website phải lấy từ tệp thật/mã nguồn, không chép từ bản mẫu của tác nhân (Antigravity từng điền SHA giả trong nhóm mẫu).
27. Website **song ngữ Việt / Anh** (chủ dự án 20/11/2026 20:50): mỗi trang VI ở gốc `docs/` có bản EN cùng tên trong `docs/en/` (dùng `../assets/`). Sửa nội dung một bản thì sửa luôn bản kia; giữ nguyên mọi `id` (mục lục, `#anchor` khi chuyển ngôn ngữ) và 18 link `data-pat` ở cả hai trang Tải Về.
28. Nút **VI | EN** (`.lang-switch` trong `.top-actions`, trước `.btn-top`) + 3 thẻ `hreflang` (vi, en, x-default → bản VI) + `og:locale` trên cả 8 trang. Không tự chuyển trang theo ngôn ngữ trình duyệt – chỉ dải gợi ý; lựa chọn nhớ ở `localStorage['yh-lang']`. Chuỗi do JS hiển thị nằm trong từ điển `I18N {vi,en}` của `site.js` – không viết cứng chuỗi tiếng Việt ngoài từ điển.
29. Bản EN dùng đúng nhãn tiếng Anh của app (`overlay/assets/yomihub_i18n/en.json`, `overlay/lib/l10n/app_en.arb`); đầu cột CSV Tủ Sách (`Tên bộ,Tập,…`) giữ tiếng Việt vì app đọc đúng chuỗi đó. Bảng thuật ngữ: `audit/audit-0.6.3/web/antigravity_i18n_p2/GLOSSARY_en.md`. Nút trên thanh trên cùng phải vừa 390px (EN: "Download latest", "Source on GitHub").

30. **Tự lưu phiên 5 phút/lần cho mọi tác nhân** (chủ dự án 21/11/2026 19:33): ngoài commit + push phần Claude, chụp NOTES/REVIEW/BRIEF của Antigravity/Codex + PROGRESS vào `audit/audit-<ver>/backup/autosave/<giờ>/` và lưu `git diff` chưa commit của repo tiện ích (`autosave_progress_064b.ps1`). Không đưa `audit/` lên GitHub.
31. **Không sửa `docs/` trước khi phát hành** khi autosave đang đẩy `docs/` – soạn ở `audit/audit-<ver>/release/docs_<ver>/` rồi chép lúc phát hành.

## Bổ sung 25/11/2026 (0.6.5)
32. **Không tác nhân nào chạy kịch bản tự động trên thiết bị cá nhân** của chủ dự án nếu chưa có rào chắn kiểm ứng dụng đang ở trước; vi phạm → `STOP_DEVICE.txt`, kết quả = không hợp lệ.
33. **ĐẠT chỉ khi Claude đã xem bằng chứng** (ảnh thật, đúng màn, đúng bản dựng – thời gian tệp sau mốc dựng).
34. Lịch kiểm tra do chủ dự án đặt được ưu tiên; nếu giờ đặt đã qua (ví dụ "10:15" lúc 11:06) hiểu là giờ gần nhất phía sau (11:15) và nói rõ.

## Bổ sung 26/11/2026 (chủ dự án, 08:15) – BẮT BUỘC
- **Mọi gói cài đặt đều phải tích hợp sẵn M-Extension-Server và ApkBridge** – người dùng không phải tải, cài hay cấu hình thêm gì để chạy tiện ích APK:
  - Android 7.0+, Android 6, Android TV: M-Extension-Server nhúng trong app (nạp lớp Dalvik trực tiếp) + máy chủ ApkBridge tích hợp (cho máy khác trong mạng dùng chung).
  - Windows (Setup.exe, `.zip`, `.appxbundle`): `yomihub_bin\mes` có sẵn `MExtensionServer-*.jar` + JRE (`javaw.exe`), tự khởi động khi mở tiện ích APK; ApkBridge (điện thoại chạy YomiHub/ApkBridge trong mạng) dùng làm dự phòng cho tiện ích cần Android.
  - Trước khi phát hành: bước verify phải chặn gói thiếu MES; kiểm thật bằng cách chạy java của gói với đúng tham số app và gọi `/capabilities` (phải có `mangayomiMihonBridge`). Không phát hành gói Windows nào không kèm MES (bài học hotfix 0.6.6+60).
- **Website (từ 0.6.7, 26/11/2026):** website chính thức nằm ở repo `YomiHub-Project/Yomi-Website` (GitHub Pages `https://yomihub-project.github.io/Yomi-Website/`); `docs/` của repo chính chỉ còn trang tự chuyển hướng (riêng `docs/privacy.html` + `docs/en/privacy.html` giữ nguyên văn + URL cho Google OAuth). Bản sao WordPress.com `https://yomihubproject.wordpress.com/` (gói Free) phải giữ **đúng giao diện GitHub**: sửa HTML/CSS trong Yomi-Website trước → chạy `python3 tools/wp_inline.py . wp-export` → đưa `wp-export/*.html` lên trang WordPress tương ứng (template `template-blank`). Không đưa tên kho cũ "Kiritokmn Extension Repo" lên bất kỳ website nào.
- **Dừng phiên = dừng TẤT CẢ tác vụ nền liên quan (Kiệt yêu cầu 06/12/2026 15:30):** khi chủ dự án bảo dừng phiên, tác nhân phải tắt hết, không để lại gì chạy ngầm:
  1. Tự lưu: tạo `jobs/STOP_AUTOSAVE_<ver>` (và kiểm tiến trình `autosave_progress_*.ps1` đã thoát).
  2. Tác vụ Windows `\YomiHub runners` (ensure_runners mỗi 10 phút) → `Disable-ScheduledTask`; bật lại khi phiên sau cần (`Enable-ScheduledTask`).
  3. 2 runner job: tạo `jobs/STOP` và `jobs/STOP_FAST` (runner thoát sau job đang chạy); đóng cửa sổ cmd của runner.
  4. `adb kill-server`, `sdb kill-server`, tắt AVD (`emulator`/`qemu`), Gradle/Kotlin daemon (`gradlew --stop` hoặc dừng java GradleDaemon), `javaw` MES thử nghiệm, cửa sổ Setup.exe đã mở.
  5. Lịch hẹn của Claude (scheduled tasks / send_later) → xoá hết; Antigravity: dừng swarm/cron đang chạy.
  6. Ghi vào nhật ký phiên (12) những gì đã tắt; phiên sau đọc mục này để bật lại runner + tác vụ Windows trước khi làm.

## Bổ sung 10/12/2026 (chủ dự án, 21:15) – BẮT BUỘC: tự lưu 5 phút phải kiểm "có thật sự làm việc không"
- Mỗi chu kỳ tự lưu 5 phút (`scripts/autosave/autosave_progress_<ver>.ps1`, hàm `WatchdogCycle`) phải kiểm tra **tiến trình làm việc có thật sự chạy**, không chỉ commit:
  - **Dựng/job:** khi có `run_0xx_main.ps1`/`build_0xx*.ps1` đang chạy hoặc job trong `jobs/pending`, `jobs/pending_fast` → so log (`audit/audit-<ver>/release/main_build_<ver>.log`, `logs/b0*.txt`, `jobs/done/*.log`) và tổng CPU (java, gradle, dart, gen_snapshot, cargo, rustc, msbuild, clang, node…) với chu kỳ trước.
  - **Đứng yên ≥ 2 chu kỳ (10 phút)** – log không đổi VÀ CPU tăng < 5 s → ghi `STALL` vào `logs/watchdog_<ver>.txt` và tạo `jobs/ALERT_STALL_<ver>.txt` (tên việc, số phút, CPU).
  - **Tác nhân (Antigravity…):** BRIEF lượt mới nhất chưa đủ `DONE_<ver>_rN_<nhóm>.txt` mà 30 phút không ghi tệp nào trong thư mục tác nhân → `AGENT_IDLE`.
  - **Runner:** `jobs/runner_alive.txt` cũ hơn 2 phút → `RUNNER_STALE`.
  - Mỗi chu kỳ ghi 1 dòng `OK …`/`STALL …` vào `logs/watchdog_<ver>.txt`. Watchdog **chỉ báo, không tự giết tiến trình**.
- Claude/tác nhân điều phối: **mỗi lần báo cáo phải đọc `jobs/ALERT_STALL_<ver>.txt` và dòng cuối `logs/watchdog_<ver>.txt`**; có STALL thì xử lý ngay (kiểm CPU từng tiến trình, log; treo thật thì dừng cây tiến trình + daemon Gradle/Kotlin, nhả `BUILD_LOCK`, chạy lại từ bước hỏng với `-RunSteps`), xoá ALERT, báo chủ dự án.
- Không chờ chủ dự án hỏi mới kiểm: một bước dựng quá thời gian thường lệ (apk ~20–25 phút, tv ~25 phút) thì tự đo CPU.
- Áp dụng cho mọi phiên sau, cả Antigravity (khi tự lưu phiên phải tự kiểm swarm/subagent của mình còn chạy).
## Bổ sung 15/12/2026 (chủ dự án, 14:27) – BẮT BUỘC: dọn bản cũ NGAY sau khi phát hành
- Sau khi Release mới đã kiểm đủ (post_release: số asset + kích thước + `releases/latest` + digest khớp), **xoá hẳn luôn bản cũ, không để chờ trong `_to_delete/`** ("Xoá bản cũ luôn đi chứ chờ cái gì nữa, giữ mấy file quan trọng thôi"). Xin quyền xoá bằng `device_request_delete_permission` một lần cho 2 thư mục gốc (`D:\A.I Project\A.I Project - YomiHub Project`, `D:\A.I Project\yh`).
- **Xoá:** `output/<bản cũ>/` + bộ cài bản cũ ở `output/`; `D:\yh\symbols_*` / `symbols_tv_*` cũ hơn bản trước đó; `D:\yh\qa*` (thư mục kiểm Windows cũ); `_to_delete*`; tệp nhị phân lớn trong `audit/audit-<cũ>/` (`.apk`, `.so`, `.aar`, `.tar`, APK kiểm Note 9 tạm) – **TRỪ đầu vào dựng: `audit/audit-0.5.8/android6/**` (jnilibs23, embedding, `wg/*.aar`, `tor/*.aar`, `tls/`) và `audit/audit-0.5.6/coordination/`** (15/12 19:21: đợt dọn 14:38 xoá các tệp này → bước a6build 0.7.3.1 hỏng).
- **Giữ (quan trọng):** bản vừa phát hành (`output/<mới>/`); `symbols_<bản trước>` + `symbols_tv_<bản trước>` (giải mã stack trace log người dùng còn chạy bản trước) và của bản mới; mọi tệp ghi chú/bằng chứng (`.md`, `.txt`, `.json`, `.patch`, `.ps1`, ảnh/video kiểm thử) trong `audit/`; tệp `.backup` (dữ liệu người dùng); `tests/<ver>/`; `secrets/`, keystore; thư mục dựng `D:\yh\build*`, `pub-cache`, `tools`.

## Bổ sung 15/12/2026 19:38 (chủ dự án) – BẮT BUỘC: chỉ xoá tệp đã có trên GitHub
- "Khi xoá file nào đi, phải chắc chắn đã tải file đó lên GitHub thì mới được xoá."
- Trước MỌI lần xoá (kể cả dọn bản cũ ở mục trên, `_to_delete/`, thư mục kiểm): với từng tệp phải có bằng chứng tệp đó đã nằm trên GitHub – (a) tệp được git theo dõi và commit chứa nó đã push (`git ls-files` + `git rev-list --left-right --count HEAD...origin/main` = `0 0`), hoặc (b) là asset của một GitHub Release đã kiểm (tên + kích thước/digest khớp). Lưu danh sách đối chiếu vào nhật ký phiên.
- Tệp bị `.gitignore` (ví dụ cả `audit/`) và không có trong Release thì **chưa lên GitHub → KHÔNG xoá**; muốn xoá thì phải đưa lên GitHub trước (commit `-f` nếu không chứa bí mật, hoặc đính vào Release), hoặc hỏi chủ dự án. Không bao giờ đưa bí mật (`secrets/`, keystore, mật khẩu, tài khoản trong sheet) lên GitHub – các tệp đó không xoá.

- Cách làm đã dùng (15/12 23:21): nén thư mục → Release lưu trữ riêng (pre-release, `make_latest=false`, ví dụ `archive-20261215`) → đối chiếu kích thước + digest SHA-256 từng tệp (`scripts/release/archive_upload_0731.ps1`) → kiểm lại độc lập qua API → xoá đúng danh sách đã khớp. Trước khi tải: rà bí mật (client secret `GOCSPX-`, token, mật khẩu) và giấy phép (không phân phối lại system image/SDK của Google) – có thì KHÔNG tải và KHÔNG xoá, báo chủ dự án.

## Bổ sung 28/12/2026 (yêu cầu của chủ dự án, áp dụng cho mọi bản sau)
- **Tiện ích không cài đặt được cũng phải ghi lỗi vào Nhật ký ứng dụng.** Chỉ hiện thông báo nổi là chưa đủ.
  - Thêm đường cài mới (bộ chạy mới, cài từ tệp, kho mới) thì phải gọi `YomiExtInstallLog` khi thất bại, kèm test.
  - Ghi ở **mỗi** lần người dùng bấm, không dùng `logOnce`. `logOnce` chỉ dành cho việc chạy nền lặp lại.
  - Không ghi tài khoản, token trong địa chỉ kho: dùng `sanitizeRepoUrl`.

## Bổ sung 02/01/2027 (chủ dự án) – BẮT BUỘC: thử không có tiếng
- **(Chủ dự án, 02/01/2027) Khi thử trên Note 9 hoặc máy tính: chỉ thử khi đã tắt âm thanh, hoặc đặt âm lượng ở mức thấp nhất.** Áp dụng cho mọi tác nhân (Claude, Antigravity, Copilot).
  - Trước khi mở ứng dụng: điện thoại và máy ảo `adb shell media volume --stream 3 --set 0`, đọc lại bằng `--get` để chắc là 0; máy tính tắt tiếng Windows, `ffplay`/`mpv` thêm `-an` hoặc `--mute=yes`.
  - Kiểm lại âm lượng sau khi khởi động lại máy hoặc đổi thiết bị phát.
  - Cần biết phim có tiếng hay không: xem rãnh âm thanh trong nhật ký trình phát hoặc `ffprobe`, không nghe bằng loa.
  - Ghi lại mức âm lượng ban đầu, thử xong thì trả về như cũ.
- **(Chủ dự án, 02/01/2027 19:37) Nguồn 18+: bắt buộc tắt hẳn âm lượng khi thử trên điện thoại và máy tính**, không dùng mức nhỏ nhất (kể cả nấc 1 hay 2 của Note 9). Kiểm lại mức 0 sau khi mở phim; không xác nhận được thì không phát. Âm thanh xác định bằng số liệu, không nghe và không ghi lại: `ffprobe` (rãnh tiếng, số kênh, ngôn ngữ), `ffmpeg -af volumedetect` ở 10, 50, 90% độ dài (im lặng khi đỉnh dưới -60 dB), tệp đã tải đo như vậy; trong ứng dụng xem `dumpsys media.audio_flinger` hoặc nhật ký mpv.
