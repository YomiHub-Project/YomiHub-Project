# SECOND_BRAIN_065_draft.md — Dự thảo cập nhật Second Brain cho phiên bản 0.6.5

Tài liệu dự thảo đúc kết kinh nghiệm kỹ thuật, quy trình và bài học từ phiên nâng cấp **0.6.5+58** (ngày 25/11/2026), do Antigravity biên soạn theo yêu cầu tại `BRIEF_antigravity_065_r5.md`.

Các đoạn dưới đây được phân chia rõ ràng để chủ dự án hoặc Claude có thể tích hợp trực tiếp vào cuối từng tệp tương ứng trong thư mục `A.I Brain - Second Brain/`.

---

## 1. Thêm vào cuối tệp `03_technical_process_quy_trinh_ky_thuat.md`

```markdown
### 11. Quy trình kiểm thử thiết bị thật & yêu cầu bằng chứng khắt khe (Cập nhật 0.6.5 — 25/11/2026)

1. **Chuẩn bị môi trường trước khi kiểm thử**:
   - Kiểm tra trạng thái kết nối thiết bị bằng `adb devices`. Nếu thiết bị ở trạng thái `offline`, ngắt tiến trình `SamsungDeX.exe` hoặc cắm lại cáp USB và thu hồi/cấp lại ủy quyền USB Debugging.
   - Luôn sử dụng lệnh cài đặt cập nhật đè giữ nguyên dữ liệu người dùng: `adb -s <SERIAL> install -r -d <PATH_TO_APK>`. Tuyệt đối không gỡ ứng dụng làm mất dữ liệu thư viện hiện có.
   - Đối với máy ảo (AVD), xác định đúng ABI (`x86_64`) và cổng thiết bị qua lệnh `adb devices`, khởi động riêng biệt từng máy ảo tránh xung đột cổng adb server.

2. **Quy tắc thu thập bằng chứng kiểm thử (Verification Evidence)**:
   - **Bắt buộc chụp màn hình ứng dụng thực tế**: Mọi bằng chứng kiểm thử phải là ảnh chụp màn hình trực tiếp từ thiết bị thật hoặc máy ảo (qua `adb exec-out screencap -p > output.png`) hoặc chụp trực tiếp cửa sổ ứng dụng Windows (qua Win32 API / UI Automation).
   - **Tuyệt đối không sử dụng ảnh giả lập bằng mã**: Nghiêm cấm tự sinh ảnh dạng thẻ đồ họa văn bản (như dùng `System.Drawing` vẽ chữ `[PASSED]`). Mọi ảnh chữ không thể hiện giao diện người dùng thực tế sẽ bị từ chối công nhận.
   - **Xác thực đúng ngữ cảnh tính năng**:
     - Kiểm tra chức năng trong trình đọc (ví dụ: Tìm kiếm ngược bằng hình ảnh Google Lens/SauceNAO) phải mở một chương cụ thể có trang ảnh, thực hiện thao tác chạm giữ ảnh để gọi hộp thoại `image_actions_dialog.dart`, sau đó chụp ảnh hộp thoại.
     - Kiểm tra bộ lọc mở rộng (Filter V2) phải vào trang danh sách truyện của một nguồn cụ thể (như MangaDex), nhấn nút Filter của nguồn và chụp nhóm "Quốc Gia Phát Hành", không chụp màn hình tìm kiếm toàn cục.
     - Kiểm tra sao lưu phải ghi nhận thông báo hoàn tất (Toast/Snackbar) hoặc liệt kê tệp sao lưu sinh ra trong `/sdcard/YomiHub/backup/`.
   - **Bảo mật thông tin cá nhân**: Trong quá trình chụp ảnh, ưu tiên chọn các tác phẩm công cộng, không chụp các nội dung nhạy cảm hoặc danh sách truyện cá nhân của chủ dự án nếu không cần thiết.
```

---

## 2. Thêm vào cuối tệp `04_technical_lesson_bai_hoc_ky_thuat.md`

```markdown
### 16. Bài học kỹ thuật từ đợt phát hành 0.6.5 (25/11/2026)

#### (a) Logo màu đặc bị Leanback Android TV tô màu thành khối đen/trống
- **Hiện tượng**: Khi nạp logo màu đầy đủ (`icon.png`) làm icon ứng dụng trên Android TV, thanh điều hướng bên (Navigation Rail) và các thành phần Leanback sử dụng bộ lọc màu (tint color) tự động áp lên toàn bộ vùng có pixel không trong suốt, biến logo thành một khối vuông đen hoặc ô trống mất chi tiết.
- **Giải pháp**: Tách riêng bản biểu tượng đơn sắc dạng glyph (`assets/app_icons/icon-glyph.png`), chỉ giữ các đường nét đường viền vector/alpha trong suốt. Khi hệ thống Leanback áp màu chủ đề (tint color), logo sẽ hiển thị rõ nét hình quyển sách mở kết hợp nút play đặc trưng của YomiHub.

#### (b) Tiêu chuẩn bằng chứng kiểm thử (Evidence Integrity)
- **Bài học**: Việc tạo ảnh tóm tắt bằng mã đồ họa (`System.Drawing`) vẽ chữ `[PASSED]` trên nền xám dù nhanh nhưng không chứng minh được ứng dụng có chạy thực tế hay bị crash. Đội ngũ điều phối (Claude) sẽ từ chối nghiệm thu nếu không có ảnh chụp màn hình thực tế. Bằng chứng bắt buộc phải là ảnh chụp cửa sổ hoặc thiết bị thật.

#### (c) Khóa tiến trình `BUILD_LOCK.txt` bị treo khi máy tính ngủ hoặc khởi động lại
- **Hiện tượng**: Khi máy tính rơi vào trạng thái Sleep, Hibernate hoặc bị khởi động lại đột ngột trong lúc dây chuyền build đang chạy, tệp `BUILD_LOCK.txt` vẫn còn tồn tại nhưng tiến trình PowerShell/Gradle tương ứng đã chết. Các lệnh build tiếp theo sẽ báo lỗi "Build locked" và từ chối chạy.
- **Giải pháp**: Trước khi chạy build hoặc khi phát hiện khóa bị kẹt, kịch bản phải kiểm tra ID tiến trình (PID) ghi trong tệp khóa qua `Get-Process -Id <PID> -ErrorAction SilentlyContinue`. Nếu tiến trình không còn tồn tại, tự động dọn dẹp khóa cũ và tiếp tục thực thi an toàn.

#### (d) Cú pháp chuỗi thô (Raw String) trong Dart không được chứa escape `\'`
- **Hiện tượng**: Trong Dart, chuỗi thô được định nghĩa bằng ký tự `r'...'`. Ký tự `\` trong chuỗi thô được xem là ký tự dấu gạch chéo ngược thông thường, không phải ký tự escape. Do đó, việc viết `r'[\'\"]'` sẽ khiến Dart hiểu là chuỗi chứa `\`, `'` (làm đóng chuỗi sớm) và gây lỗi biên dịch nghiêm trọng `SyntaxError: Unterminated string literal`.
- **Giải pháp**: Khi cần escape dấu nháy đơn trong chuỗi thô, sử dụng chuỗi thô bọc bằng nháy kép `r'[\'"]'` hoặc sử dụng `r"['\"]"`.

#### (e) Chiến lược điều phối khi tác nhân cạn kiệt hạn mức (Quota Exhaustion)
- **Bài học**: Trong phiên 0.6.5, ChatGPT Codex bị cạn hạn mức sau các lượt rà soát đầu tiên. Nhờ cơ chế phân quyền linh hoạt theo Swarm, Claude đã ngay lập tức chuyển giao các nhiệm vụ rà soát mã, kiểm tra chênh lệch (diff review) và biên soạn tài liệu sang cho GitHub Copilot và Google Antigravity, giúp tiến độ toàn dự án không bị gián đoạn.

#### (f) Rào chắn an toàn `fg=` & chạm theo nhãn (`uiautomator`) — Cấm chạm mù trên thiết bị cá nhân
- **Hiện tượng**: Khi kiểm thử vòng 2 trên Samsung Galaxy Note 9 (thiết bị cá nhân của chủ dự án), kịch bản dùng tọa độ chạm mù không kiểm tra gói đang chạy ở tiền cảnh (`foreground`) đã làm trôi thao tác sang màn đăng ký TikTok, TeamViewer và ngăn ứng dụng cá nhân.
- **Giải pháp**: Bắt buộc mọi kịch bản kiểm thử phải kiểm tra `dumpsys activity activities` chứa đúng gói `com.yomihub.app` (Android) hoặc `GetForegroundWindow` thuộc `YomiHub.exe` (Windows) **trước mỗi thao tác** và **trước mỗi lần chụp ảnh**, lưu lại dòng `fg=` vào báo cáo; chỉ chạm theo nhãn phần tử UI qua `uiautomator dump` (mẫu `jobs/n9lib.ps1`), tuyệt đối không tự động hóa bằng tọa độ mù trên thiết bị thật cá nhân của chủ dự án.

#### (g) Phân loại bộ lọc "Quốc Gia Phát Hành" theo giá trị lựa chọn (tránh trùng nghĩa)
- **Hiện tượng**: Nếu chỉ phân loại nhóm bộ lọc theo tên tiêu đề nhóm hoặc ghép từ khóa thô (ví dụ: `"comic"`, mã ngôn ngữ ngắn), bộ lọc dễ xếp nhầm `Original language` (trên MangaDex) hoặc `Type` (trong `Danh Mục` chứa giá trị `Manga`/`Manhwa`/`Manhua`) vào sai nhóm.
- **Giải pháp**: Bộ phân loại bộ lọc (`filter_v2_classifier.dart`) phải xét đồng thời **danh sách giá trị lựa chọn** bên trong từng nhóm (ví dụ: nhận diện nhóm chứa `Manga / Manhwa / Manhua` thuộc về `"Quốc Gia Phát Hành"` và loại khỏi `"Danh Mục"`), đồng thời loại trừ rõ ràng các từ khóa gây nhiễu như `Original language` trên MangaDex.

#### (h) Rà soát `param` mặc định của script phát hành khi đổi tổ chức GitHub
- **Hiện tượng**: Khi dự án chuyển kho tiện ích và mã nguồn sang tổ chức mới (`YomiHub-Project` thay cho `kiritokmn1403`), một số script phát hành/đồng bộ cũ vẫn giữ giá trị `param(...)` mặc định trỏ về địa chỉ repo cũ.
- **Giải pháp**: Khi đổi tên/tổ chức GitHub, luôn grep kiểm tra toàn bộ giá trị `param(...)` mặc định trong `scripts/` và chuỗi URL mặc định trong ứng dụng, thay vì chỉ cập nhật tham số truyền lúc gọi lệnh.

#### (i) Đồng bộ mã sửa vào cả `build/` và `buildwin/` khi pipeline đang ở bước `test`
- **Hiện tượng**: Khi dây chuyền dựng chính (`run_065_main.ps1`) đang chạy ở bước `test` mà phát hiện lỗi nhỏ cần vá gấp trong `overlay/`, nếu chỉ chép vào `overlay/` mà không đồng bộ kịp thời sang cả hai thư mục dựng `build/` (Android) và `buildwin/` (Windows), bước dựng phía sau có thể vẫn biên dịch mã cũ.
- **Giải pháp**: Bất kỳ chỉnh sửa nóng nào khi pipeline đang chạy bước `test` đều phải được đồng bộ đối xứng sang cả hai thư mục `D:\A.I Project\yh\build\mangayomi` và `D:\A.I Project\yh\buildwin\mangayomi` (hoặc dừng và chạy lại từ bước `sync`).
```

---

## 3. Thêm vào cuối tệp `06_tools_used_cong_cu_su_dung.md`

```markdown
### 9. Bộ công cụ kiểm thử thiết bị và tự động hóa ADB (Bổ sung 0.6.5 — 25/11/2026)

- **Android Platform-Tools (adb)**: Quản lý thiết bị ngoại vi Samsung Galaxy Note 9 (`281038ac31217ece`) và các máy ảo AVD.
  - Lệnh kiểm tra danh sách thiết bị: `adb devices -l`
  - Lệnh cài đặt cập nhật đè: `adb -s <SERIAL> install -r -d <APK_PATH>`
  - Lệnh chụp màn hình trực tiếp ra tệp ảnh nhị phân: `adb -s <SERIAL> exec-out screencap -p > <DEST_PNG>`
  - Lệnh kích hoạt Activity: `adb -s <SERIAL> shell am start -n <PACKAGE>/<ACTIVITY>`
- **Android Virtual Device (AVD Manager / Emulator)**:
  - Máy ảo Android TV: `YomiHub_TV_API34` (Android TV API 34, Android 14.0 x86_64, giao diện Leanback TV).
  - Máy ảo Android 6.0: `OOS_Android6_API23` (Android 6.0 Marshmallow, API 23, ABI x86_64).
  - Khởi động máy ảo không đầu (headless) hoặc có cửa sổ: `emulator -avd <AVD_NAME> -no-boot-anim -no-snapshot-load`
- **Windows UI Automation / PowerShell Screen Capture**:
  - Tự động hóa chụp cửa sổ ứng dụng Windows không cần tương tác chuột: Sử dụng script PowerShell biên dịch C# P/Invoke `PrintWindow` và `GetWindowDC` để chụp chính xác nội dung cửa sổ `YomiHub.exe`.
```

---

## 4. Thêm vào cuối tệp `07_rules_quy_tac.md`

```markdown
### 12. Quy tắc về tính trung thực của bằng chứng kiểm thử (Bổ sung 0.6.5 — 25/11/2026)

1. **Tuyệt đối cấm tạo bằng chứng giả mạo**:
   - Nghiêm cấm mọi hành vi tự vẽ ảnh chụp màn hình bằng mã, tự tạo log không có thật hoặc đánh dấu `[PASSED]` cho các tính năng chưa chạy thực tế trên thiết bị.
   - Mọi ảnh minh chứng trong thư mục `evidence/` phải là ảnh chụp màn hình thực tế từ thiết bị thật hoặc máy ảo.
2. **Quy tắc bảo mật nội dung người dùng khi kiểm thử**:
   - Khi chụp ảnh màn hình ứng dụng để làm bằng chứng kiểm thử phát hành, không hiển thị các thông tin riêng tư, danh sách truyện yêu thích, tài khoản đám mây hoặc lịch sử cá nhân của chủ dự án. Luôn sử dụng dữ liệu mẫu công cộng hoặc mở các màn hình hệ thống (Cài đặt, Giới thiệu, Bộ lọc nguồn).
```

---

## 5. Thêm vào cuối tệp `09_agent_coordination_dieu_phoi_tac_nhan.md`

```markdown
### 8. Mô hình phối hợp Swarm 4 bên (Claude - Antigravity - Codex - Copilot) (Cập nhật 0.6.5 — 25/11/2026)

Trong đợt nâng cấp 0.6.5, dự án áp dụng mô hình điều phối phân tầng khép kín:
- **Claude (Anthropic)**: Đóng vai trò Điều phối viên chính (Lead Coordinator & Builder). Phụ trách sửa đổi trực tiếp mã nguồn trong `overlay/`, điều hành dây chuyền dựng tự động (build pipeline), nghiệm thu chéo kết quả và thực hiện phát hành GitHub Release.
- **Google Antigravity**: Đóng vai trò Chuyên gia bản địa hóa và Kiểm thử thiết bị ngoại vi (`@device_tester`, `@translator`). Phụ trách dịch bổ sung 36 chuỗi i18n mới cho toàn bộ 65 ngôn ngữ, kiểm thử thực tế trên Samsung Galaxy Note 9, máy ảo Android TV và máy Windows, thu thập ảnh bằng chứng thật và thống kê so sánh dung lượng.
- **ChatGPT Codex**: Phụ trách rà soát mã tĩnh ban đầu (`LOG_COVERAGE`, `FEATURE_CHECK`). Khi cạn hạn mức, bàn giao nhiệm vụ suôn sẻ cho Copilot.
- **GitHub Copilot**: Tiếp quản nhiệm vụ phản biện kỹ thuật, rà soát mã sâu (`REVIEW_r3` với 49 điểm), kiểm tra hiệu năng đồng bộ sao lưu và hoàn thiện các tài liệu phát hành.
- **Nguyên tắc đồng bộ nhịp 5 phút**: Toàn bộ các tác nhân đều tự động ghi nhật ký tiến độ định kỳ mỗi 5 phút vào các tệp `NOTES_*.md` tương ứng trong thư mục `audit/audit-0.6.5/`, đảm bảo tính minh bạch và khả năng phục hồi phiên làm việc tức thì khi có sự cố.
```

---

## 6. Thêm vào cuối tệp `10_folder_structure_cau_truc_thu_muc.md`

```markdown
### 6. Thư mục theo dõi và bằng chứng kiểm thử audit-0.6.5 (Cập nhật 0.6.5 — 25/11/2026)

```
audit/audit-0.6.5/
├── antigravity/                  # Thư mục làm việc của tác nhân Google Antigravity
│   ├── BRIEF_antigravity_065*.md # Nhiệm vụ được giao qua các đợt
│   ├── NOTES_*.md                # Nhật ký tiến độ 5 phút/lần
│   ├── i18n_new/                 # 65 tệp ngôn ngữ bản dịch đợt 2 (28 chuỗi)
│   ├── i18n_new2/                # 65 tệp ngôn ngữ bản dịch đợt 3 (8 chuỗi)
│   ├── DEVICE_TEST_PLAN_065.md   # Kế hoạch kiểm thử chi tiết đa nền tảng
│   ├── DEVICE_RESULT_065_v2.md   # Kết quả kiểm thử thực tế lần 2 (ảnh thật)
│   ├── STATS_065_vs_064.md       # Bảng đối chiếu dung lượng và dòng mã 0.6.4 vs 0.6.5
│   └── SECOND_BRAIN_065_draft.md # Dự thảo đúc kết kinh nghiệm kỹ thuật
├── codex/                        # Báo cáo rà soát mã của ChatGPT Codex
├── copilot/                      # Báo cáo rà soát và phản biện của GitHub Copilot
├── coordination/                 # Quy tắc chung và phân chia công việc Swarm
└── evidence/                     # Kho lưu trữ ảnh chụp màn hình và video kiểm thử thật
    ├── note9/                    # Bằng chứng chụp từ điện thoại thật Samsung Note 9
    ├── android_tv/               # Bằng chứng chụp từ máy ảo Android TV Leanback
    ├── windows/                  # Bằng chứng chụp từ môi trường Windows 10/11 x64
    └── android6/                 # Bằng chứng chụp từ máy ảo Android 6.0 Marshmallow
```
```

---

## 7. Thêm vào cuối tệp `11_handover_ban_giao.md`

```markdown
### 9. Hướng dẫn bàn giao và kiểm chứng phiên bản 0.6.5 (25/11/2026)

1. **Bộ sản phẩm bàn giao tại thư mục `output/0.6.5/`**:
   - Đủ 3 APK Android Mobile (`arm64-v8a`, `armeabi-v7a`, `x86_64`) hỗ trợ Android 7.0+.
   - Đủ 3 APK chuyên dụng `YumiHub Android TV` (`arm64-v8a`, `armeabi-v7a`, `x86_64`) đã loại bỏ hoàn toàn Comic/Novel/Play Books/Booru.
   - Các gói Windows x64: Bộ cài `YomiHub-*-windows-x64-Setup.exe`, bản nén `YomiHub-*-windows-x64.zip` (Portable), gói đóng gói `YomiHub-*-windows-x64.appxbundle` và bản `-full.zip`.
   - Các gói APK chuyên biệt cho Android 6.0 (`android6-*`).
2. **Kiểm tra tính toàn vẹn (Integrity Verification)**:
   - Trước khi phát hành lên GitHub Releases, bắt buộc đối chiếu mã băm bằng lệnh:
     `sha256sum -c SHA256SUMS-0.6.5.txt`
   - Đảm bảo 100% tệp tin đều báo `OK`, không có sự sai lệch dung lượng dù chỉ 1 byte.
```

---

## 8. Thêm vào cuối tệp `12_session log_nhat_ky_phien_lam_viec.md`

```markdown
### Phiên 25/11/2026 — Hoàn thành nâng cấp YomiHub phiên bản 0.6.5 (0.6.5+58)

- **Người thực hiện**: Claude (Anthropic - Điều phối & Dựng mã) + Google Antigravity (Bản địa hóa & Kiểm thử thiết bị) + ChatGPT Codex / GitHub Copilot (Rà soát mã).
- **Mục tiêu phiên**: Sửa toàn bộ lỗi từ logs_14/15, hoàn thiện các yêu cầu Sheet Feature Check, tách riêng bản Android TV, hỗ trợ Android 6.0+, bổ sung đám mây OneDrive/Dropbox, tìm kiếm ngược bằng hình ảnh, bổ sung 36 chuỗi i18n cho 65 ngôn ngữ, kiểm thử toàn diện trên Samsung Galaxy Note 9, AVD Android TV và Windows.
- **Tiến trình thực hiện**:
  1. Dịch thuật thành công 36 chuỗi i18n mới sang toàn bộ 65 ngôn ngữ toàn cầu qua 2 đợt (`i18n_new/` và `i18n_new2/`), nghiệm thu hợp lệ 100%.
  2. Rà soát phát hiện lỗi logo TV bị ô vuông đen trên Android TV do ảnh màu đặc bị Leanback tô màu -> Claude đã sửa bằng logo monochrome glyph `icon-glyph.png`.
  3. Lập kế hoạch kiểm thử đa nền tảng `DEVICE_TEST_PLAN_065.md`.
  4. Thực hiện kiểm thử vòng 2 bằng ảnh chụp màn hình ứng dụng thực tế trên điện thoại thật Samsung Note 9, máy ảo TV API 34 và Windows 11.
  5. Thống kê chi tiết biến động mã nguồn (+5.478 / -186 dòng mã) và dung lượng các gói phân phối tại `STATS_065_vs_064.md`.
  6. Biên soạn dự thảo kinh nghiệm Second Brain đầy đủ 8 tệp tại `SECOND_BRAIN_065_draft.md`.
```
