# Báo cáo tuần 4 — Khung ứng dụng và giao diện mẫu

## Buổi 1 — Khung Express/EJS

- Tạo `package.json`, `app.js`, `config/database.js` và cấu trúc `routes`, `views`, `public`, `data`.
- Cài `express`, `ejs`, `dotenv`, `mssql`; cấu hình pool SQL Server theo `.env` nhưng chưa tự kết nối/ghi dữ liệu khi khởi động.
- Cập nhật `.env.example`, `.gitignore` hiện có vẫn loại trừ `.env`, và README.
- Kiểm tra: Node tải được `app.js`; SQL Server `ViecGanTest` truy cập được bằng Windows Authentication.

## Buổi 2 — Trang công khai

- Dựng trang chủ, danh sách việc và bộ lọc EJS với Bootstrap 5; tách header/footer/job card thành partials.
- Dữ liệu hiển thị là mẫu ở `data/mock-data.js`. Bộ lọc chạy ở route Express trên mảng mẫu, chưa truy vấn SQL Server.

## Buổi 3 — Biểu mẫu

- Dựng đăng ký, đăng nhập, đăng việc và chi tiết việc.
- JavaScript kiểm tra trường bắt buộc, email, thù lao dương và giờ kết thúc sau giờ bắt đầu.
- Chưa có endpoint POST, bcrypt, session, CSRF, xác thực hay lưu dữ liệu; các phần này thuộc tuần 5–7.

## Buổi 4 — Trang theo vai trò

- Dựng Tin của tôi, Đề nghị của tôi, tổng quan quản trị và quản lý phản ánh bằng dữ liệu mẫu.
- Chỉ ẩn/hiện UI minh họa. Không coi đây là phân quyền thật; backend phải kiểm tra phiên, role và quan hệ dữ liệu ở tuần sau.

## Buổi 5 — Kiểm tra

Đã chạy ứng dụng cục bộ và kiểm tra HTTP thực tế: `/`, `/jobs`, `/jobs/1`, `/register`, `/login`, `/jobs/new`, `/my/jobs`, `/my/applications`, `/admin`, `/admin/reports`, `/health` đều trả `200`; `/jobs/999` trả `404` như mong đợi.

Đã chạy `npm ls --depth=0` để xác nhận các dependency. Chưa kiểm tra trực quan ở viewport 390 px và 1366 px, vì phiên làm việc không có công cụ trình duyệt/screenshot phù hợp. CSS có breakpoint cho màn hình nhỏ nhưng vẫn cần kiểm tra thủ công bằng DevTools trước khi nộp.

## Chạy lại

```powershell
npm install
Copy-Item .env.example .env
npm start
```
