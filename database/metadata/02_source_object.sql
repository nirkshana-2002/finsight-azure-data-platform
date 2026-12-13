IF OBJECT_ID('meta.source_object','U') IS NULL
CREATE TABLE meta.source_object (
    source_object_id    INT IDENTITY(1,1) PRIMARY KEY,
    source_system_id    INT          NOT NULL REFERENCES meta.source_system(source_system_id),
    schema_name         VARCHAR(50)  NULL,       -- NULL for files, APIs, streams
    object_name         VARCHAR(100) NOT NULL,
    object_type         VARCHAR(20)  NOT NULL,   -- TABLE | FILE | API | STREAM
    primary_key_columns VARCHAR(200) NULL,
    is_active           BIT          NOT NULL DEFAULT 1,
    created_at          DATETIME2    NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT uq_source_object UNIQUE (source_system_id, object_name)
);
