# Quy tắc văn phòng: tài liệu, sheet, báo cáo

Cách viết, đặt tên và lưu giấy tờ của dự án. Quy tắc bắt buộc về mã, bảo mật, phát hành và xoá tệp nằm ở **07**; nếu hai tệp khác nhau thì theo 07. Chủ dự án chưa mô tả riêng nội dung của tệp này, nên lần viết đầu (23/12/2026) gom các quy ước đang dùng thật.

## 1. Báo cáo cho chủ dự án
- Viết tiếng Việt, câu ngắn, kết quả trước. Giờ theo Việt Nam (UTC+7).
- Nói rõ: đã xong gì, chưa kiểm gì, chủ dự án cần tự làm gì.
- Số đo phải kèm mốc so sánh và số lần đo. Đo 1 lần thì ghi là đo 1 lần.
- Không viết "đã sửa" khi mới chỉ đọc mã. Ghi đúng mức: *đọc mã*, *test tự động đạt*, *đã thử trên thiết bị nào*.
- Yêu cầu lớn: gửi bản tóm tắt để chủ dự án duyệt trước khi làm. Đã duyệt thì không hỏi lại việc nằm trong bản đó.

## 2. Ghi vào tệp nào
| Nội dung | Tệp |
|---|---|
| Diễn biến kỹ thuật của một bản, kể cả lần hỏng | `TECHNICAL_UPDATE_NOTES.md` |
| Bài học dùng lại được cho bản sau | Đúng chủ đề trong `A.I Brain - Second Brain/` |
| Tiến độ đang làm | `audit/audit-<ver>/coordination/PROGRESS_*.md` |
| Nhật ký phiên, bàn giao | 12 và 11 |
| Thay đổi cho người dùng | Changelog của Release và README |

Không chép một nội dung ra nhiều tệp: ghi một nơi, nơi khác trỏ tới. Không xoá lịch sử thất bại; sửa thông tin sai thì ghi ngày sửa.

## 3. Đặt tên
- Thư mục theo bản: `audit/audit-<ver>/`, `tests/<ver>/`, `output/<ver>/`.
- Script theo bản dùng số viết liền: `release_074.ps1`, `release_0731.ps1`. Khi nhân script từ bản cũ, soát lại mọi số phiên bản, số build và **tag mốc so sánh** ghi cứng bên trong.
- Ảnh, video có thư viện cá nhân, bìa 18+ hoặc email: tên bắt đầu bằng `PRIVATE_`, không bao giờ đưa lên GitHub.
- Tên tệp bàn giao cho người dùng: `YomiHub-<ver>-<nền tảng>-<kiến trúc>.<đuôi>`.

## 4. Google Sheet và tệp Office
- Sheet của chủ dự án là đầu vào: chỉ đọc, trừ khi được yêu cầu sửa.
- Nội dung sheet "Project YomiHub" ở tệp 19. Không ghi liên kết của sheet vào kho công khai, vì ai có liên kết cũng mở được và trong đó có tài khoản.
- Có trang chỉ có hình: đọc ô sẽ thấy trống, phải tải tệp `.xlsx` rồi lấy hình ra xem.
- Đọc **mọi** tab và mọi dòng rồi mới tóm tắt; ghi lại số dòng để đối chiếu cuối bản.
- Có sheet chứa tài khoản: không chép thông tin đăng nhập ra ghi chú, chat, log hay GitHub.
- **Tệp Ngữ cảnh của dự án phải có bản sao trên GitHub** (chủ dự án yêu cầu 01/01/2027). Nơi để: kho riêng tư `YomiHub-Project/YomiHub-Private-Test-Evidence`, thư mục `project-context/`, vì trong đó có nhật ký điện thoại thật và tệp của dự án khác. Không đưa vào kho công khai. **Không đẩy Google Sheet lên bất kỳ kho nào**, kể cả kho riêng tư và bản xuất `.xlsx` (chủ dự án yêu cầu 01/01/2027).
  - Khi nào làm: đầu mỗi bản mới, và khi chủ dự án thêm hoặc đổi tệp Ngữ cảnh.
  - Cách làm: liệt kê thư mục Drive (có nhiều trang, phải đi hết), tải tệp (bỏ mọi sheet), quét rồi bỏ tên và mật khẩu tài khoản, so số tệp, sau đó mới đẩy. Script nằm ở `project-context/cong-cu/`.
  - Tài khoản thử không chỉ có trong sheet: lần đầu còn thấy trong 2 tệp Word và 1 nhật ký. Phải quét mọi tệp.
- Mỗi dòng yêu cầu kết thúc bằng một trạng thái: Đã có, Một phần (thiếu gì), Giới hạn (vì sao). Trạng thái phải kèm tệp mã hoặc bằng chứng kiểm thử.

## 5. Tệp trên máy
- PowerShell 5 cần tệp UTF-8 **có BOM** nếu script có tiếng Việt. Bản vá `git` cần kết thúc dòng LF, áp với `core.autocrlf=false`.
- Không để `.ps1`, `.bat`, ảnh ở thư mục gốc.
- Xoá tệp: theo 07, chỉ xoá khi đã đối chiếu được trên GitHub.
