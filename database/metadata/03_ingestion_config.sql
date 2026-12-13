IF OBJECT_ID('meta.ingestion_config','U') IS NULL
CREATE TABLE meta.ingestion_config (
    config_id        INT IDENTITY(1,1) PRIMARY KEY,
    source_object_id INT          NOT NULL,
    load_type        VARCHAR(12)  NOT NULL CHECK (load_type IN ('full','incremental')),
    watermark_column VARCHAR(60)  NULL,
    target_container VARCHAR(50)  NOT NULL DEFAULT 'bronze',
    target_folder    VARCHAR(150) NOT NULL,
    file_format      VARCHAR(20)  NOT NULL DEFAULT 'parquet',
    load_order       INT          NOT NULL DEFAULT 100,
    scd_type         TINYINT      NULL,          -- used later in Silver/Gold
    is_active        BIT          NOT NULL DEFAULT 1,
    created_at       DATETIME2    NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT uq_ingestion_config_object UNIQUE (source_object_id),
    CONSTRAINT fk_ingestion_config_object FOREIGN KEY (source_object_id) REFERENCES meta.source_object(source_object_id)
);
