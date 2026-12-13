IF OBJECT_ID('meta.watermark','U') IS NULL
CREATE TABLE meta.watermark (
    source_object_id    INT         NOT NULL PRIMARY KEY REFERENCES meta.source_object(source_object_id),
    watermark_column    VARCHAR(60) NULL,
    last_watermark_value DATETIME2  NOT NULL DEFAULT '1900-01-01',
    last_run_id         VARCHAR(60) NULL,
    updated_at          DATETIME2   NOT NULL DEFAULT SYSUTCDATETIME()
);
