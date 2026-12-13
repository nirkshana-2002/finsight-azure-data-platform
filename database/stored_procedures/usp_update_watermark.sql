-- Moves the watermark forward only (never backwards)
CREATE OR ALTER PROCEDURE meta.usp_update_watermark
    @source_object_id INT,
    @new_watermark    DATETIME2,
    @run_id           VARCHAR(60) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE meta.watermark
    SET last_watermark_value = CASE WHEN @new_watermark > last_watermark_value
                                    THEN @new_watermark ELSE last_watermark_value END,
        last_run_id = @run_id,
        updated_at  = SYSUTCDATETIME()
    WHERE source_object_id = @source_object_id;
END;
