# Từ điển dữ liệu — Việc Gần

Tài liệu này dùng cho tuần 3. Tên bảng/cột dùng tiếng Anh; nội dung người dùng dùng `NVARCHAR` để lưu tiếng Việt. Mọi thời điểm lưu UTC bằng `DATETIME2(0)`.

## Quy ước chung

- Khóa chính: `INT IDENTITY(1,1)`; khóa ngoại cùng kiểu `INT`.
- Trạng thái dùng `NVARCHAR` kèm `CHECK`; không nhận giá trị tùy ý.
- Không bao giờ đưa `jobs.private_address`, token đặt lại hoặc `users.password_hash` vào API công khai.
- Các cột `created_at` mặc định `SYSUTCDATETIME()`; các cập nhật cần ghi `updated_at` tại tầng dịch vụ.

## Bảng chính

| Bảng | Cột quan trọng | Khóa, ràng buộc và mục đích |
|---|---|---|
| `users` | `email`, `password_hash`, `full_name`, `role`, `status` | `email` duy nhất (đã chuẩn hóa ở backend); role `USER`/`ADMIN`; status `ACTIVE`/`LOCKED`. |
| `regions` | `name`, `representative_latitude`, `representative_longitude` | Tên khu vực duy nhất; tọa độ đại diện hợp lệ, không phải vị trí nhà riêng. |
| `categories` | `name`, `description`, `is_active` | Tên duy nhất; danh mục ngừng dùng không được chọn cho tin mới. |
| `jobs` | `owner_id`, `region_id`, `category_id`, `title`, `description`, `start_at`, `end_at`, `reward_vnd`, `status`, `hidden_at` | FK đến chủ tin/khu vực/danh mục; `end_at > start_at`, `reward_vnd > 0`; trạng thái `DRAFT`, `OPEN`, `ASSIGNED`, `IN_PROGRESS`, `AWAITING_CONFIRMATION`, `COMPLETED`, `CANCELED`. |
| `job_addresses` | `job_id`, `private_address`, `latitude`, `longitude` | `job_id` duy nhất; địa chỉ và tọa độ riêng chỉ chủ tin/người được chọn xem. |
| `applications` | `job_id`, `applicant_id`, `message`, `proposed_reward_vnd`, `status` | Một người một đề nghị/tin (`UNIQUE`); trạng thái `PENDING`, `SELECTED`, `REJECTED`, `WITHDRAWN`; filtered unique index bảo đảm một `SELECTED`/tin. |
| `job_status_history` | `job_id`, `actor_id`, `from_status`, `to_status`, `reason` | Nhật ký bất biến cho mọi chuyển trạng thái tin. |
| `job_images` | `job_id`, `file_path`, `mime_type`, `file_size_bytes` | Chỉ lưu đường dẫn tệp đã kiểm tra loại/dung lượng; không lưu ảnh nhị phân trong DB. |
| `favorites` | `user_id`, `job_id` | Cặp người dùng/tin duy nhất. |
| `messages` | `job_id`, `sender_id`, `content` | Chỉ hai thành viên của tin đã giao có quyền đọc/ghi, kiểm tra tại backend/Socket.IO. |
| `reviews` | `job_id`, `reviewer_id`, `reviewee_id`, `rating`, `comment` | Mỗi tin tối đa một đánh giá; điểm từ 1–5. |
| `notifications` | `recipient_id`, `content`, `is_read`, `related_job_id` | Chỉ trả cho `recipient_id`; có thể liên kết tin. |
| `reports` | `reporter_id`, `target_type`, `target_job_id`, `target_user_id`, `reason`, `status` | Một và chỉ một đối tượng (`JOB` hoặc `USER`); status `NEW`, `RESOLVED`, `DISMISSED`. |
| `moderation_logs` | `actor_id`, `target_type`, `target_id`, `action`, `reason` | Nhật ký quản trị bất biến: khóa/mở khóa, ẩn tin, xử lý phản ánh, quản lý danh mục. |
| `password_reset_tokens` | `user_id`, `token_hash`, `expires_at`, `used_at` | Lưu hash, không lưu token thô; token chỉ dùng một lần và có hạn. |

## Quan hệ và chỉ mục bắt buộc

- `users` 1–N `jobs` (chủ tin), `applications`, `messages`, `notifications`, `reports`, `moderation_logs`.
- `jobs` 1–1 `job_addresses`; 1–N `applications`, `job_status_history`, `job_images`, `messages`; 1–0..1 `reviews`.
- Có chỉ mục `jobs(status, region_id)`, `applications(job_id, status)`, `notifications(recipient_id, is_read, created_at)` và các FK thường truy vấn.
- SQL Server dùng `UNIQUE INDEX ... WHERE status = N'SELECTED'` cho quy tắc chỉ một người được chọn.

## Quy tắc toàn vẹn do tầng dịch vụ thực thi

FK/CHECK không thể biểu đạt đầy đủ mọi luồng. Express phải kiểm tra phiên, quyền và trạng thái hiện tại trước khi ghi: chủ tin không tự ứng tuyển; chỉ rút `PENDING`; chỉ sửa/hủy `DRAFT`/`OPEN` theo quy tắc; `SELECTED` chỉ chuyển trong transaction với `UPDLOCK, HOLDLOCK` trên dòng tin. Câu lệnh luôn dùng tham số của `mssql`.
