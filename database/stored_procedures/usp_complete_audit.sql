CREATE OR ALTER PROCEDURE audit.usp_complete_audit
    @pipeline_run_id  VARCHAR(60),
    @status           VARCHAR(20),               -- Succeeded | Failed
    @source_object_id INT            = NULL,
    @rows_read        BIGINT         = NULL,
    @rows_written     BIGINT         = NULL,
    @watermark_to     DATETIME2      = NULL,
    @error_message    NVARCHAR(4000) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @source_object_id IS NULL
        UPDATE audit.pipeline_execution_log
        SET end_time = SYSUTCDATETIME(), status = @status, error_message = @error_message
        WHERE pipeline_run_id = @pipeline_run_id;
    ELSE
        UPDATE audit.ingestion_activity_log
        SET end_time = SYSUTCDATETIME(), status = @status, rows_read = @rows_read,
            rows_written = @rows_written, watermark_to = @watermark_to, error_message = @error_message
        WHERE pipeline_run_id = @pipeline_run_id AND source_object_id = @source_object_id;
END;
