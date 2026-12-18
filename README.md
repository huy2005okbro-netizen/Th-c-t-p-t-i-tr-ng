# Thực tập tại trường — Việc Gần

Website kết nối người cần hỗ trợ việc nhỏ với người nhận việc trong khu vực. Đây là khung tuần 4: Express, EJS, Bootstrap 5 và các trang giao diện mẫu; chưa có đăng nhập, phân quyền hay thao tác ghi dữ liệu thật.

## Công nghệ

- Node.js, Express.js, EJS, HTML/CSS/JavaScript và Bootstrap 5.
- Microsoft SQL Server, T-SQL và `mssql` (lớp cấu hình connection pool đã có).
- Socket.IO, Leaflet và Chart.js sẽ được bổ sung trong các tuần nghiệp vụ tương ứng.

## Chạy dự án

```powershell
npm install
Copy-Item .env.example .env
npm start
```

Mở `http://localhost:3000`. Dùng `npm run dev` khi phát triển.

## Cấu hình SQL Server

Sao chép `.env.example` thành `.env` và điền thông tin SQL Server của máy. `.env` không được commit. Cấu hình ví dụ dùng `DB_SERVER=localhost`, `DB_INSTANCE=SQLEXPRESS` và database `ViecGanTest`; với SQL Authentication, điền `DB_USER`/`DB_PASSWORD`. Ứng dụng tuần 4 mới chuẩn bị connection pool, chưa đọc/ghi dữ liệu từ database.

Để tạo dữ liệu thử nghiệm SQL Server:

```powershell
sqlcmd -S "TRANHUY\SQLEXPRESS" -E -C -d ViecGanTest -i sql/schema.sql
sqlcmd -S "TRANHUY\SQLEXPRESS" -E -C -d ViecGanTest -i sql/seed.sql
sqlcmd -S "TRANHUY\SQLEXPRESS" -E -C -d ViecGanTest -i sql/verify.sql
```

## Các trang giao diện tuần 4

| Đường dẫn | Mục đích |
|---|---|
| `/` | Trang chủ và việc nổi bật |
| `/jobs` | Danh sách việc, bộ lọc bằng dữ liệu mẫu |
| `/jobs/1` | Chi tiết việc công khai |
| `/register`, `/login` | Biểu mẫu tài khoản mẫu |
| `/jobs/new` | Biểu mẫu đăng việc và kiểm tra phía trình duyệt |
| `/my/jobs`, `/my/applications` | Trang theo vai trò mẫu |
| `/admin`, `/admin/reports` | Giao diện quản trị/phản ánh mẫu |

Các nút thao tác và dữ liệu trên giao diện chỉ minh họa. Kiểm tra quyền, session, CSRF và nghiệp vụ trạng thái sẽ được triển khai ở các tuần sau.
