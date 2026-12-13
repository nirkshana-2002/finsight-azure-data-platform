IF OBJECT_ID('audit.error_log','U') IS NULL
CREATE TABLE audit.error_log (
    error_id         BIGINT IDENTITY(1,1) PRIMARY KEY,
    pipeline_run_id  VARCHAR(60)    NULL,
    source_object_id INT            NULL,
    activity_name    VARCHAR(100)   NULL,
    error_code       VARCHAR(50)    NULL,
    error_message    NVARCHAR(4000) NULL,
    logged_at        DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME()
);
