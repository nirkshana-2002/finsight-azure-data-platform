-- Run ONLY after the new pipeline works end to end.
IF OBJECT_ID('dbo.usp_update_watermark','P') IS NOT NULL DROP PROCEDURE dbo.usp_update_watermark;
IF OBJECT_ID('dbo.etl_metadata','U')         IS NOT NULL DROP TABLE dbo.etl_metadata;
