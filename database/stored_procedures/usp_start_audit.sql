-- @source_object_id NULL  -> logs the pipeline run
-- @source_object_id given -> logs one table/file load inside the run
CREATE OR ALTER PROCEDURE audit.usp_start_audit
    @pipeline_run_id  VARCHAR(60),
    @pipeline_name    VARCHAR(100) = NULL,
    @trigger_name     VARCHAR(100) = NULL,
    @trigger_time     DATETIME2    = NULL,
    @source_object_id INT          = NULL,
    @watermark_from   DATETIME2    = NULL,
    @target_path      VARCHAR(400) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @source_object_id IS NULL
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM audit.pipeline_execution_log WHERE pipeline_run_id = @pipeline_run_id)
            INSERT INTO audit.pipeline_execution_log (pipeline_run_id, pipeline_name, trigger_name, trigger_time)
            VALUES (@pipeline_run_id, @pipeline_name, @trigger_name, @trigger_time);
    END
    ELSE
    BEGIN
        IF EXISTS (SELECT 1 FROM audit.ingestion_activity_log
                   WHERE pipeline_run_id = @pipeline_run_id AND source_object_id = @source_object_id)
            -- activity retried inside the same run: reset the row
            UPDATE audit.ingestion_activity_log
            SET start_time = SYSUTCDATETIME(), end_time = NULL, status = 'Started',
                rows_read = NULL, rows_written = NULL, watermark_from = @watermark_from,
                watermark_to = NULL, target_path = @target_path, error_message = NULL
            WHERE pipeline_run_id = @pipeline_run_id AND source_object_id = @source_object_id;
        ELSE
            INSERT INTO audit.ingestion_activity_log (pipeline_run_id, source_object_id, watermark_from, target_path)
            VALUES (@pipeline_run_id, @source_object_id, @watermark_from, @target_path);
    END
END;
