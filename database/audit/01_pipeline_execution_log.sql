IF OBJECT_ID('audit.pipeline_execution_log','U') IS NULL
CREATE TABLE audit.pipeline_execution_log (
    log_id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    pipeline_run_id VARCHAR(60)   NOT NULL UNIQUE,
    pipeline_name   VARCHAR(100)  NULL,
    trigger_name    VARCHAR(100)  NULL,
    trigger_time    DATETIME2     NULL,
    start_time      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
    end_time        DATETIME2     NULL,
    status          VARCHAR(20)   NOT NULL DEFAULT 'Started',   -- Started | Succeeded | Failed
    error_message   NVARCHAR(4000) NULL,
    duration_seconds AS DATEDIFF(SECOND, start_time, end_time)
);
