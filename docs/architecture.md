# Kiến trúc tuần 3 — Việc Gần

## Phân lớp

```text
Browser (Bootstrap 5 + JavaScript)
  ├─ GET pages ───────────────> Express routes → EJS views
  ├─ /api JSON ───────────────> API routes → middleware → controllers → services → repositories
  └─ Socket.IO ───────────────> session middleware → chat authorization → message service
                                                               ↓
                                             mssql connection pool → SQL Server (T-SQL)
```

- `routes/`: điều phối URL; trang EJS dùng GET, API ở `/api` trả JSON.
- `middleware/`: nạp phiên, xác thực đăng nhập, kiểm tra `ADMIN`, CSRF cho thao tác đổi dữ liệu, và xử lý lỗi.
- `controllers/`: nhận/kiểm tra request, trả HTTP `400/401/403/404/409` đúng ngữ cảnh.
- `services/`: quy tắc nghiệp vụ, đặc biệt luồng trạng thái và transaction chọn người.
- `repositories/`: T-SQL có tham số qua `mssql`; không nhận chuỗi SQL hay tên cột từ trình duyệt.
- `views/`: EJS chỉ render dữ liệu đã được lọc quyền; không chứa địa chỉ riêng trong dữ liệu công khai.

## Xác thực, phân quyền và dữ liệu nhạy cảm

`express-session` là nguồn nhận diện tài khoản. Backend lấy `user_id` từ phiên, đọc lại trạng thái tài khoản và quan hệ dữ liệu; không dùng `user_id`/`role` client gửi. Mật khẩu băm bằng bcrypt. `.env` chỉ chứa cấu hình SQL Server/phiên và bị Git bỏ qua; `.env.example` chỉ dùng giá trị mẫu.

| Năng lực | Kiểm tra phía máy chủ |
|---|---|
| Khách | Chỉ xem tin `OPEN`, chưa ẩn, cùng dữ liệu khu vực công khai. |
| Người dùng | Có phiên `ACTIVE`; chỉ sửa hồ sơ mình, đề nghị/tin của mình. |
| Chủ tin | `jobs.owner_id = session.user_id`; kiểm tra trạng thái trước sửa, hủy, chọn, xác nhận. |
| Người được giao | `applications.status = SELECTED` của chính mình; mới xem địa chỉ/chat và cập nhật tiến độ. |
| Admin | `users.role = ADMIN`; lý do bắt buộc khi xử lý, ghi `moderation_logs`. |

Socket.IO phải chia sẻ middleware phiên và kiểm tra lại thành viên phòng theo `job_id` trước `join` hoặc gửi tin. Leaflet chỉ nhận tọa độ đại diện `regions`; Chart.js lấy tổng hợp có kiểm tra `ADMIN` từ API.

## API và transaction trọng yếu

- REST tập trung dưới `/api` theo bảng đường dẫn trong tài liệu nghiệp vụ.
- Mỗi request ghi dữ liệu dùng CSRF (với cookie phiên), validate input và T-SQL tham số.
- Chọn người: bắt đầu transaction; chọn dòng `jobs` bằng `WITH (UPDLOCK, HOLDLOCK)`; kiểm tra chủ tin/tin `OPEN`/đề nghị `PENDING`; cập nhật một `SELECTED`, các `PENDING` còn lại thành `REJECTED`, tin thành `ASSIGNED`, thêm `job_status_history`; commit hoặc rollback.
- Mọi thời gian lưu UTC, response không công khai bỏ `private_address`, tọa độ nhà và nội dung chỉ dành cho thành viên.
