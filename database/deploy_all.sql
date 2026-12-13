-- ===== schemas/01_create_meta_schema.sql =====
-- Control-plane metadata: what to ingest, how, and data quality rules
IF SCHEMA_ID('meta') IS NULL EXEC('CREATE SCHEMA meta');

GO

-- ===== schemas/02_create_audit_schema.sql =====
-- Operational logging: pipeline runs, table-level loads, errors
IF SCHEMA_ID('audit') IS NULL EXEC('CREATE SCHEMA audit');

GO

-- ===== metadata/01_source_system.sql =====
IF OBJECT_ID('meta.source_system','U') IS NULL
CREATE TABLE meta.source_system (
    source_system_id   INT IDENTITY(1,1) PRIMARY KEY,
    source_system_name VARCHAR(50)  NOT NULL UNIQUE,
    source_type        VARCHAR(30)  NOT NULL,   -- AzureSQL | ADLSFile | RestAPI | EventHub
    description        VARCHAR(200) NULL,
    is_active          BIT          NOT NULL DEFAULT 1,
    created_at         DATETIME2    NOT NULL DEFAULT SYSUTCDATETIME()
);

GO

-- ===== metadata/02_source_object.sql =====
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

GO

-- ===== metadata/03_ingestion_config.sql =====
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

GO

-- ===== metadata/04_column_mapping.sql =====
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

GO

-- ===== metadata/05_watermark.sql =====
IF OBJECT_ID('meta.watermark','U') IS NULL
CREATE TABLE meta.watermark (
    source_object_id    INT         NOT NULL PRIMARY KEY REFERENCES meta.source_object(source_object_id),
    watermark_column    VARCHAR(60) NULL,
    last_watermark_value DATETIME2  NOT NULL DEFAULT '1900-01-01',
    last_run_id         VARCHAR(60) NULL,
    updated_at          DATETIME2   NOT NULL DEFAULT SYSUTCDATETIME()
);

GO

-- ===== metadata/06_data_quality_rules.sql =====
IF OBJECT_ID('meta.data_quality_rules','U') IS NULL
CREATE TABLE meta.data_quality_rules (
    rule_id          INT IDENTITY(1,1) PRIMARY KEY,
    source_object_id INT           NOT NULL REFERENCES meta.source_object(source_object_id),
    column_name      VARCHAR(100)  NOT NULL,
    rule_type        VARCHAR(20)   NOT NULL CHECK (rule_type IN ('not_null','unique','range','regex','referential','allowed_values')),
    rule_expression  VARCHAR(500)  NULL,         -- e.g. amount > 0 | cards.card_id | ^[^@]+@[^@]+$
    severity         VARCHAR(10)   NOT NULL DEFAULT 'error' CHECK (severity IN ('error','warning')),
    action_on_fail   VARCHAR(12)   NOT NULL DEFAULT 'quarantine' CHECK (action_on_fail IN ('quarantine','warn','fail')),
    is_active        BIT           NOT NULL DEFAULT 1,
    created_at       DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME()
);

GO

-- ===== audit/01_pipeline_execution_log.sql =====
IF OBJECT_ID('audit.pipeline_execution_log','U') IS NULL
CREATE TABLE audit.pipeline_execution_log (
    log_id          BIGINT IDENTITY(1,1) PRIMARY KEY,
    pipeline_run_id VARCHAR(60)   NOT NULL UNIQUE,
    pipeline_name   VARCHAR(100)  NULL,
    trigger_name    VARCHAR(100)  NULL,
    trigger_time    DATETIME2     NULL,
    start_time      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
    end_time        DATETIME2     NULL,
    status          VARCHAR(20)   NOT NULL DEFAULT 'Started',   -- Started | Succeeded | Failed
    error_message   NVARCHAR(4000) NULL,
    duration_seconds AS DATEDIFF(SECOND, start_time, end_time)
);

GO

-- ===== audit/02_ingestion_activity_log.sql =====
IF OBJECT_ID('audit.ingestion_activity_log','U') IS NULL
CREATE TABLE audit.ingestion_activity_log (
    activity_log_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    pipeline_run_id VARCHAR(60)    NOT NULL,
    source_object_id INT           NOT NULL,
    start_time      DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME(),
    end_time        DATETIME2      NULL,
    status          VARCHAR(20)    NOT NULL DEFAULT 'Started',
    rows_read       BIGINT         NULL,
    rows_written    BIGINT         NULL,
    watermark_from  DATETIME2      NULL,
    watermark_to    DATETIME2      NULL,
    target_path     VARCHAR(400)   NULL,
    error_message   NVARCHAR(4000) NULL,
    CONSTRAINT uq_activity_log UNIQUE (pipeline_run_id, source_object_id)
);

GO

-- ===== audit/03_error_log.sql =====
IF OBJECT_ID('audit.error_log','U') IS NULL
CREATE TABLE audit.error_log (
    error_id         BIGINT IDENTITY(1,1) PRIMARY KEY,
    pipeline_run_id  VARCHAR(60)    NULL,
    source_object_id INT            NULL,
    activity_name    VARCHAR(100)   NULL,
    error_code       VARCHAR(50)    NULL,
    error_message    NVARCHAR(4000) NULL,
    logged_at        DATETIME2      NOT NULL DEFAULT SYSUTCDATETIME()
);

GO

-- ===== stored_procedures/usp_complete_audit.sql =====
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

GO

-- ===== stored_procedures/usp_get_ingestion_config.sql =====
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

GO

-- ===== stored_procedures/usp_log_error.sql =====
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

GO

-- ===== stored_procedures/usp_start_audit.sql =====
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

GO

-- ===== stored_procedures/usp_update_watermark.sql =====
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

GO

-- ===== seed/seed_metadata.sql =====
-- Re-runnable: does nothing if metadata already exists
IF NOT EXISTS (SELECT 1 FROM meta.source_system)
BEGIN
    INSERT INTO meta.source_system (source_system_name, source_type, description) VALUES
    ('azure_sql_bankdb',     'AzureSQL', 'Core banking operational database'),
    ('adls_landing_files',   'ADLSFile', 'CSV and JSON files dropped in the landing container'),
    ('frankfurter_fx_api',   'RestAPI',  'Daily foreign exchange rates'),
    ('card_events_eventhub', 'EventHub', 'Live card transaction events');

    INSERT INTO meta.source_object (source_system_id, schema_name, object_name, object_type, primary_key_columns)
    SELECT s.source_system_id, v.schema_name, v.object_name, v.object_type, v.pk
    FROM (VALUES
        ('azure_sql_bankdb',     'dbo', 'branches',          'TABLE',  'branch_id'),
        ('azure_sql_bankdb',     'dbo', 'customers',         'TABLE',  'customer_id'),
        ('azure_sql_bankdb',     'dbo', 'accounts',          'TABLE',  'account_id'),
        ('azure_sql_bankdb',     'dbo', 'cards',             'TABLE',  'card_id'),
        ('azure_sql_bankdb',     'dbo', 'loans',             'TABLE',  'loan_id'),
        ('adls_landing_files',   NULL,  'merchants',         'FILE',   'merchant_id'),
        ('adls_landing_files',   NULL,  'transactions',      'FILE',   'txn_id'),
        ('adls_landing_files',   NULL,  'settlements',       'FILE',   'settlement_id'),
        ('frankfurter_fx_api',   NULL,  'fx_rates',          'API',    'rate_date,currency'),
        ('card_events_eventhub', NULL,  'card_transactions', 'STREAM', 'txn_id')
    ) v (system_name, schema_name, object_name, object_type, pk)
    JOIN meta.source_system s ON s.source_system_name = v.system_name;

    INSERT INTO meta.ingestion_config (source_object_id, load_type, watermark_column, target_folder, load_order, scd_type)
    SELECT o.source_object_id, v.load_type, v.wm, v.folder, v.ord, v.scd
    FROM (VALUES
        ('branches',     'full',        NULL,           'sql/branches',     10, 1),
        ('customers',    'incremental', 'last_updated', 'sql/customers',    20, 2),
        ('accounts',     'incremental', 'last_updated', 'sql/accounts',     30, 2),
        ('cards',        'incremental', 'last_updated', 'sql/cards',        40, 1),
        ('loans',        'incremental', 'last_updated', 'sql/loans',        50, 1),
        ('merchants',    'full',        NULL,           'files/merchants',  60, 3),
        ('transactions', 'full',        NULL,           'files/transactions', 70, NULL),
        ('settlements',  'full',        NULL,           'files/settlements', 80, NULL),
        ('fx_rates',     'full',        NULL,           'api/fx_rates',     90, NULL)
    ) v (object_name, load_type, wm, folder, ord, scd)
    JOIN meta.source_object o ON o.object_name = v.object_name;

    INSERT INTO meta.watermark (source_object_id, watermark_column)
    SELECT source_object_id, watermark_column FROM meta.ingestion_config;

    INSERT INTO meta.column_mapping (source_object_id, source_column, target_column, target_data_type, ordinal_position, is_nullable, is_pii, masking_rule)
    SELECT o.source_object_id, v.src, v.src, v.dtype, v.pos, v.nullable, v.pii, v.mask
    FROM (VALUES
        ('customers','customer_id','int',1,0,0,NULL),
        ('customers','full_name','string',2,1,1,'hash'),
        ('customers','email','string',3,1,1,'mask_email'),
        ('customers','phone','string',4,1,1,'mask_phone'),
        ('customers','city','string',5,1,0,NULL),
        ('customers','segment','string',6,1,0,NULL),
        ('customers','last_updated','timestamp',7,0,0,NULL),
        ('cards','card_id','int',1,0,0,NULL),
        ('cards','account_id','int',2,0,0,NULL),
        ('cards','card_token','string',3,0,1,'hash'),
        ('cards','last4','string',4,1,1,'redact'),
        ('cards','card_type','string',5,1,0,NULL),
        ('cards','last_updated','timestamp',6,0,0,NULL),
        ('transactions','txn_id','int',1,0,0,NULL),
        ('transactions','card_id','int',2,0,0,NULL),
        ('transactions','merchant_id','int',3,0,0,NULL),
        ('transactions','amount','decimal(14,2)',4,0,0,NULL),
        ('transactions','currency','string',5,0,0,NULL),
        ('transactions','txn_time','timestamp',6,0,0,NULL),
        ('transactions','city','string',7,1,0,NULL),
        ('transactions','status','string',8,0,0,NULL)
    ) v (object_name, src, dtype, pos, nullable, pii, mask)
    JOIN meta.source_object o ON o.object_name = v.object_name;

    INSERT INTO meta.data_quality_rules (source_object_id, column_name, rule_type, rule_expression, severity, action_on_fail)
    SELECT o.source_object_id, v.col, v.rtype, v.expr, v.sev, v.act
    FROM (VALUES
        ('transactions','txn_id',  'unique',      NULL,                     'error',  'quarantine'),
        ('transactions','amount',  'not_null',    NULL,                     'error',  'quarantine'),
        ('transactions','amount',  'range',       'amount > 0',             'error',  'quarantine'),
        ('transactions','amount',  'range',       'amount <= 100000',       'warning','warn'),
        ('transactions','card_id', 'referential', 'cards.card_id',          'error',  'quarantine'),
        ('customers',   'email',   'regex',       '^[^@ ]+@[^@ ]+\.[^@ ]+$','warning','warn'),
        ('customers',   'customer_id','unique',   NULL,                     'error',  'quarantine'),
        ('accounts',    'balance', 'not_null',    NULL,                     'error',  'quarantine'),
        ('accounts',    'status',  'allowed_values','Active,Closed',        'error',  'quarantine'),
        ('loans',       'days_past_due','range',  'days_past_due >= 0',     'error',  'quarantine')
    ) v (object_name, col, rtype, expr, sev, act)
    JOIN meta.source_object o ON o.object_name = v.object_name;
END;

GO

