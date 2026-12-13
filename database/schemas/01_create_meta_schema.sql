-- Control-plane metadata: what to ingest, how, and data quality rules
IF SCHEMA_ID('meta') IS NULL EXEC('CREATE SCHEMA meta');
