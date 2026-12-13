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
