# B3 – Điều kiện kiểm thử và kết quả còn mở của 0.5.6
Chưa có kiểm thử giao diện B4 trên APK 0.5.6. Các dòng dưới đây là ca cần thực hiện, không phải kết quả đạt. Bằng chứng nhỏ hơn được dẫn ở từng dòng.
| Feature Check | Thao tác và tiêu chí | Tình trạng |
|---|---|---|
|5, 6, 7, 9|Từ Duyệt thêm từng kho trong sheet Extension Repo, cập nhật lại, tải tiện ích và lọc kết quả. Mở ít nhất một nguồn qua từng cầu nối, kể cả Kotatsu.|Đã bổ sung test chuyển URL GitHub sang CDN. Chờ thử kho và bộ lọc thực.|
|12|Bật DNS, AdBlock và từng VPN trong ứng dụng. Với VPN, đối chiếu định tuyến từ một ứng dụng ngoài và sau khi ngắt.|Chờ thiết bị và máy chủ hoạt động.|
|13|Mở chương chữ và chương ảnh Hako, tải chương, đọc offline và cuộn qua hai chương liên tiếp.|B1.8-extensions.txt chỉ xác minh bộ giải mã. TV loại mục này.|
|15|Đang phát video thì về Home, tiếp tục phát trong PiP, quay lại toàn màn hình.|Chờ Android.|
|17|Đổi host một nguồn, mở nội dung đã lưu rồi khôi phục host và kiểm tra lại.|Chờ Android.|
|19|Giải thử thách bằng WebView, tải lại chương trên chính nguồn đó sau chuyển hướng.|B1-cookies-test.txt kiểm tra giữ cookie tiện ích và thay clearance cũ. Chưa có thử nguồn thật.|
|21|Mở ứng dụng hai lần, kiểm tra kho được gợi ý và không gợi ý lại kho đã thêm.|Chờ Android.|
|22|Chọn hai thư mục chứa dữ liệu thử, đọc tệp ở cả hai và khởi động lại.|Chờ Android.|
|25|Liên kết tracker thử, cập nhật tiến độ và xác nhận kết quả qua giao diện ứng dụng.|Chờ tài khoản thử và Android.|
|28|So kích thước từng ABI với 0.5.5. Đo thời gian mở, khung hình chậm và RAM trên cùng thiết bị, cùng dữ liệu.|Chờ bản dựng và đường cơ sở.|
|33,37,38|Hợp nhất hai tiện ích, xem ký hiệu, đổi lựa chọn và hoàn tác trên dữ liệu thử.|Chờ Android.|
|35|Vào Health Connect, kiểm tra khi từ chối quyền và sau khi cấp quyền, đối chiếu dữ liệu thử.|Chờ thiết bị hỗ trợ.|
|42|Thiếu Chat ID, sai Chat ID, đúng đích; tạo, tải lên và khôi phục tệp thử. Không thu hình thông tin đăng nhập.|Chờ Android và bot thử.|
