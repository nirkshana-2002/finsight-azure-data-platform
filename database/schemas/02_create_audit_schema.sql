-- Operational logging: pipeline runs, table-level loads, errors
IF SCHEMA_ID('audit') IS NULL EXEC('CREATE SCHEMA audit');
