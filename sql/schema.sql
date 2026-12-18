/* Việc Gần — SQL Server schema (run inside an empty development database). */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

CREATE TABLE dbo.users (
    user_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_users PRIMARY KEY,
    email NVARCHAR(254) NOT NULL,
    password_hash NVARCHAR(255) NOT NULL,
    full_name NVARCHAR(120) NOT NULL,
    phone NVARCHAR(30) NULL,
    skill_summary NVARCHAR(1000) NULL,
    role NVARCHAR(10) NOT NULL CONSTRAINT DF_users_role DEFAULT N'USER',
    status NVARCHAR(10) NOT NULL CONSTRAINT DF_users_status DEFAULT N'ACTIVE',
    locked_reason NVARCHAR(500) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_users_created_at DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT DF_users_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_users_email UNIQUE (email),
    CONSTRAINT CK_users_role CHECK (role IN (N'USER', N'ADMIN')),
    CONSTRAINT CK_users_status CHECK (status IN (N'ACTIVE', N'LOCKED'))
);

CREATE TABLE dbo.regions (
    region_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_regions PRIMARY KEY,
    name NVARCHAR(120) NOT NULL,
    representative_latitude DECIMAL(9,6) NOT NULL,
    representative_longitude DECIMAL(9,6) NOT NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_regions_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_regions_name UNIQUE (name),
    CONSTRAINT CK_regions_latitude CHECK (representative_latitude BETWEEN -90 AND 90),
    CONSTRAINT CK_regions_longitude CHECK (representative_longitude BETWEEN -180 AND 180)
);

CREATE TABLE dbo.categories (
    category_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_categories PRIMARY KEY,
    name NVARCHAR(120) NOT NULL,
    description NVARCHAR(500) NULL,
    is_active BIT NOT NULL CONSTRAINT DF_categories_is_active DEFAULT 1,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_categories_created_at DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT DF_categories_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_categories_name UNIQUE (name)
);

CREATE TABLE dbo.jobs (
    job_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_jobs PRIMARY KEY,
    owner_id INT NOT NULL,
    region_id INT NOT NULL,
    category_id INT NOT NULL,
    title NVARCHAR(200) NOT NULL,
    description NVARCHAR(MAX) NOT NULL,
    start_at DATETIME2(0) NOT NULL,
    end_at DATETIME2(0) NOT NULL,
    reward_vnd DECIMAL(12,0) NOT NULL,
    status NVARCHAR(30) NOT NULL CONSTRAINT DF_jobs_status DEFAULT N'DRAFT',
    assigned_at DATETIME2(0) NULL,
    started_at DATETIME2(0) NULL,
    reported_done_at DATETIME2(0) NULL,
    completed_at DATETIME2(0) NULL,
    canceled_at DATETIME2(0) NULL,
    hidden_at DATETIME2(0) NULL,
    hidden_by_user_id INT NULL,
    hidden_reason NVARCHAR(500) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_jobs_created_at DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT DF_jobs_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_jobs_owner FOREIGN KEY (owner_id) REFERENCES dbo.users(user_id),
    CONSTRAINT FK_jobs_region FOREIGN KEY (region_id) REFERENCES dbo.regions(region_id),
    CONSTRAINT FK_jobs_category FOREIGN KEY (category_id) REFERENCES dbo.categories(category_id),
    CONSTRAINT FK_jobs_hidden_by FOREIGN KEY (hidden_by_user_id) REFERENCES dbo.users(user_id),
    CONSTRAINT CK_jobs_time CHECK (end_at > start_at),
    CONSTRAINT CK_jobs_reward CHECK (reward_vnd > 0),
    CONSTRAINT CK_jobs_status CHECK (status IN (N'DRAFT', N'OPEN', N'ASSIGNED', N'IN_PROGRESS', N'AWAITING_CONFIRMATION', N'COMPLETED', N'CANCELED'))
);
CREATE INDEX IX_jobs_status_region ON dbo.jobs(status, region_id) INCLUDE (category_id, start_at, reward_vnd, hidden_at);

CREATE TABLE dbo.job_addresses (
    job_address_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_job_addresses PRIMARY KEY,
    job_id INT NOT NULL,
    private_address NVARCHAR(500) NOT NULL,
    latitude DECIMAL(9,6) NULL,
    longitude DECIMAL(9,6) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_job_addresses_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_job_addresses_job UNIQUE (job_id),
    CONSTRAINT FK_job_addresses_job FOREIGN KEY (job_id) REFERENCES dbo.jobs(job_id) ON DELETE CASCADE,
    CONSTRAINT CK_job_addresses_latitude CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CONSTRAINT CK_job_addresses_longitude CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180)
);

CREATE TABLE dbo.applications (
    application_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_applications PRIMARY KEY,
    job_id INT NOT NULL,
    applicant_id INT NOT NULL,
    message NVARCHAR(1000) NULL,
    proposed_reward_vnd DECIMAL(12,0) NULL,
    status NVARCHAR(10) NOT NULL CONSTRAINT DF_applications_status DEFAULT N'PENDING',
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_applications_created_at DEFAULT SYSUTCDATETIME(),
    updated_at DATETIME2(0) NOT NULL CONSTRAINT DF_applications_updated_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_applications_job_applicant UNIQUE (job_id, applicant_id),
    CONSTRAINT FK_applications_job FOREIGN KEY (job_id) REFERENCES dbo.jobs(job_id),
    CONSTRAINT FK_applications_applicant FOREIGN KEY (applicant_id) REFERENCES dbo.users(user_id),
    CONSTRAINT CK_applications_reward CHECK (proposed_reward_vnd IS NULL OR proposed_reward_vnd > 0),
    CONSTRAINT CK_applications_status CHECK (status IN (N'PENDING', N'SELECTED', N'REJECTED', N'WITHDRAWN'))
);
CREATE INDEX IX_applications_job_status ON dbo.applications(job_id, status) INCLUDE (applicant_id, created_at);
CREATE UNIQUE INDEX UX_applications_one_selected_per_job ON dbo.applications(job_id) WHERE status = N'SELECTED';

CREATE TABLE dbo.job_status_history (
    history_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_job_status_history PRIMARY KEY,
    job_id INT NOT NULL,
    actor_id INT NOT NULL,
    from_status NVARCHAR(30) NULL,
    to_status NVARCHAR(30) NOT NULL,
    reason NVARCHAR(500) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_job_status_history_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_job_status_history_job FOREIGN KEY (job_id) REFERENCES dbo.jobs(job_id),
    CONSTRAINT FK_job_status_history_actor FOREIGN KEY (actor_id) REFERENCES dbo.users(user_id),
    CONSTRAINT CK_job_status_history_to CHECK (to_status IN (N'DRAFT', N'OPEN', N'ASSIGNED', N'IN_PROGRESS', N'AWAITING_CONFIRMATION', N'COMPLETED', N'CANCELED'))
);
CREATE INDEX IX_job_status_history_job_created ON dbo.job_status_history(job_id, created_at);

CREATE TABLE dbo.job_images (
    job_image_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_job_images PRIMARY KEY,
    job_id INT NOT NULL,
    file_path NVARCHAR(500) NOT NULL,
    mime_type NVARCHAR(100) NOT NULL,
    file_size_bytes INT NOT NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_job_images_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_job_images_job FOREIGN KEY (job_id) REFERENCES dbo.jobs(job_id) ON DELETE CASCADE,
    CONSTRAINT UQ_job_images_path UNIQUE (file_path),
    CONSTRAINT CK_job_images_size CHECK (file_size_bytes > 0)
);

CREATE TABLE dbo.favorites (
    favorite_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_favorites PRIMARY KEY,
    user_id INT NOT NULL,
    job_id INT NOT NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_favorites_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_favorites_user_job UNIQUE (user_id, job_id),
    CONSTRAINT FK_favorites_user FOREIGN KEY (user_id) REFERENCES dbo.users(user_id),
    CONSTRAINT FK_favorites_job FOREIGN KEY (job_id) REFERENCES dbo.jobs(job_id) ON DELETE CASCADE
);

CREATE TABLE dbo.messages (
    message_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_messages PRIMARY KEY,
    job_id INT NOT NULL,
    sender_id INT NOT NULL,
    content NVARCHAR(2000) NOT NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_messages_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_messages_job FOREIGN KEY (job_id) REFERENCES dbo.jobs(job_id),
    CONSTRAINT FK_messages_sender FOREIGN KEY (sender_id) REFERENCES dbo.users(user_id),
    CONSTRAINT CK_messages_content CHECK (LEN(LTRIM(RTRIM(content))) > 0)
);
CREATE INDEX IX_messages_job_created ON dbo.messages(job_id, created_at);

CREATE TABLE dbo.reviews (
    review_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_reviews PRIMARY KEY,
    job_id INT NOT NULL,
    reviewer_id INT NOT NULL,
    reviewee_id INT NOT NULL,
    rating TINYINT NOT NULL,
    comment NVARCHAR(1000) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_reviews_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_reviews_job UNIQUE (job_id),
    CONSTRAINT FK_reviews_job FOREIGN KEY (job_id) REFERENCES dbo.jobs(job_id),
    CONSTRAINT FK_reviews_reviewer FOREIGN KEY (reviewer_id) REFERENCES dbo.users(user_id),
    CONSTRAINT FK_reviews_reviewee FOREIGN KEY (reviewee_id) REFERENCES dbo.users(user_id),
    CONSTRAINT CK_reviews_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT CK_reviews_not_self CHECK (reviewer_id <> reviewee_id)
);

CREATE TABLE dbo.notifications (
    notification_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_notifications PRIMARY KEY,
    recipient_id INT NOT NULL,
    related_job_id INT NULL,
    content NVARCHAR(1000) NOT NULL,
    is_read BIT NOT NULL CONSTRAINT DF_notifications_is_read DEFAULT 0,
    read_at DATETIME2(0) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_notifications_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_notifications_recipient FOREIGN KEY (recipient_id) REFERENCES dbo.users(user_id),
    CONSTRAINT FK_notifications_job FOREIGN KEY (related_job_id) REFERENCES dbo.jobs(job_id),
    CONSTRAINT CK_notifications_read_at CHECK ((is_read = 0 AND read_at IS NULL) OR (is_read = 1 AND read_at IS NOT NULL))
);
CREATE INDEX IX_notifications_recipient_read_created ON dbo.notifications(recipient_id, is_read, created_at DESC);

CREATE TABLE dbo.reports (
    report_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_reports PRIMARY KEY,
    reporter_id INT NOT NULL,
    target_type NVARCHAR(10) NOT NULL,
    target_job_id INT NULL,
    target_user_id INT NULL,
    reason NVARCHAR(1000) NOT NULL,
    status NVARCHAR(10) NOT NULL CONSTRAINT DF_reports_status DEFAULT N'NEW',
    resolved_by_user_id INT NULL,
    resolution NVARCHAR(1000) NULL,
    resolved_at DATETIME2(0) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_reports_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_reports_reporter FOREIGN KEY (reporter_id) REFERENCES dbo.users(user_id),
    CONSTRAINT FK_reports_job FOREIGN KEY (target_job_id) REFERENCES dbo.jobs(job_id),
    CONSTRAINT FK_reports_target_user FOREIGN KEY (target_user_id) REFERENCES dbo.users(user_id),
    CONSTRAINT FK_reports_resolved_by FOREIGN KEY (resolved_by_user_id) REFERENCES dbo.users(user_id),
    CONSTRAINT CK_reports_target CHECK ((target_type = N'JOB' AND target_job_id IS NOT NULL AND target_user_id IS NULL) OR (target_type = N'USER' AND target_user_id IS NOT NULL AND target_job_id IS NULL)),
    CONSTRAINT CK_reports_status CHECK (status IN (N'NEW', N'RESOLVED', N'DISMISSED'))
);
CREATE INDEX IX_reports_status_created ON dbo.reports(status, created_at);

CREATE TABLE dbo.moderation_logs (
    moderation_log_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_moderation_logs PRIMARY KEY,
    actor_id INT NOT NULL,
    target_type NVARCHAR(30) NOT NULL,
    target_id INT NOT NULL,
    action NVARCHAR(50) NOT NULL,
    reason NVARCHAR(1000) NOT NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_moderation_logs_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_moderation_logs_actor FOREIGN KEY (actor_id) REFERENCES dbo.users(user_id)
);
CREATE INDEX IX_moderation_logs_actor_created ON dbo.moderation_logs(actor_id, created_at DESC);

CREATE TABLE dbo.password_reset_tokens (
    password_reset_token_id BIGINT IDENTITY(1,1) NOT NULL CONSTRAINT PK_password_reset_tokens PRIMARY KEY,
    user_id INT NOT NULL,
    token_hash NVARCHAR(255) NOT NULL,
    expires_at DATETIME2(0) NOT NULL,
    used_at DATETIME2(0) NULL,
    created_at DATETIME2(0) NOT NULL CONSTRAINT DF_password_reset_tokens_created_at DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_password_reset_tokens_hash UNIQUE (token_hash),
    CONSTRAINT FK_password_reset_tokens_user FOREIGN KEY (user_id) REFERENCES dbo.users(user_id),
    CONSTRAINT CK_password_reset_tokens_expiry CHECK (expires_at > created_at)
);
CREATE INDEX IX_password_reset_tokens_user_expiry ON dbo.password_reset_tokens(user_id, expires_at);
