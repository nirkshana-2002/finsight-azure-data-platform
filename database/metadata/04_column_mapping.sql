IF OBJECT_ID('meta.column_mapping','U') IS NULL
CREATE TABLE meta.column_mapping (
    mapping_id        INT IDENTITY(1,1) PRIMARY KEY,
    source_object_id  INT          NOT NULL REFERENCES meta.source_object(source_object_id),
    source_column     VARCHAR(100) NOT NULL,
    target_column     VARCHAR(100) NOT NULL,
    target_data_type  VARCHAR(30)  NOT NULL,     -- Spark type, e.g. string, int, decimal(14,2), timestamp
    ordinal_position  INT          NOT NULL,
    is_nullable       BIT          NOT NULL DEFAULT 1,
    is_pii            BIT          NOT NULL DEFAULT 0,
    masking_rule      VARCHAR(30)  NULL,         -- hash | mask_email | mask_phone | redact
    CONSTRAINT uq_column_mapping UNIQUE (source_object_id, source_column)
);
