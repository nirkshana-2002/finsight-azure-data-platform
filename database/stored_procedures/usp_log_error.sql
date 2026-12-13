CREATE OR ALTER PROCEDURE audit.usp_log_error
    @pipeline_run_id  VARCHAR(60)    = NULL,
    @activity_name    VARCHAR(100)   = NULL,
    @error_message    NVARCHAR(4000) = NULL,
    @source_object_id INT            = NULL,
    @error_code       VARCHAR(50)    = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO audit.error_log (pipeline_run_id, source_object_id, activity_name, error_code, error_message)
    VALUES (@pipeline_run_id, @source_object_id, @activity_name, @error_code, LEFT(@error_message, 4000));
END;
