# FinSight – Enterprise Naming Convention Standards

**Project:** FinSight Azure Data Platform  
**Document:** Naming Convention and Standards  
**Cloud Provider:** Microsoft Azure  
**Domain:** Indian Retail Banking and Financial Transactions
**Environment Strategy:** DEV / TEST / PROD  
**Status:** Initial Naming Standard

---

# 1. Introduction

## 1.1 Purpose

This document defines the naming conventions and standards for all resources, services, components, databases, pipelines, storage objects, code files, and infrastructure used in the FinSight Azure Data Platform.

The objective is to maintain consistency, readability, traceability, and maintainability across the entire project.

The naming standards follow common enterprise cloud engineering practices and take into consideration Azure resource-specific naming restrictions.

## 1.2 Objectives

1. Maintain consistent naming across all Azure resources.
2. Identify the project and environment from resource names.
3. Identify resource types using standardized prefixes.
4. Make resources easy to search and manage.
5. Support DEV, TEST, and PROD environments.
6. Avoid duplicate resource names.
7. Follow Azure naming restrictions.
8. Support Infrastructure as Code (IaC).
9. Maintain consistency across ADF, Databricks, SQL, and ADLS.
10. Improve monitoring, troubleshooting, and governance.
11. Make the project understandable to developers, administrators, and support teams.

---

# 2. Global Naming Standards

The following rules apply across the FinSight project.

## 2.1 General Rules

| Rule | Standard |
|---|---|
| Naming language | English |
| Resource naming | Descriptive and meaningful |
| Word separator | Hyphen (-) |
| Database naming | Snake case or lowercase as appropriate |
| Code variables | Snake case |
| Python functions | Snake case |
| Python classes | PascalCase |
| SQL tables | Snake case |
| Azure resources | Lowercase preferred |
| Environment | DEV / TEST / PROD |
| Resource numbering | Two-digit numbering |
| Special characters | Avoid unless supported |
| Spaces | Not allowed |
| Abbreviations | Use approved abbreviations |

## 2.2 Standard Resource Naming Pattern

For most Azure resources, use:

```text
<resource-type>-<project>-<environment>-<region>-<instance>
```

Example:

```text
adf-finsight-dev-cin-01
```

Explanation:

| Component | Value | Meaning |
|---|---|---|
| Resource type | adf | Azure Data Factory |
| Project | finsight | Project identifier |
| Environment | dev | Development |
| Region | cin | Central India |
| Instance | 01 | Resource sequence |

**Important:** `cin` is an example region code for Central India. The actual region code must match the Azure region selected for deployment.

Some Azure services have special naming restrictions. For those services, use the closest compliant variation rather than forcing the standard format.

## 2.3 Project Identifier

Standard project identifier:

```text
finsight
```

Use this identifier consistently across Azure resources, database configurations, ADF pipelines, Databricks projects, and deployment documentation.

---

# 3. Environment Naming Standards

FinSight will support three environments.

| Environment | Code | Purpose |
|---|---|---|
| Development | dev | Development and debugging |
| Testing | tst | Integration and validation |
| Production | prd | Production workloads |

### Examples

```text
adf-finsight-dev-cin-01
adf-finsight-tst-cin-01
adf-finsight-prd-cin-01
```

### Environment Rules

- DEV resources are used for development.
- TST resources are used for integration and user acceptance testing.
- PRD resources are used for production processing.
- Never mix production and development datasets.
- Maintain separate credentials and configurations.
- Use separate storage accounts and databases wherever practical.
- Promote code through environments using CI/CD.
- Avoid hardcoding environment-specific values.

---

# 4. Azure Region Naming Standards

Use standardized Azure region abbreviations.

| Azure Region | Code |
|---|---|
| Central India | cin |
| South India | sin |
| West India | w |
| Southeast Asia | sea |
| East US | eus |
| West US 2 | wus2 |
| North Europe | neu |
| West Europe | weu |

Example:

```text
adf-finsight-dev-cin-01
```

Region abbreviations should be maintained in a central configuration file.

---

# 5. Azure Resource Naming Conventions

This section defines naming standards for all Azure infrastructure resources used by FinSight.

## 5.1 Azure Resource Group

**Prefix:** `rg`

Format:

```text
rg-<project>-<environment>-<region>-<workload>
```

Examples:

```text
rg-finsight-dev-cin-data
rg-finsight-dev-cin-monitor
rg-finsight-dev-cin-security
rg-finsight-tst-cin-data
rg-finsight-prd-cin-data
```

Recommended resource groups:

| Resource Group | Purpose |
|---|---|
| rg-finsight-dev-cin-data | Data engineering resources |
| rg-finsight-dev-cin-security | Security resources |
| rg-finsight-dev-cin-monitor | Monitoring resources |
| rg-finsight-dev-cin-ai | AI and MCP integration |

## 5.2 Azure Storage Account

**Prefix:** `st`

Format:

```text
st<project><environment><region><instance>
```

Examples:

```text
stfinsightdevcin01
stfinsighttstcin01
stfinsightprdcin01
```

Storage account restrictions:

- Must contain 3–24 characters.
- Only lowercase letters and numbers.
- No hyphens.
- Must be globally unique.
- Must not contain spaces or special characters.

Recommended storage account:

```text
stfinsightdevcin01
```

## 5.3 Azure Data Factory

**Prefix:** `adf`

Format:

```text
adf-<project>-<environment>-<region>-<instance>
```

Examples:

```text
adf-finsight-dev-cin-01
adf-finsight-tst-cin-01
adf-finsight-prd-cin-01
```

Purpose:

- SQL ingestion.
- File ingestion.
- API ingestion.
- Pipeline orchestration.
- Incremental loading.
- Metadata-driven execution.

## 5.4 Azure Databricks

**Prefix:** `dbw`

Format:

```text
dbw-<project>-<environment>-<region>-<instance>
```

Examples:

```text
dbw-finsight-dev-cin-01
dbw-finsight-tst-cin-01
dbw-finsight-prd-cin-01
```

Purpose:

- PySpark processing.
- Delta Lake transformations.
- SCD implementation.
- Streaming.
- Data quality.
- Fraud detection.

## 5.5 Azure SQL Server

**Prefix:** `sql`

Format:

```text
sql-<project>-<environment>-<region>-<instance>
```

Examples:

```text
sql-finsight-dev-cin-01
sql-finsight-tst-cin-01
sql-finsight-prd-cin-01
```

## 5.6 Azure SQL Database

**Prefix:** `sqldb`

Format:

```text
sqldb-<project>-<environment>-<workload>
```

Examples:

```text
sqldb-finsight-dev-banking
sqldb-finsight-tst-banking
sqldb-finsight-prd-banking
```

Purpose:

Stores source banking data:

- branches
- customers
- accounts
- cards
- loans

## 5.7 Azure Key Vault

**Prefix:** `kv`

Format:

```text
kv-<project>-<environment>-<region>-<instance>
```

Examples:

```text
kv-finsight-dev-cin-01
kv-finsight-tst-cin-01
kv-finsight-prd-cin-01
```

Purpose:

- SQL credentials.
- API secrets.
- Service credentials.
- Connection secrets.

Key Vault naming must follow Azure's 3–24 character restriction and use supported lowercase letters, numbers, and hyphens.

## 5.8 Azure Event Hubs

**Namespace Prefix:** `evhns`

Format:

```text
evhns-<project>-<environment>-<region>-<instance>
```

Examples:

```text
evhns-finsight-dev-cin-01
evhns-finsight-tst-cin-01
evhns-finsight-prd-cin-01
```

Event Hub names:

```text
evh-transactions
evh-settlements
```

Purpose:

- Transaction streaming.
- Event ingestion.
- Real-time processing.
- Transaction replay.

## 5.9 Azure Monitor

**Prefix:** `mon`

Examples:

```text
mon-finsight-dev-cin-01
mon-finsight-tst-cin-01
mon-finsight-prd-cin-01
```

Purpose:

- Resource monitoring.
- Metrics.
- Alerts.
- Operational visibility.

## 5.10 Log Analytics Workspace

**Prefix:** `law`

Examples:

```text
law-finsight-dev-cin-01
law-finsight-tst-cin-01
law-finsight-prd-cin-01
```

Purpose:

Centralized logging and monitoring.

## 5.11 Azure Logic Apps

**Prefix:** `logic`

Examples:

```text
logic-finsight-dev-cin-alerts
logic-finsight-tst-cin-alerts
logic-finsight-prd-cin-alerts
```

Purpose:

- Failure notifications.
- Workflow automation.
- Monitoring alerts.

## 5.12 Azure Managed Identity

**Prefix:** `id`

Examples:

```text
id-finsight-dev-adf
id-finsight-dev-databricks
id-finsight-prd-adf
```

Purpose:

Secure service-to-service authentication.

## 5.13 Azure Private Endpoint

**Prefix:** `pe`

Examples:

```text
pe-finsight-dev-storage
pe-finsight-dev-sql
pe-finsight-dev-keyvault
```

Purpose:

Private connectivity to supported Azure services.

## 5.14 Azure Virtual Network

**Prefix:** `vnet`

Examples:

```text
vnet-finsight-dev-cin-01
vnet-finsight-prd-cin-01
```

## 5.15 Azure Network Security Group

**Prefix:** `nsg`

Examples:

```text
nsg-finsight-dev-databricks
nsg-finsight-dev-private-endpoints
```

## 5.16 Azure Subnet

**Prefix:** `snet`

Examples:

```text
snet-finsight-dev-public
snet-finsight-dev-private
snet-finsight-dev-databricks-public
snet-finsight-dev-databricks-private
```

## 5.17 Azure Container Registry

**Prefix:** `cr`

Examples:

```text
crfinsightdev01
crfinsightprd01
```

Purpose:

Store Docker images and application containers, including MCP server deployment images where required.

## 5.18 Azure API Management

**Prefix:** `apim`

Examples:

```text
apim-finsight-dev-cin-01
apim-finsight-prd-cin-01
```

Purpose:

Centralized API exposure, access management, and governance where API management is required.

## 5.19 Azure Application Insights

**Prefix:** `appi`

Examples:

```text
appi-finsight-dev-cin-01
appi-finsight-prd-cin-01
```

Purpose:

Application performance monitoring, tracing, and diagnostic information.

## 5.20 Azure Machine Learning (Optional)

**Prefix:** `mlw`

Examples:

```text
mlw-finsight-dev-cin-01
mlw-finsight-prd-cin-01
```

This resource is optional for future advanced fraud analytics or machine learning models. The initial project uses rule-based fraud detection.

---

# 6. ADLS Gen2 Naming Conventions

## 6.1 Storage Containers

Container names must use lowercase letters, numbers, and hyphens.

Recommended containers:

```text
landing
bronze
silver
gold
quarantine
checkpoints
metadata
logs
```

Avoid environment names inside containers when each environment has a separate storage account.

## 6.2 Directory Naming

Format:

```text
<layer>/<source-system>/<dataset>/
```

Examples:

```text
landing/sql/customers/
landing/sql/accounts/
landing/files/transactions/
landing/files/merchants/
landing/files/settlements/
landing/api/fx_rates/
```

Bronze:

```text
bronze/sql/customers/
bronze/sql/accounts/
bronze/files/transactions/
bronze/files/merchants/
bronze/api/fx_rates/
```

Silver:

```text
silver/customers/
silver/accounts/
silver/transactions/
silver/merchants/
silver/fx_rates/
```

Gold:

```text
gold/dimensions/dim_customer/
gold/dimensions/dim_account/
gold/dimensions/dim_merchant/

gold/facts/fact_transactions/
gold/facts/fact_settlements/
gold/facts/fact_loans/
gold/facts/fact_fraud_alerts/
```

## 6.3 Partition Naming

Recommended partition structure:

```text
year=2026/month=12/day=11/
```

For transactions:

```text
silver/transactions/
    year=2026/
        month=12/
            day=11/
```

Partition by business-relevant date columns and validate partition cardinality.

Avoid excessive partitioning by high-cardinality columns such as customer_id or transaction_id.

## 6.4 File Naming Convention

Format:

```text
<dataset>_<load-type>_<yyyyMMdd>_<HHmmss>_<batch-id>.<extension>
```

Examples:

```text
customers_incremental_20261211_060000_b001.parquet

transactions_batch_20261211_061500_b002.csv

merchants_full_20261211_050000_b001.csv

settlements_full_20261211_051000_b001.json

fx_rates_daily_20261211_053000_b001.json
```

Rules:

- Use lowercase.
- Use underscore separators.
- Include a meaningful dataset name.
- Include processing or extraction date.
- Include a batch identifier.
- Avoid spaces.
- Do not overwrite previous raw files.

---

# 7. Azure Data Factory Naming Conventions

ADF objects must follow consistent naming conventions.

## 7.1 Pipelines

**Prefix:** `pl`

Format:

```text
pl_<action>_<source>_<dataset>_<load-type>
```

Examples:

```text
pl_ingest_sql_branches_full
pl_ingest_sql_customers_incremental
pl_ingest_sql_accounts_incremental
pl_ingest_sql_cards_incremental
pl_ingest_sql_loans_incremental

pl_ingest_file_merchants
pl_ingest_file_transactions
pl_ingest_file_settlements

pl_ingest_api_fx_rates

pl_master_daily_banking
pl_master_bronze_to_silver
pl_master_silver_to_gold
```

## 7.2 Linked Services

**Prefix:** `ls`

Examples:

```text
ls_azuresql_source
ls_adls_landing
ls_adls_bronze
ls_adls_silver
ls_adls_gold
ls_frankfurter_api
ls_azure_keyvault
ls_databricks
```

## 7.3 Datasets

**Prefix:** `ds`

Examples:

```text
ds_sql_branches
ds_sql_customers
ds_sql_accounts
ds_sql_cards
ds_sql_loans

ds_csv_merchants
ds_csv_transactions
ds_json_settlements
ds_json_fx_rates
```

## 7.4 Triggers

**Prefix:** `tr`

Examples:

```text
tr_daily_banking_0600
tr_hourly_transactions
tr_file_arrival_transactions
tr_file_arrival_settlements
tr_monthly_reporting
```

## 7.5 Pipeline Parameters

Use clear camelCase or descriptive naming consistently.

Examples:

```text
p_sourceName
p_sourceTable
p_targetContainer
p_targetFolder
p_loadType
p_watermarkColumn
p_lastWatermark
p_batchId
p_environment
```

## 7.6 Pipeline Variables

Examples:

```text
v_batchId
v_pipelineStatus
v_rowsRead
v_rowsWritten
v_rowsRejected
v_errorMessage
v_currentWatermark
```

## 7.7 ADF Activity Names

Use the activity purpose as the name.

Examples:

```text
Lookup_Metadata
Lookup_Watermark
Copy_Customers
Copy_Transactions
Web_Get_FxRates
Set_BatchId
Set_CurrentWatermark
Execute_Databricks_Bronze
Execute_Databricks_Silver
Execute_Databricks_Gold
Log_Pipeline_Success
Log_Pipeline_Failure
```

---

# 8. Azure Databricks Naming Conventions

## 8.1 Workspace

```text
dbw-finsight-dev-cin-01
```

## 8.2 Notebooks

**Prefix:** `nb`

Format:

```text
nb_<layer>_<dataset>_<operation>
```

Examples:

```text
nb_bronze_customers_ingestion
nb_bronze_transactions_ingestion

nb_silver_customers_cleaning
nb_silver_accounts_scd2
nb_silver_cards_scd1
nb_silver_merchants_scd3

nb_silver_transactions_validation
nb_silver_transactions_deduplication
nb_silver_transactions_quarantine

nb_gold_dim_customer
nb_gold_fact_transactions
nb_gold_fact_settlements

nb_fraud_transaction_detection
nb_streaming_transaction_processing
```

## 8.3 Databricks Jobs

**Prefix:** `job`

Examples:

```text
job_finsight_bronze_ingestion
job_finsight_silver_transformation
job_finsight_gold_processing
job_finsight_fraud_detection
job_finsight_daily_master
```

## 8.4 Clusters

**Prefix:** `cl`

Examples:

```text
cl-finsight-dev-engineering
cl-finsight-dev-streaming
cl-finsight-dev-testing
```

Use job clusters or serverless compute where appropriate instead of maintaining unnecessary always-on clusters.

## 8.5 Unity Catalog

Catalog naming:

```text
uc_finsight_dev
uc_finsight_tst
uc_finsight_prd
```

Recommended schema names:

```text
bronze
silver
gold
metadata
quarantine
```

Example three-level table names:

```text
uc_finsight_dev.bronze.customers
uc_finsight_dev.silver.customers
uc_finsight_dev.gold.fact_transactions
uc_finsight_dev.quarantine.transactions
```

## 8.6 Databricks Variables and Functions

Python variables:

```python
customer_df
transaction_df
account_df
merchant_df
settlement_df
```

Functions:

```python
def read_bronze_data():
    pass

def validate_transaction_records():
    pass

def apply_customer_scd2():
    pass

def detect_suspicious_transactions():
    pass

def write_silver_data():
    pass
```

Classes:

```python
class TransactionValidator:
    pass

class CustomerSCDProcessor:
    pass

class FraudDetectionEngine:
    pass
```

---

# 9. Azure SQL Database Naming Conventions

## 9.1 Schema Names

Recommended schemas:

```sql
dbo
staging
metadata
audit
```

For the source banking database:

```sql
dbo.branches
dbo.customers
dbo.accounts
dbo.cards
dbo.loans
```

## 9.2 Table Names

Use lowercase snake_case.

| Table | Name |
|---|---|
| Branches | branches |
| Customers | customers |
| Accounts | accounts |
| Cards | cards |
| Loans | loans |
| Pipeline Metadata | pipeline_metadata |
| Watermark | watermark_control |
| Audit Log | pipeline_audit_log |
| Ingestion Log | ingestion_log |

## 9.3 Column Names

Examples:

```sql
customer_id
account_id
branch_id
card_id
loan_id
transaction_id
merchant_id
transaction_amount
transaction_currency
created_at
updated_at
```

## 9.4 Primary Keys

Convention:

```text
<entity>_id
```

Examples:

```sql
customer_id
account_id
branch_id
card_id
```

## 9.5 Foreign Keys

Use the same referenced column name.

Examples:

```sql
customer_id
branch_id
account_id
merchant_id
```

## 9.6 Index Naming

| Object | Prefix | Example |
|---|---|---|
| Primary Key | pk | pk_customers |
| Foreign Key | fk | fk_accounts_customers |
| Unique Constraint | uq | uq_customers_email |
| Check Constraint | ck | ck_transactions_amount |
| Default Constraint | df | df_customers_created_at |
| Nonclustered Index | ix | ix_transactions_customer_id |

## 9.7 Stored Procedures

**Prefix:** `usp`

Examples:

```sql
usp_get_customer
usp_get_incremental_customers
usp_update_watermark
usp_log_pipeline_execution
usp_get_pipeline_status
```

## 9.8 SQL Views

**Prefix:** `vw`

Examples:

```sql
vw_active_customers
vw_account_summary
vw_transaction_summary
vw_fraud_alerts
vw_pipeline_execution_summary
```

## 9.9 SQL Functions

**Prefix:** `fn`

Examples:

```sql
fn_calculate_transaction_amount_inr
fn_get_customer_segment
fn_get_account_status
```

---

# 10. Delta Lake and Medallion Table Naming

Use lowercase snake_case for all Delta tables.

## 10.1 Bronze Tables

Examples:

```text
branches
customers
accounts
cards
loans
merchants
transactions
settlements
fx_rates
```

## 10.2 Silver Tables

Examples:

```text
customers
accounts
cards
loans
merchants
transactions
settlements
fx_rates
```

## 10.3 Gold Dimension Tables

Use prefix `dim_`.

```text
dim_customer
dim_account
dim_card
dim_branch
dim_merchant
dim_date
dim_currency
```

## 10.4 Gold Fact Tables

Use prefix `fact_`.

```text
fact_transactions
fact_settlements
fact_loans
fact_fraud_alerts
fact_exchange_rates
```

## 10.5 Aggregate Tables

Use prefix `agg_`.

```text
agg_daily_transactions
agg_monthly_transactions
agg_branch_performance
agg_merchant_performance
agg_fraud_summary
agg_customer_activity
```

## 10.6 SCD Columns

For SCD Type 2:

```text
effective_start_date
effective_end_date
is_current
record_hash
```

For SCD Type 3:

```text
current_city
previous_city
current_category
previous_category
```

---

# 11. Streaming and Event Hubs Naming Conventions

## 11.1 Event Hubs Namespace

```text
evhns-finsight-dev-cin-01
```

## 11.2 Event Hub Names

```text
evh-transactions
evh-settlements
```

## 11.3 Consumer Groups

Examples:

```text
cg-databricks-transactions
cg-databricks-settlements
cg-fraud-detection
```

## 11.4 Event Payload Fields

Use snake_case.

Example:

```json
{
  "transaction_id": "TXN100001",
  "customer_id": "CUS1001",
  "account_id": "ACC1001",
  "card_id": "CARD1001",
  "merchant_id": "MER1001",
  "transaction_amount": 2500.50,
  "transaction_currency": "INR",
  "transaction_timestamp": "2026-12-11T10:30:00Z",
  "transaction_status": "SUCCESS"
}
```

## 11.5 Checkpoint Directories

```text
checkpoints/transactions/
checkpoints/settlements/
checkpoints/fraud_detection/
```

Checkpoint locations must be unique per streaming query and persistent across restarts.

---

# 12. Data Quality and Quarantine Naming

## 12.1 Data Quality Rules

Prefix:

```text
dq_
```

Examples:

```text
dq_null_transaction_amount
dq_negative_transaction_amount
dq_unknown_card_id
dq_duplicate_transaction_id
dq_invalid_timestamp
dq_unknown_merchant_id
dq_unsupported_currency
```

## 12.2 Fraud Rules

Prefix:

```text
fr_
```

Examples:

```text
fr_high_transaction_value
fr_multiple_transactions
fr_unusual_location
fr_duplicate_transaction
fr_invalid_card
fr_suspicious_pattern
```

## 12.3 Quarantine Tables

Examples:

```text
quarantine_transactions
quarantine_customers
quarantine_accounts
quarantine_settlements
```

## 12.4 Rejection Reasons

Use standardized uppercase error codes.

```text
DQ_NULL_AMOUNT
DQ_NEGATIVE_AMOUNT
DQ_UNKNOWN_CARD
DQ_DUPLICATE_TRANSACTION
DQ_INVALID_TIMESTAMP
DQ_UNKNOWN_MERCHANT
DQ_UNSUPPORTED_CURRENCY
```

---

# 13. Foreign Exchange API Naming

API integration:

```text
frankfurter_api
```

ADF linked service:

```text
ls_frankfurter_api
```

ADF pipeline:

```text
pl_ingest_api_fx_rates
```

Bronze dataset:

```text
fx_rates
```

Silver dataset:

```text
fx_rates
```

Gold dataset:

```text
fact_exchange_rates
```

Recommended fields:

```text
base_currency
target_currency
exchange_rate
rate_date
source_api
ingestion_timestamp
```

---

# 14. Power BI Naming Conventions

## 14.1 Workspace Names

**Prefix:** `ws`

Examples:

```text
ws-finsight-dev
ws-finsight-tst
ws-finsight-prd
```

## 14.2 Semantic Models

Examples:

```text
sm-finsight-banking
sm-finsight-transactions
sm-finsight-fraud
sm-finsight-loans
```

## 14.3 Reports

**Prefix:** `rpt`

Examples:

```text
rpt-finsight-banking-overview
rpt-finsight-transaction-analytics
rpt-finsight-fraud-analytics
rpt-finsight-loan-analytics
rpt-finsight-data-quality
```

## 14.4 Dashboards

**Prefix:** `dash`

Examples:

```text
dash-finsight-banking-overview
dash-finsight-fraud-monitoring
dash-finsight-data-quality
```

## 14.5 Measures

Use meaningful names with spaces.

Examples:

```text
Total Customers
Total Accounts
Total Transactions
Total Transaction Amount
Average Transaction Amount
Total Suspicious Transactions
Fraud Risk Percentage
Total Outstanding Loans
Data Quality Pass Percentage
```

## 14.6 Power BI Pages

Examples:

```text
Overview
Customer Analytics
Account Analytics
Transaction Analytics
Fraud Monitoring
Loan Analytics
Data Quality
```

---

# 15. MCP Server and AI Assistant Naming Conventions

FinSight will use MCP servers to provide controlled access to authorized platform tools.

## 15.1 MCP Servers

Recommended names:

```text
mcp-finsight-adf
mcp-finsight-databricks
mcp-finsight-monitor
mcp-finsight-data-catalog
```

## 15.2 MCP Tools

Use descriptive snake_case names.

Examples:

```text
get_pipeline_status
get_pipeline_run_details
get_databricks_job_status
get_databricks_job_logs
get_quarantine_count
get_data_quality_report
get_dataset_metadata
get_table_lineage
get_fraud_summary
```

## 15.3 MCP Resources

Examples:

```text
finsight://metadata/datasets
finsight://metadata/pipelines
finsight://monitoring/pipeline-runs
finsight://quality/summary
finsight://fraud/summary
```

## 15.4 AI Assistant

Recommended application name:

```text
FinSight AI Assistant
```

Configuration files:

```text
mcp_config.json
mcp_server_config.json
ai_assistant_config.json
```

All MCP tools must use authenticated and authorized access. Tool names must not expose secrets, account credentials, or sensitive customer information.

---

# 16. Azure Security Naming Conventions

| Resource | Prefix | Example |
|---|---|---|
| Key Vault | kv | kv-finsight-dev-cin-01 |
| Managed Identity | id | id-finsight-dev-adf |
| Private Endpoint | pe | pe-finsight-dev-storage |
| Network Security Group | nsg | nsg-finsight-dev-private |
| Virtual Network | vnet | vnet-finsight-dev-cin-01 |
| Subnet | snet | snet-finsight-dev-private |
| Private DNS Zone | pdns | pdns-finsight-dev |
| RBAC Role Assignment | rbac | rbac-finsight-adf-storage |

Security-related naming must make ownership and purpose identifiable.

---

# 17. Monitoring and Logging Naming Conventions

| Component | Prefix | Example |
|---|---|---|
| Log Analytics Workspace | law | law-finsight-dev-cin-01 |
| Application Insights | appi | appi-finsight-dev-cin-01 |
| Alert Rule | alert | alert-finsight-adf-failure |
| Action Group | ag | ag-finsight-operations |
| Diagnostic Setting | diag | diag-finsight-storage |
| Logic App | logic | logic-finsight-dev-cin-alerts |

## 17.1 Log Table Names

Examples:

```text
pipeline_execution_log
data_ingestion_log
data_quality_log
databricks_job_log
streaming_execution_log
fraud_detection_log
mcp_tool_execution_log
```

## 17.2 Alert Names

Examples:

```text
alert-adf-pipeline-failure
alert-databricks-job-failure
alert-eventhub-consumer-lag
alert-storage-capacity
alert-data-quality-failure
```

---

# 18. GitHub and VS Code Naming Standards

## 18.1 Repository Name

```text
finsight-azure-data-platform
```

## 18.2 Branch Naming

| Branch Type | Convention | Example |
|---|---|---|
| Main | main | main |
| Development | develop | develop |
| Feature | feature/ | feature/customer-scd2 |
| Bug Fix | bugfix/ | bugfix/transaction-dedup |
| Hotfix | hotfix/ | hotfix/pipeline-failure |
| Release | release/ | release/v1.0.0 |

## 18.3 Commit Messages

Follow a Conventional Commits-style format.

```text
<type>(<scope>): <description>
```

Examples:

```text
feat(adf): add customer incremental ingestion
feat(databricks): implement customer scd2
feat(streaming): add transaction replay
feat(fraud): implement high value detection
fix(sql): correct customer watermark query
fix(dq): handle null transaction amounts
docs(architecture): update architecture document
test(transactions): add duplicate detection tests
refactor(silver): optimize transaction transformation
```

## 18.4 File Naming

Python:

```text
generate_banking_data.py
transaction_replay.py
fraud_detection.py
customer_scd2.py
data_quality_validator.py
```

SQL:

```text
create_source_tables.sql
create_metadata_tables.sql
insert_branches.sql
create_indexes.sql
create_staging_views.sql
```

Markdown:

```text
README.md
ARCHITECTURE.md
NAMING_CONVENTIONS.md
REQUIREMENTS.md
DATA_DICTIONARY.md
DEPLOYMENT_GUIDE.md
```

Configuration:

```text
dev.json
test.json
prod.json
```

## 18.5 Environment Variables

Use uppercase snake_case.

Examples:

```text
AZURE_SUBSCRIPTION_ID
AZURE_RESOURCE_GROUP
AZURE_STORAGE_ACCOUNT
AZURE_SQL_SERVER
AZURE_SQL_DATABASE
AZURE_KEYVAULT_NAME
AZURE_DATABRICKS_WORKSPACE
AZURE_EVENTHUB_NAMESPACE
ENVIRONMENT
PROJECT_NAME
```

Never commit real credentials or secrets.

---

# 19. Infrastructure as Code Naming Conventions

FinSight will use Bicep for Azure infrastructure provisioning.

## 19.1 Bicep Files

Examples:

```text
main.bicep
storage-account.bicep
data-factory.bicep
databricks-workspace.bicep
sql-database.bicep
key-vault.bicep
event-hubs.bicep
monitoring.bicep
network.bicep
```

## 19.2 Parameters

Examples:

```text
projectName
environmentName
location
resourceGroupName
storageAccountName
dataFactoryName
databricksWorkspaceName
sqlServerName
keyVaultName
```

## 19.3 Deployment Parameter Files

```text
dev.bicepparam
test.bicepparam
prod.bicepparam
```

Infrastructure deployments should be repeatable, parameterized, and version controlled.

---

# 20. Testing Naming Conventions

## 20.1 Test Files

Use the prefix `test_`.

Examples:

```text
test_customer_scd2.py
test_account_scd2.py
test_card_scd1.py
test_merchant_scd3.py
test_transaction_validation.py
test_transaction_deduplication.py
test_fraud_detection.py
test_fx_rate_conversion.py
```

## 20.2 Test Categories

```text
unit
integration
data_quality
reconciliation
performance
```

## 20.3 Test Cases

Examples:

```text
test_null_transaction_amount
test_negative_transaction_amount
test_unknown_card_id
test_duplicate_transaction_id
test_high_transaction_value
test_customer_history_preservation
test_account_history_preservation
test_merchant_previous_value
```

---

# 21. Standard Abbreviation Dictionary

Use the following approved abbreviations throughout the project.

| Abbreviation | Full Form |
|---|---|
| adf | Azure Data Factory |
| adls | Azure Data Lake Storage |
| dbw | Databricks Workspace |
| sql | SQL Server |
| sqldb | SQL Database |
| st | Storage Account |
| rg | Resource Group |
| kv | Key Vault |
| evh | Event Hub |
| evhns | Event Hubs Namespace |
| mon | Monitor |
| law | Log Analytics Workspace |
| appi | Application Insights |
| logic | Logic App |
| vnet | Virtual Network |
| nsg | Network Security Group |
| snet | Subnet |
| pe | Private Endpoint |
| id | Managed Identity |
| cr | Container Registry |
| apim | API Management |
| mlw | Machine Learning Workspace |
| pl | Pipeline |
| ls | Linked Service |
| ds | Dataset |
| tr | Trigger |
| nb | Notebook |
| job | Job |
| cl | Cluster |
| dim | Dimension |
| fact | Fact |
| agg | Aggregate |
| dq | Data Quality |
| fr | Fraud Rule |
| usp | Stored Procedure |
| vw | View |
| fn | Function |
| pk | Primary Key |
| fk | Foreign Key |
| uq | Unique Constraint |
| ck | Check Constraint |
| ix | Index |
| ws | Power BI Workspace |
| sm | Semantic Model |
| rpt | Report |
| dash | Dashboard |
| mcp | Model Context Protocol |
| dev | Development |
| tst | Testing |
| prd | Production |
| cin | Central India |
| sin | South India |

---

# 22. Real-Time Naming Convention Rules

The following rules must be followed when creating new resources.

## Rule 1 – Every Resource Must Have a Purpose

Resource names must explain what the resource is used for.

Avoid:

```text
storage1
factory2
database_new
test123
```

Preferred:

```text
stfinsightdevcin01
adf-finsight-dev-cin-01
sqldb-finsight-dev-banking
```

## Rule 2 – Environment Must Be Identifiable

DEV, TST, and PRD must be distinguishable.

Never use a development resource for production workloads.

## Rule 3 – Use Approved Resource Prefixes

Every resource must use the approved resource-type prefix where applicable.

## Rule 4 – Follow Azure Naming Restrictions

Before deployment, validate:

- Minimum and maximum length.
- Supported characters.
- Global uniqueness.
- Naming restrictions.
- Case sensitivity.
- Reserved keywords where applicable.

## Rule 5 – Use Meaningful Dataset Names

Avoid names such as:

```text
table1
data2
output_final
```

Use:

```text
customers
transactions
settlements
fact_transactions
dim_customer
```

## Rule 6 – Never Include Secrets

Do not include:

- Passwords.
- Access keys.
- Tokens.
- Connection strings.
- Personal information.

## Rule 7 – Avoid Unnecessary Abbreviations

Use commonly accepted abbreviations only.

## Rule 8 – Keep Names Stable

Once deployed, avoid unnecessary renaming of production resources because resource renaming may require recreation or changes to dependent services.

## Rule 9 – Maintain Naming Documentation

All newly introduced resources must be documented.

## Rule 10 – Use Automated Validation

Validate naming conventions through:

- Bicep deployment checks.
- Python validation scripts.
- GitHub Actions.
- Code reviews.

---

# 23. Final FinSight Resource Naming Inventory

The following is the proposed initial resource inventory.

| Resource | DEV Name | Purpose |
|---|---|---|
| Resource Group | rg-finsight-dev-cin-data | Resource grouping |
| Storage Account | stfinsightdevcin01 | Data Lake |
| Data Factory | adf-finsight-dev-cin-01 | Orchestration |
| Databricks | dbw-finsight-dev-cin-01 | Data processing |
| SQL Server | sql-finsight-dev-cin-01 | Relational database |
| SQL Database | sqldb-finsight-dev-banking | Banking source data |
| Key Vault | kv-finsight-dev-cin-01 | Secrets |
| Event Hubs | evhns-finsight-dev-cin-01 | Streaming |
| Monitor | mon-finsight-dev-cin-01 | Monitoring |
| Log Analytics | law-finsight-dev-cin-01 | Centralized logs |
| Logic App | logic-finsight-dev-cin-alerts | Notifications |
| Virtual Network | vnet-finsight-dev-cin-01 | Networking |
| Container Registry | crfinsightdev01 | Container images |
| API Management | apim-finsight-dev-cin-01 | API governance |
| Application Insights | appi-finsight-dev-cin-01 | Application monitoring |
| Managed Identity | id-finsight-dev-adf | Secure authentication |

Additional resources such as private endpoints, DNS zones, network security groups, Unity Catalog objects, and Power BI workspaces will be created according to deployment requirements.

The inventory is a naming baseline, not a claim that every optional resource must be provisioned.

---

# 24. Naming Convention Validation Checklist

Before creating or deploying any resource, verify the following.

- [ ] Project identifier is correct.
- [ ] Resource prefix is correct.
- [ ] Environment is included where appropriate.
- [ ] Region code is correct.
- [ ] Instance number is assigned.
- [ ] Resource name follows Azure restrictions.
- [ ] Global uniqueness is checked where required.
- [ ] No spaces or unsupported characters.
- [ ] No credentials or sensitive information.
- [ ] Naming is consistent with existing resources.
- [ ] Resource is documented.
- [ ] Naming is validated before deployment.

---

# 25. Final Naming Convention Standard

FinSight adopts a standardized, environment-aware, resource-specific naming convention based on common enterprise Azure Data Engineering practices.

The naming strategy provides:

- Consistency across Azure services.
- Clear resource identification.
- Environment separation.
- Improved operational management.
- Better troubleshooting.
- Simplified automation.
- Easier CI/CD implementation.
- Improved governance.
- Long-term maintainability.

**All newly created Azure resources, pipelines, databases, tables, notebooks, scripts, configurations, and monitoring components must follow this document.**

---

**Project:** FinSight – Azure Data Platform  
**Document Owner:** FinSight Data Engineering Team  
**Document Type:** Technical Standards and Guidelines  
**Status:** Initial Standard