/* Run after schema.sql. Development-only fictional data; bcrypt hashes are placeholders. */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

INSERT INTO dbo.users (email, password_hash, full_name, role, status) VALUES
    (N'chu-tin@example.test', N'$2b$12$development.placeholder.hash.only.not.for-login', N'Chủ tin', N'USER', N'ACTIVE'),
    (N'an@example.test', N'$2b$12$development.placeholder.hash.only.not-for-login', N'An', N'USER', N'ACTIVE'),
    (N'binh@example.test', N'$2b$12$development.placeholder.hash.only.notforlogin', N'Bình', N'USER', N'ACTIVE'),
    (N'admin@example.test', N'$2b$12$development.placeholder.hash.only.notforlogin', N'Quản trị viên', N'ADMIN', N'ACTIVE');

INSERT INTO dbo.regions (name, representative_latitude, representative_longitude) VALUES
    (N'Khu vực A', 21.028511, 105.804817),
    (N'Khu vực B', 21.035000, 105.820000);

INSERT INTO dbo.categories (name, description, is_active) VALUES
    (N'Bê chuyển đồ', N'Hỗ trợ bê, chuyển đồ nhẹ.', 1),
    (N'Dọn dẹp', N'Hỗ trợ dọn dẹp nhà cửa.', 1);

DECLARE @owner_id INT = (SELECT user_id FROM dbo.users WHERE email = N'chu-tin@example.test');
DECLARE @an_id INT = (SELECT user_id FROM dbo.users WHERE email = N'an@example.test');
DECLARE @binh_id INT = (SELECT user_id FROM dbo.users WHERE email = N'binh@example.test');
DECLARE @region_a_id INT = (SELECT region_id FROM dbo.regions WHERE name = N'Khu vực A');
DECLARE @moving_category_id INT = (SELECT category_id FROM dbo.categories WHERE name = N'Bê chuyển đồ');

INSERT INTO dbo.jobs (owner_id, region_id, category_id, title, description, start_at, end_at, reward_vnd, status)
VALUES (@owner_id, @region_a_id, @moving_category_id, N'Bê 4 thùng đồ nhẹ', N'Cần hỗ trợ bê 4 thùng đồ nhẹ trong 1 giờ.', '2027-01-10T08:00:00', '2027-01-10T09:00:00', 100000, N'OPEN');

DECLARE @job_id INT = SCOPE_IDENTITY();
INSERT INTO dbo.job_addresses (job_id, private_address, latitude, longitude)
VALUES (@job_id, N'Địa chỉ giả: số 1, khu vực A', 21.028700, 105.804900);
INSERT INTO dbo.job_status_history (job_id, actor_id, from_status, to_status, reason)
VALUES (@job_id, @owner_id, N'DRAFT', N'OPEN', N'Dữ liệu mẫu tuần 3');
INSERT INTO dbo.applications (job_id, applicant_id, message, proposed_reward_vnd, status) VALUES
    (@job_id, @an_id, N'Tôi có thể hỗ trợ đúng giờ.', NULL, N'PENDING'),
    (@job_id, @binh_id, N'Tôi sẵn sàng nhận việc.', NULL, N'PENDING');
INSERT INTO dbo.notifications (recipient_id, related_job_id, content)
VALUES (@owner_id, @job_id, N'Tin mẫu đã sẵn sàng nhận đề nghị.');

COMMIT TRANSACTION;
