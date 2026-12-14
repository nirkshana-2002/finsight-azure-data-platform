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
        ('branches',     'incremental', 'last_updated', 'sql/branches',     10, 1),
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
