# FinSight – Azure Data Platform Architecture

**Project:** FinSight – Indian Retail Banking Data Platform  
**Cloud Platform:** Microsoft Azure  
**Data Domain:** Indian Retail Banking and Financial Transactions  
**Architecture Pattern:** Modern Lakehouse + Medallion Architecture  
**Processing:** Batch + Streaming  
**Data Type:** Synthetic Banking Data  
**Primary Goal:** Build a secure, scalable, automated, and AI-assisted banking data platform.

---

# 1. Project Overview

FinSight is a modern Azure-based data engineering platform designed to simulate a real-world Indian retail banking data ecosystem.

The platform uses synthetic banking data generated specifically for this project. No actual customer information, personal information, or payment card details are used.

The solution integrates multiple data sources, including relational databases, CSV files, JSON files, and external APIs.

The ingested data is processed using Azure Data Factory, Azure Data Lake Storage Gen2, Azure Databricks, Delta Lake, and Apache Spark.

The platform follows the Medallion Architecture, consisting of:

- Bronze Layer – Raw data ingestion.
- Silver Layer – Cleansed, validated, and transformed data.
- Gold Layer – Business-ready analytical datasets.

The final datasets are consumed through Power BI dashboards and an AI Assistant integrated using MCP (Model Context Protocol) servers.

## 1.1 Business Objectives

The primary objectives are:

1. Build an end-to-end Azure data engineering solution.
2. Integrate multiple banking data sources.
3. Implement full and incremental data ingestion.
4. Implement SCD Type 1, Type 2, and Type 3.
5. Support batch and streaming data processing.
6. Implement automated data quality validation.
7. Identify suspicious and potentially fraudulent transactions.
8. Implement transaction deduplication and quarantine mechanisms.
9. Develop a centralized banking analytics platform.
10. Build Power BI dashboards for business reporting.
11. Integrate an AI Assistant using MCP servers.
12. Implement monitoring, logging, security, and governance.

---

# 2. Technology Stack

| Category | Technology | Purpose |
|---|---|---|
| Cloud | Microsoft Azure | Cloud infrastructure |
| Source Database | Azure SQL Database | Banking relational data |
| Data Lake | Azure Data Lake Storage Gen2 | Centralized storage |
| Orchestration | Azure Data Factory | Pipeline orchestration |
| Processing | Azure Databricks | Data engineering |
| Processing Engine | Apache Spark / PySpark | Distributed processing |
| Storage Format | Delta Lake | Reliable analytical storage |
| Streaming | Azure Event Hubs | Transaction streaming |
| API Integration | Frankfurter API | Foreign exchange rates |
| Analytics | Power BI | Dashboards and reporting |
| Governance | Unity Catalog | Data governance |
| Secrets | Azure Key Vault | Secure credential management |
| Identity | Microsoft Entra ID | Authentication |
| Monitoring | Azure Monitor | Platform monitoring |
| Logging | Log Analytics | Centralized log analysis |
| Automation | Azure Logic Apps | Notifications and workflows |
| Source Control | GitHub | Version control |
| CI/CD | GitHub Actions | Deployment automation |
| AI Integration | MCP Servers | AI-to-platform integration |

---

# 3. High-Level Architecture

The platform follows a source-to-consumption architecture.

## 3.1 Architecture Flow

```mermaid
flowchart TD

    A["Azure SQL Database<br/>Branches, Customers, Accounts,<br/>Cards and Loans"]

    B["ADLS Gen2 Landing<br/>Merchants CSV<br/>Transactions CSV<br/>Settlements JSON"]

    C["Frankfurter API<br/>Foreign Exchange Rates"]

    D["Azure Data Factory<br/>Ingestion and Orchestration"]

    E["Azure Event Hubs<br/>Transaction Streaming"]

    F["ADLS Gen2<br/>BRONZE LAYER<br/>Raw Data"]

    G["Azure Databricks<br/>PySpark Processing"]

    H["ADLS Gen2<br/>SILVER LAYER<br/>Cleaned Delta Tables"]

    I["ADLS Gen2<br/>GOLD LAYER<br/>Business Data Models"]

    J["Power BI<br/>Dashboards and Reporting"]

    K["AI Assistant<br/>MCP Servers"]

    L["Azure Monitor<br/>Log Analytics"]

    A --> D
    B --> D
    C --> D

    D --> F
    F --> G

    B --> E
    E --> G

    G --> H
    H --> I

    I --> J
    I --> K

    D --> L
    E --> L
    G --> L

```

## 3.2 Architecture Explanation

**Step 1 – Source Systems**

Data originates from three primary sources:

- Azure SQL Database.
- ADLS Gen2 landing files.
- Frankfurter external API.

**Step 2 – Data Ingestion**

Azure Data Factory manages the ingestion of relational data, files, and API responses.

It supports:

- Full load.
- Incremental load.
- Watermark-based extraction.
- Parameterized pipelines.
- Metadata-driven ingestion.
- Pipeline execution monitoring.

**Step 3 – Raw Data Storage**

All incoming datasets are stored in the Bronze layer of ADLS Gen2.

Original source data is preserved for traceability and replay.

**Step 4 – Data Processing**

Azure Databricks processes the raw data using PySpark.

Processing includes:

- Schema validation.
- Data cleansing.
- Duplicate detection.
- Null validation.
- Business rule validation.
- SCD implementation.
- Fraud rule evaluation.
- Data standardization.

**Step 5 – Silver Layer**

Validated and cleansed datasets are stored in Delta format.

Invalid records are redirected to quarantine storage.

**Step 6 – Gold Layer**

Business-ready dimensions, facts, and aggregated datasets are created.

**Step 7 – Consumption**

Power BI consumes Gold datasets for banking analytics.

The AI Assistant uses authorized MCP tools to interact with platform services and provide operational insights.

---

# 4. Source Data Architecture

The platform uses the following finalized synthetic datasets.

## 4.1 Azure SQL Database Datasets

These datasets represent the relational banking source system.

| Dataset | Rows | Load Strategy | SCD |
|---|---:|---|---|
| Branches | 8 | Full Load | Not applicable |
| Customers | 2,000 | Incremental | SCD Type 2 |
| Accounts | 3,000 | Incremental | SCD Type 2 |
| Cards | 2,500 | Incremental | SCD Type 1 |
| Loans | 800 | Incremental | As required |

### Branches

Contains banking branch information.

Suggested attributes:

- branch_id
- branch_name
- branch_code
- city
- state
- ifsc_code
- branch_type
- created_at

### Customers

Contains synthetic customer information.

Suggested attributes:

- customer_id
- first_name
- last_name
- date_of_birth
- gender
- email
- phone
- city
- state
- customer_segment
- created_at
- updated_at

### Accounts

Contains customer account information.

Suggested attributes:

- account_id
- customer_id
- branch_id
- account_number
- account_type
- account_status
- account_balance
- currency
- opening_date
- updated_at

### Cards

Contains synthetic debit and credit card information.

Suggested attributes:

- card_id
- customer_id
- account_id
- card_type
- card_status
- card_network
- issue_date
- expiry_date
- updated_at

Card data must use synthetic identifiers and must never contain real cardholder information or sensitive payment credentials.

### Loans

Contains banking loan information.

Suggested attributes:

- loan_id
- customer_id
- account_id
- loan_type
- principal_amount
- interest_rate
- tenure_months
- outstanding_amount
- loan_status
- disbursement_date
- updated_at

## 4.2 ADLS Gen2 File Datasets

| Dataset | Rows | Format | Load Strategy |
|---|---:|---|---|
| Merchants | 300 | CSV | File ingestion, SCD3 |
| Transactions | 100,500 | CSV | File ingestion, later streaming replay |
| Settlements | 5,000 | JSON | File ingestion |

### Merchants

Contains merchant details.

Suggested attributes:

- merchant_id
- merchant_name
- merchant_category
- city
- state
- country
- merchant_status
- updated_at

SCD Type 3 will maintain selected current and previous attribute values.

### Transactions

Contains synthetic retail banking transaction records.

Suggested attributes:

- transaction_id
- account_id
- customer_id
- card_id
- merchant_id
- transaction_amount
- transaction_currency
- transaction_type
- transaction_status
- transaction_timestamp
- transaction_channel
- location
- updated_at

The transaction dataset intentionally contains data quality issues:

- Missing transaction amounts.
- Negative transaction amounts.
- Unknown card IDs.
- Duplicate transaction records.
- Unusually high transaction values.

These records will be used to demonstrate data quality, quarantine, and fraud detection.

### Settlements

Contains transaction settlement information.

Suggested attributes:

- settlement_id
- transaction_id
- merchant_id
- settlement_amount
- settlement_currency
- settlement_status
- settlement_timestamp
- settlement_date

## 4.3 External API

**API:** Frankfurter Foreign Exchange API

Endpoint:

https://api.frankfurter.app/latest?base=USD

Purpose:

- Retrieve foreign exchange rates.
- Support currency conversion.
- Normalize transaction amounts into INR.
- Enable multi-currency reporting.

The API response will be stored in the Bronze layer before transformation.

The processing layer will retain the original currency, exchange rate, rate date, and converted amount.

API ingestion should also handle failures, retries, missing currencies, and rate availability.

---

# 5. Azure Data Lake Storage Architecture

ADLS Gen2 acts as the centralized storage layer.

The storage structure follows the Medallion Architecture.

## 5.1 Container Structure

Recommended containers:

```text
finsight-datalake/
│
├── landing/
│   ├── sql/
│   ├── files/
│   ├── api/
│   └── archive/
│
├── bronze/
│   ├── branches/
│   ├── customers/
│   ├── accounts/
│   ├── cards/
│   ├── loans/
│   ├── merchants/
│   ├── transactions/
│   ├── settlements/
│   └── fx_rates/
│
├── silver/
│   ├── branches/
│   ├── customers/
│   ├── accounts/
│   ├── cards/
│   ├── loans/
│   ├── merchants/
│   ├── transactions/
│   ├── settlements/
│   └── fx_rates/
│
├── gold/
│   ├── dimensions/
│   ├── facts/
│   ├── aggregations/
│   └── reporting/
│
├── quarantine/
│   ├── transactions/
│   ├── customers/
│   ├── accounts/
│   └── other/
│
├── checkpoints/
│   └── streaming/
│
├── metadata/
│   ├── watermarks/
│   ├── schemas/
│   └── pipeline_config/
│
└── logs/
    ├── ingestion/
    ├── transformation/
    └── data_quality/
```

## 5.2 Bronze Layer

Purpose: Preserve raw source data.

Responsibilities:

- Store original source records.
- Maintain source-level traceability.
- Preserve ingestion timestamps.
- Maintain source file information.
- Support historical reprocessing.
- Avoid overwriting raw data.

Recommended metadata columns:

- source_system
- source_file_name
- ingestion_timestamp
- batch_id
- pipeline_run_id
- record_hash

## 5.3 Silver Layer

Purpose: Create trusted and standardized datasets.

Responsibilities:

- Remove duplicate records.
- Validate schemas.
- Handle missing values.
- Apply business rules.
- Normalize data types.
- Standardize currencies and timestamps.
- Implement SCD logic.
- Separate invalid records.

Silver datasets should be stored in Delta format.

## 5.4 Gold Layer

Purpose: Create business-ready datasets.

Responsibilities:

- Build fact tables.
- Build dimension tables.
- Create analytical aggregates.
- Support Power BI reporting.
- Support fraud analytics.
- Provide standardized business metrics.

---

# 6. Data Ingestion Architecture

Azure Data Factory is the primary orchestration service.

## 6.1 SQL Ingestion

Source: Azure SQL Database.

ADF pipelines will extract:

- Branches.
- Customers.
- Accounts.
- Cards.
- Loans.

Load strategy:

| Table | Strategy | Implementation |
|---|---|---|
| Branches | Full | Truncate and reload target snapshot or replace Bronze snapshot |
| Customers | Incremental | Watermark-based extraction |
| Accounts | Incremental | Watermark-based extraction |
| Cards | Incremental | Watermark-based extraction |
| Loans | Incremental | Watermark-based extraction |

For incremental loads, use an `updated_at` watermark.

Maintain the last successfully processed watermark in a metadata control table.

The pipeline should:

1. Read the previous watermark.
2. Extract changed records.
3. Write records into Bronze.
4. Validate ingestion.
5. Update the watermark only after successful processing.

Use overlap or a suitable late-arriving-data strategy to avoid missing updates at watermark boundaries.

## 6.2 File Ingestion

ADF will monitor and process files from the landing location.

Supported formats:

- CSV.
- JSON.

Ingestion responsibilities:

- Detect new files.
- Validate file availability.
- Validate file formats.
- Capture file metadata.
- Move successfully processed files to archive.
- Log ingestion failures.
- Avoid accidental duplicate processing.

## 6.3 API Ingestion

Frankfurter API will be integrated through an ADF Web activity or a suitable HTTP-based ingestion process.

Pipeline:

```text
ADF Pipeline
     |
     v
Call Frankfurter API
     |
     v
Validate API Response
     |
     v
Store JSON in Bronze
     |
     v
Databricks Transformation
     |
     v
Silver FX Rates
```

## 6.4 Metadata-Driven Pipelines

Instead of creating separate hardcoded ingestion logic for every dataset, maintain a metadata configuration table.

Suggested metadata columns:

- source_name
- source_type
- source_object
- target_table
- load_type
- watermark_column
- primary_key
- file_format
- is_active
- last_watermark

ADF will read this metadata and execute parameterized ingestion activities.

---

# 7. Streaming Architecture

The transactions dataset will initially be ingested as a CSV file.

Later, the same synthetic transactions will be replayed through Azure Event Hubs to simulate real-time banking transactions.

## 7.1 Streaming Flow

```mermaid
flowchart TD

    A["Transactions CSV"]
    B["Replay Producer<br/>Python"]
    C["Azure Event Hubs"]
    D["Azure Databricks<br/>Structured Streaming"]
    E["Bronze Streaming Delta"]
    F["Silver Transaction Processing"]
    G["Fraud Detection"]
    H["Gold Analytics"]
    I["Power BI"]

    A --> B
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    G --> H
    H --> I
```

## 7.2 Streaming Responsibilities

- Read transaction events from Event Hubs.
- Parse incoming JSON messages.
- Validate event schemas.
- Handle duplicate events.
- Apply event-time processing.
- Use watermarks for late-arriving events.
- Perform data quality validation.
- Detect suspicious transactions.
- Store processed transactions in Delta Lake.

Streaming checkpoints must be stored in persistent ADLS storage.

The streaming replay should be idempotent and maintain transaction identifiers to avoid duplicate business records.

---

# 8. Data Transformation Architecture

Azure Databricks is the primary data transformation engine.

PySpark will be used to process the datasets.

## 8.1 Transformation Workflow

```text
Bronze Data
    |
    v
Schema Validation
    |
    v
Data Type Standardization
    |
    v
Null Validation
    |
    v
Duplicate Detection
    |
    v
Business Rule Validation
    |
    v
SCD Processing
    |
    v
Fraud Rule Evaluation
    |
    v
Silver Delta Tables
    |
    v
Gold Data Modeling
```

## 8.2 Slowly Changing Dimensions

The platform implements three types of SCD.

### SCD Type 1 – Cards

Purpose: Overwrite existing attribute values.

Example:

Old card status: ACTIVE

New card status: BLOCKED

The existing record is updated with the new status.

No historical version is retained.

### SCD Type 2 – Customers

Purpose: Maintain complete historical changes.

Suggested columns:

- customer_id
- customer_name
- customer_city
- customer_segment
- effective_start_date
- effective_end_date
- is_current
- record_hash

When a tracked attribute changes:

1. Expire the existing current record.
2. Set its effective end date.
3. Set `is_current = false`.
4. Insert a new record.
5. Set `is_current = true`.

### SCD Type 2 – Accounts

The same historical tracking approach will be implemented for accounts.

Examples of tracked changes:

- Account status.
- Account type.
- Account ownership attributes.
- Relevant branch assignments.

### SCD Type 3 – Merchants

Purpose: Maintain current and previous values for selected attributes.

Example:

| Merchant ID | Current City | Previous City |
|---|---|---|
| M001 | Pune | Mumbai |

When the merchant city changes, the previous value is retained in a separate column.

---

# 9. Data Quality Architecture

Data quality is a major component of FinSight.

The platform intentionally includes invalid and suspicious transaction records to test validation mechanisms.

## 9.1 Data Quality Rules

| Rule | Description | Action |
|---|---|---|
| Null Amount | Transaction amount is missing | Quarantine |
| Negative Amount | Transaction amount is negative | Quarantine or review |
| Unknown Card | Card ID does not exist | Quarantine |
| Duplicate Transaction | Transaction ID already exists | Deduplicate |
| High Transaction Value | Amount exceeds configured threshold | Fraud review |
| Invalid Timestamp | Transaction timestamp is invalid | Quarantine |
| Invalid Merchant | Merchant ID does not exist | Quarantine or review |
| Currency Validation | Unsupported currency | Quarantine or review |

## 9.2 Quarantine Architecture

Invalid records must not silently disappear.

They should be stored in a dedicated quarantine location.

Suggested quarantine metadata:

- record_id
- source_dataset
- rejection_reason
- validation_rule
- rejected_timestamp
- batch_id
- pipeline_run_id
- original_record

Example:

```text
Transaction ID: TXN10001
Amount: NULL
Validation Rule: DQ_NULL_AMOUNT
Status: QUARANTINED
```

## 9.3 Data Quality Metrics

Track:

- Total records processed.
- Valid records.
- Invalid records.
- Duplicate records.
- Quarantined records.
- Data quality pass percentage.
- Dataset-level error percentage.

Example:

`DQ Pass Percentage = Valid Records / Total Records * 100`

---

# 10. Fraud Detection Architecture

FinSight will implement rule-based fraud detection using synthetic transaction data.

The objective is to identify unusual transaction patterns.

## 10.1 Fraud Rules

| Rule ID | Rule | Description |
|---|---|---|
| FR001 | High Transaction Value | Transaction exceeds configured threshold |
| FR002 | Multiple Transactions | Unusually frequent transactions |
| FR003 | Unusual Location | Transaction from an unexpected location |
| FR004 | Duplicate Transaction | Repeated transaction identifier |
| FR005 | Invalid Card | Card does not exist in the reference dataset |
| FR006 | Negative Amount | Negative transaction amount |
| FR007 | Suspicious Pattern | Configurable combination of suspicious signals |

Thresholds should be configurable rather than permanently hardcoded.

## 10.2 Fraud Processing

```text
Silver Transactions
       |
       v
Apply Fraud Rules
       |
       v
Calculate Risk Indicators
       |
       v
Assign Risk Category
       |
       v
Store Fraud Results
       |
       v
Gold Fraud Analytics
       |
       v
Power BI Fraud Dashboard
```

## 10.3 Fraud Output

Suggested fields:

- transaction_id
- customer_id
- account_id
- risk_score
- fraud_rule_id
- fraud_reason
- risk_category
- detection_timestamp
- investigation_status

Important: A suspicious transaction is not automatically confirmed fraud. Fraud indicators should be presented as review flags for investigation.

---

# 11. Gold Layer – Data Warehouse Architecture

The Gold layer will follow a dimensional modeling approach.

## 11.1 Dimension Tables

| Dimension | Description |
|---|---|
| dim_customer | Customer details and history |
| dim_account | Account information |
| dim_card | Card information |
| dim_branch | Branch information |
| dim_merchant | Merchant information |
| dim_date | Calendar attributes |
| dim_currency | Currency information |

## 11.2 Fact Tables

| Fact Table | Description |
|---|---|
| fact_transactions | Transaction-level details |
| fact_settlements | Settlement details |
| fact_loans | Loan and repayment-related measures |
| fact_fraud_alerts | Suspicious transaction indicators |
| fact_exchange_rates | Historical exchange rates |

## 11.3 Example Star Schema

```mermaid
flowchart TD

    A["dim_customer"]
    B["dim_account"]
    C["dim_card"]
    D["dim_merchant"]
    E["dim_branch"]
    F["dim_date"]

    G["fact_transactions"]

    A --> G
    B --> G
    C --> G
    D --> G
    E --> G
    F --> G
```

The fact table will contain the relevant dimension keys, transaction identifiers, measures, and audit attributes.

Use surrogate keys for dimensional relationships and maintain the appropriate historical dimension version when resolving SCD Type 2 relationships.

---

# 12. Power BI Architecture

Power BI will be the primary business intelligence and reporting layer.

It will consume curated Gold datasets.

## 12.1 Proposed Dashboards

### Banking Overview Dashboard

- Total customers.
- Total accounts.
- Total transactions.
- Total transaction value.
- Active cards.
- Total loans.
- Outstanding loan amount.

### Transaction Analytics Dashboard

- Daily transaction volume.
- Monthly transaction trends.
- Transaction channel analysis.
- Merchant category analysis.
- City-wise transaction analysis.
- Currency-wise transaction values.

### Fraud Analytics Dashboard

- Total suspicious transactions.
- High-risk transactions.
- Fraud indicators by