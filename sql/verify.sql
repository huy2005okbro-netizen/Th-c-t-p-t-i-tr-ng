/* Run after schema.sql and seed.sql. Throws if the week-3 baseline is invalid. */
SET NOCOUNT ON;

IF (SELECT COUNT(*) FROM dbo.users WHERE email LIKE N'%@example.test') <> 4
    THROW 51000, N'Expected exactly four fictional accounts.', 1;
IF (SELECT COUNT(*) FROM dbo.regions) <> 2
    THROW 51001, N'Expected exactly two regions.', 1;
IF (SELECT COUNT(*) FROM dbo.categories) <> 2
    THROW 51002, N'Expected exactly two categories.', 1;
IF NOT EXISTS (SELECT 1 FROM dbo.jobs WHERE title = N'Bê 4 thùng đồ nhẹ' AND reward_vnd = 100000 AND status = N'OPEN')
    THROW 51003, N'Expected the open moving job.', 1;
IF (SELECT COUNT(*) FROM dbo.applications a JOIN dbo.jobs j ON j.job_id = a.job_id WHERE j.title = N'Bê 4 thùng đồ nhẹ' AND a.status = N'PENDING') <> 2
    THROW 51004, N'Expected An and Binh to have pending applications.', 1;
IF EXISTS (SELECT 1 FROM dbo.applications WHERE status = N'SELECTED')
    THROW 51005, N'No applicant may be selected in seed data.', 1;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.applications') AND name = N'UX_applications_one_selected_per_job' AND has_filter = 1)
    THROW 51006, N'Missing filtered unique index for selected application.', 1;

SELECT N'Verification passed' AS result,
       (SELECT COUNT(*) FROM dbo.users) AS user_count,
       (SELECT COUNT(*) FROM dbo.jobs) AS job_count,
       (SELECT COUNT(*) FROM dbo.applications) AS application_count;
