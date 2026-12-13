IF OBJECT_ID('meta.source_system','U') IS NULL
CREATE TABLE meta.source_system (
    source_system_id   INT IDENTITY(1,1) PRIMARY KEY,
    source_system_name VARCHAR(50)  NOT NULL UNIQUE,
    source_type        VARCHAR(30)  NOT NULL,   -- AzureSQL | ADLSFile | RestAPI | EventHub
    description        VARCHAR(200) NULL,
    is_active          BIT          NOT NULL DEFAULT 1,
    created_at         DATETIME2    NOT NULL DEFAULT SYSUTCDATETIME()
);
