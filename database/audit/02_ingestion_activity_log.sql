IF OBJECT_ID('audit.ingestion_activity_log','U') IS NULL
CREATE TABLE audit.ingestion_activity_log (
    activity_log_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    pipeline_run_id VARCHAR(60)    NOT NULL,
    source_object_id INT           NOT NULL,
    start_time      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    end_time        DATETIME2      NULL,
    status          VARCHAR(20)    NOT NULL DEFAULT 'Started',
    rows_read       BIGINT         NULL,
    rows_written    BIGINT         NULL,
    watermark_from  DATETIME2      NULL,
    watermark_to    DATETIME2      NULL,
    target_path     VARCHAR(400)   NULL,
    error_message   NVARCHAR(4000) NULL,
    CONSTRAINT uq_activity_log UNIQUE (pipeline_run_id, source_object_id)
);
