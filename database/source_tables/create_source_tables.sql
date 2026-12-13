-- Simulated operational bank database (the "source system"). Lives in dbo.
IF OBJECT_ID('dbo.branches','U')  IS NULL CREATE TABLE dbo.branches  (branch_id INT PRIMARY KEY, branch_name VARCHAR(60), city VARCHAR(40), last_updated DATETIME2);
IF OBJECT_ID('dbo.customers','U') IS NULL CREATE TABLE dbo.customers (customer_id INT PRIMARY KEY, full_name VARCHAR(80), email VARCHAR(120), phone VARCHAR(15), city VARCHAR(40), segment VARCHAR(20), last_updated DATETIME2);
IF OBJECT_ID('dbo.accounts','U')  IS NULL CREATE TABLE dbo.accounts  (account_id INT PRIMARY KEY, customer_id INT, branch_id INT, account_type VARCHAR(20), balance DECIMAL(14,2), status VARCHAR(10), last_updated DATETIME2);
IF OBJECT_ID('dbo.cards','U')     IS NULL CREATE TABLE dbo.cards     (card_id INT PRIMARY KEY, account_id INT, card_token VARCHAR(30), last4 CHAR(4), card_type VARCHAR(10), last_updated DATETIME2);
IF OBJECT_ID('dbo.loans','U')     IS NULL CREATE TABLE dbo.loans     (loan_id INT PRIMARY KEY, customer_id INT, loan_type VARCHAR(20), principal DECIMAL(14,2), days_past_due INT, last_updated DATETIME2);
