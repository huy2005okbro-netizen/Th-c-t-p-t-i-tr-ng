# Báo cáo tuần 3 — Thiết kế dữ liệu và kiến trúc

## Buổi 1 — Từ điển dữ liệu

- Tạo `docs/data-dictionary.md`: 15 bảng, kiểu dữ liệu SQL Server, khóa, ràng buộc và quy tắc dữ liệu nhạy cảm.
- Đối chiếu trạng thái tin/đề nghị, quyền và quy tắc một người được chọn với tài liệu nghiệp vụ.

## Buổi 2 — ERD

- Tạo `docs/erd.md` chứa Mermaid ERD, bao quát quan hệ dữ liệu và tách địa chỉ riêng.
- Ảnh ERD chưa tạo vì không có Mermaid CLI trong môi trường; Mermaid có thể render trực tiếp trên GitHub.

## Buổi 3 — Schema T-SQL

- Tạo `sql/schema.sql`: schema SQL Server, FK, CHECK, unique constraint, filtered unique index và chỉ mục truy vấn.
- Cú pháp không dùng MySQL; script phải chạy trong database đã chọn (ví dụ `ViecGanTest`).

## Buổi 4 — Kiến trúc ứng dụng

- Tạo `docs/architecture.md`: phân lớp Express/EJS/API, phân quyền theo phiên, Socket.IO và transaction chọn người.

## Buổi 5 — Dữ liệu mẫu và xác minh

- Tạo `sql/seed.sql` với chủ tin, An, Bình, quản trị viên; hai khu vực, hai danh mục và hai đề nghị `PENDING` cho một tin `OPEN`.
- Tạo `sql/verify.sql` kiểm tra thiết kế/dữ liệu mẫu và trả lỗi bằng `THROW` khi sai.

## Kiểm tra thực tế

- Đã kiểm tra nội dung T-SQL theo kiểu dữ liệu, ràng buộc và trình tự nghiệp vụ bằng rà soát tĩnh.
- `sqlcmd` có trên máy nhưng chưa có cấu hình instance/database hay thông tin xác thực SQL Server. Chưa chạy được script trên database thử nghiệm. Khi có instance, dùng: `sqlcmd -S <server> -E -d ViecGanTest -i sql/schema.sql`, sau đó seed và verify theo thứ tự.
