# ERD — Việc Gần

```mermaid
erDiagram
    USERS ||--o{ JOBS : owns
    USERS ||--o{ APPLICATIONS : submits
    USERS ||--o{ MESSAGES : sends
    USERS ||--o{ FAVORITES : saves
    USERS ||--o{ NOTIFICATIONS : receives
    USERS ||--o{ REPORTS : files
    USERS ||--o{ MODERATION_LOGS : performs
    USERS ||--o{ PASSWORD_RESET_TOKENS : owns
    REGIONS ||--o{ JOBS : groups
    CATEGORIES ||--o{ JOBS : classifies
    JOBS ||--|| JOB_ADDRESSES : has_private_address
    JOBS ||--o{ APPLICATIONS : receives
    JOBS ||--o{ JOB_STATUS_HISTORY : records
    JOBS ||--o{ JOB_IMAGES : has
    JOBS ||--o{ FAVORITES : is_saved
    JOBS ||--o{ MESSAGES : contains
    JOBS ||--o| REVIEWS : receives
    JOBS ||--o{ NOTIFICATIONS : relates_to
    JOBS ||--o{ REPORTS : target_job

    USERS {
      int user_id PK
      nvarchar email UK
      nvarchar role
      nvarchar status
    }
    REGIONS { int region_id PK nvarchar name UK decimal latitude decimal longitude }
    CATEGORIES { int category_id PK nvarchar name UK bit is_active }
    JOBS { int job_id PK int owner_id FK int region_id FK int category_id FK nvarchar status datetime2 hidden_at }
    JOB_ADDRESSES { int job_address_id PK int job_id FK nvarchar private_address }
    APPLICATIONS { int application_id PK int job_id FK int applicant_id FK nvarchar status }
    JOB_STATUS_HISTORY { bigint history_id PK int job_id FK int actor_id FK nvarchar from_status nvarchar to_status }
    JOB_IMAGES { int job_image_id PK int job_id FK nvarchar file_path }
    FAVORITES { int favorite_id PK int user_id FK int job_id FK }
    MESSAGES { bigint message_id PK int job_id FK int sender_id FK nvarchar content }
    REVIEWS { int review_id PK int job_id FK int reviewer_id FK int reviewee_id FK tinyint rating }
    NOTIFICATIONS { bigint notification_id PK int recipient_id FK int related_job_id FK bit is_read }
    REPORTS { int report_id PK int reporter_id FK int target_job_id FK int target_user_id FK nvarchar status }
    MODERATION_LOGS { bigint moderation_log_id PK int actor_id FK nvarchar action }
    PASSWORD_RESET_TOKENS { bigint password_reset_token_id PK int user_id FK nvarchar token_hash }
```

Sơ đồ tách `job_addresses` khỏi `jobs` để hạn chế nguy cơ trả nhầm địa chỉ riêng trong truy vấn công khai. Quan hệ `reports.target_user_id` là tự tham chiếu đến `users`; `reports.target_job_id` có đúng một trong hai mục tiêu nhờ `CHECK` trong schema.
