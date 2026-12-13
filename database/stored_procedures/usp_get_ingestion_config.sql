-- Called by the ADF Lookup activity. One row per object to load.
CREATE OR ALTER PROCEDURE meta.usp_get_ingestion_config
    @source_type VARCHAR(30) = 'AzureSQL'
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  o.source_object_id,
            s.source_system_name,
            o.schema_name,
            o.object_name,
            c.load_type,
            c.watermark_column,
            c.target_container,
            c.target_folder,
            c.file_format,
            CONVERT(VARCHAR(23), w.last_watermark_value, 121) AS last_watermark
    FROM meta.ingestion_config c
    JOIN meta.source_object o ON o.source_object_id = c.source_object_id
    JOIN meta.source_system s ON s.source_system_id = o.source_system_id
    LEFT JOIN meta.watermark w ON w.source_object_id = o.source_object_id
    WHERE s.source_type = @source_type
      AND s.is_active = 1 AND o.is_active = 1 AND c.is_active = 1
    ORDER BY c.load_order, o.object_name;
END;
