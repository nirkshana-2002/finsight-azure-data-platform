::: {align="center"}
# 💹 FinSight Azure Data Platform

### An end-to-end, secure, scalable data platform for trusted financial insights

**Ingest • Process • Govern • Analyze • Automate**

![Azure](https://img.shields.io/badge/Cloud-Microsoft%20Azure-0078D4?logo=microsoftazure&logoColor=white)
![Data
Engineering](https://img.shields.io/badge/Discipline-Data%20Engineering-2563EB)
![Architecture](https://img.shields.io/badge/Architecture-Medallion-7C3AED)
![Processing](https://img.shields.io/badge/Processing-Batch%20%26%20Streaming-0F766E)
![Status](https://img.shields.io/badge/Status-Project%20Blueprint-orange)
:::

------------------------------------------------------------------------

## 📌 Project at a glance

**FinSight** is an Azure-based data engineering platform designed to
bring data from multiple operational and external sources into a
centralized, governed data environment. It aims to transform raw data
into reliable, analytics-ready datasets and make business insights
available through Power BI.

The platform is designed around the **Medallion Architecture (Bronze,
Silver, Gold)** and supports scheduled batch processing, incremental
ingestion, and streaming or near-real-time data scenarios. It also
incorporates operational monitoring, security and governance controls,
CI/CD, and an AI-powered data engineering assistant connected through
**Model Context Protocol (MCP) servers**.

> **Project status:** This README describes the intended solution scope
> and target capabilities. Individual services, integrations, controls,
> and deployment steps should be marked as implemented only after they
> have been configured and validated in the project environment.

## 🎯 Objectives

-   Establish a centralized Azure data platform for integrating data
    from multiple sources.
-   Automate full and incremental ingestion to reduce manual effort and
    unnecessary reloads.
-   Support batch and streaming/near-real-time data ingestion according
    to source requirements.
-   Organize data into Bronze, Silver, and Gold layers with clear
    processing responsibilities.
-   Deliver clean, deduplicated, validated, business-ready datasets.
-   Preserve data history where required and support reliable
    incremental upserts.
-   Improve query and processing performance using Delta Lake
    optimization techniques.
-   Provide governed, secure access to trusted data for analytics and
    reporting.
-   Automate deployment and operational workflows across environments.
-   Monitor pipelines, jobs, platform health, and data readiness against
    the agreed SLA.
-   Introduce an AI assistant that helps authorized users monitor,
    investigate, and discover data-platform information using
    MCP-connected tools.

## 🧰 Technology stack

  -----------------------------------------------------------------------
  Technology / Service                Role in FinSight
  ----------------------------------- -----------------------------------
  **Microsoft Azure**                 Cloud foundation and platform
                                      services

  **Azure Data Lake Storage Gen2      Centralized landing and lake
  (ADLS Gen2)**                       storage for Bronze, Silver, and
                                      Gold data

  **Azure Data Factory (ADF)**        Data ingestion, pipeline
                                      orchestration, scheduling, and
                                      dependency management

  **Azure Databricks**                Distributed data engineering, Spark
                                      transformations, and Delta Lake
                                      processing

  **Azure SQL**                       Relational source data and/or
                                      operational data store, as
                                      applicable

  **Azure Event Hubs**                Event streaming and real-time data
                                      ingestion

  **Azure Logic Apps**                Workflow integration,
                                      notifications, and
                                      application/process automation

  **Delta Lake**                      ACID transactions, MERGE, schema
                                      handling, time travel, and table
                                      optimization

  **Unity Catalog**                   Centralized data governance,
                                      permissions, discovery, and lineage

  **Power BI**                        Dashboards, reporting, and business
                                      analytics

  **GitHub**                          Source control, collaboration, pull
                                      requests, and CI/CD workflows

  **Azure Key Vault**                 Secure storage and management of
                                      secrets, keys, and credentials

  **Microsoft Entra ID / Managed      Authentication and authorization
  Identity**                          between users, services, and
                                      resources

  **Azure Monitor**                   Platform health, metrics, alerts,
                                      and operational monitoring

  **Log Analytics**                   Centralized log querying and
                                      troubleshooting

  **Spark UI**                        Investigation of Spark job
                                      execution and performance
                                      bottlenecks

  **AI assistant + MCP servers**      Controlled natural-language access
                                      to approved monitoring, metadata,
                                      and operational tools
  -----------------------------------------------------------------------

*The final service selection, integration pattern, licensing, and
deployment topology are subject to architecture and client approval.*

## 🏗️ High-level architecture

``` mermaid
flowchart TB
    subgraph SRC["1. Data Sources"]
        SQL["Azure SQL / Databases"]
        API["REST APIs"]
        FILES["CSV / JSON / Cloud Files"]
        EVENTS["Event Producers"]
    end

    subgraph ING["2. Ingestion & Orchestration"]
        ADF["Azure Data Factory"]
        EH["Azure Event Hubs"]
        LA["Azure Logic Apps"]
    end

    subgraph LAKE["3. Azure Data Lake Storage Gen2"]
        BR["🥉 Bronze — Raw"]
        SI["🥈 Silver — Cleansed & Validated"]
        GO["🥇 Gold — Curated & Business-ready"]
        BR --> SI --> GO
    end

    subgraph PROC["4. Processing"]
        DBX["Azure Databricks"]
        DELTA["Spark + Delta Lake"]
        DBX --> DELTA
    end

    subgraph CONSUME["5. Analytics & Consumption"]
        PBI["Power BI"]
        USERS["Business & Data Users"]
    end

    subgraph GOV["6. Security, Governance & Operations"]
        UC["Unity Catalog"]
        KV["Key Vault"]
        ID["Entra ID / Managed Identity"]
        MON["Azure Monitor + Log Analytics"]
        GIT["GitHub CI/CD"]
    end

    subgraph AI["7. AI-assisted Operations"]
        ASSIST["FinSight AI Assistant"]
        MCP["Approved MCP Servers / Tools"]
        ASSIST <--> MCP
        MCP --> ADF
        MCP --> DBX
        MCP --> MON
        MCP --> UC
    end

    SQL --> ADF
    API --> ADF
    FILES --> ADF
    EVENTS --> EH
    LA --> ADF
    EH --> BR
    ADF --> BR
    BR --> DBX
    DBX --> SI
    DBX --> GO
    GO --> PBI
    PBI --> USERS

    UC -. governance .-> BR
    UC -. governance .-> SI
    UC -. governance .-> GO
    KV -. secrets .-> ADF
    KV -. secrets .-> DBX
    ID -. identity .-> ADF
    ID -. identity .-> DBX
    ADF -. telemetry .-> MON
    DBX -. telemetry .-> MON
    GIT -. deployment .-> ADF
    GIT -. deployment .-> DBX
```

### Data flow summary

1.  **Source connectivity:** Connect to approved databases, REST APIs,
    files, and event producers.
2.  **Ingestion:** Use ADF for scheduled and metadata-driven ingestion;
    use Event Hubs for streaming scenarios.
3.  **Raw landing:** Preserve source data in the Bronze layer with
    suitable source and ingestion metadata.
4.  **Transformation:** Use Databricks and Spark to cleanse,
    standardize, deduplicate, validate, and enrich data.
5.  **Curated data:** Publish trusted, modeled datasets to Silver and
    Gold Delta tables.
6.  **Consumption:** Expose approved Gold-layer data to Power BI and
    other authorized consumers.
7.  **Operations:** Monitor executions, logs, failures, data quality,
    and SLA readiness.
8.  **AI assistance:** Let authorized users ask natural-language
    questions through the AI assistant, which invokes only approved MCP
    tools and actions.

## 🥉🥈🥇 Medallion data architecture

  -----------------------------------------------------------------------
  Layer                   Purpose                 Typical activities /
                                                  contents
  ----------------------- ----------------------- -----------------------
  **Bronze --- Raw**      Retain source-aligned   Raw
                          data                    CSV/JSON/API/database
                                                  extracts, ingestion
                                                  timestamp, source
                                                  identifier, batch/run
                                                  ID, replay support

  **Silver --- Refined**  Create reliable,        Type casting, null
                          standardized data       handling,
                                                  standardization,
                                                  deduplication,
                                                  validation, joins,
                                                  quarantine handling,
                                                  conforming

  **Gold --- Curated**    Serve business and      Aggregations, business
                          analytics needs         rules, fact and
                                                  dimension models,
                                                  reporting-ready tables,
                                                  KPI datasets
  -----------------------------------------------------------------------

**Design principles**

-   Keep raw data traceable and apply an agreed retention policy.
-   Make processing repeatable and safe to retry wherever possible.
-   Separate technical metadata from business data.
-   Capture rejected or invalid records with useful failure reasons.
-   Promote data between layers only after the required validation
    succeeds.

## ⚙️ Core platform capabilities

### 1. Ingestion and orchestration

-   Connect to Azure SQL, REST APIs, cloud storage, and other approved
    sources.
-   Support CSV, JSON, and agreed structured or semi-structured formats.
-   Provide full-load and incremental-load patterns.
-   Use watermark columns or keys to identify changed records.
-   Drive reusable pipelines from configuration/metadata rather than
    creating one pipeline per table wherever practical.
-   Support scheduled batch and streaming/near-real-time ingestion
    patterns.
-   Manage dependencies, retries, error handling, and failure
    notifications.

### 2. Data transformation and quality

-   Clean and standardize values, data types, and column names.
-   Handle nulls, invalid records, duplicates, and schema changes
    according to agreed rules.
-   Support SCD Type 1, Type 2, and Type 3 where required by dimensional
    history needs.
-   Use Delta Lake `MERGE` for inserts, updates, and upserts.
-   Apply joins and business transformations to create integrated
    datasets.
-   Validate data against agreed completeness, uniqueness, validity, and
    reconciliation rules.
-   Route rejected records to a quarantine location for investigation.

### 3. Delta Lake performance and reliability

-   Use Delta transaction capabilities for reliable table operations.
-   Apply `OPTIMIZE` and appropriate file-size management.
-   Use `VACUUM` according to approved retention and recovery policies.
-   Evaluate liquid clustering or other supported layout optimizations
    for query patterns.
-   Use Time Travel for approved audit and recovery scenarios.
-   Investigate slow Spark stages, shuffle overhead, skew, and join
    strategies through Spark UI.

### 4. Data modeling and analytics

-   Build fact and dimension models aligned to business reporting
    requirements.
-   Publish curated Gold-layer tables for Power BI.
-   Define and document KPI logic, metric ownership, and refresh
    expectations.
-   Validate reporting datasets against source totals and agreed
    business rules.

### 5. Governance and security

-   Use Unity Catalog for centralized data access management, discovery,
    and lineage.
-   Apply least-privilege access and role-based permissions.
-   Protect PII and PCI-related data using approved column masking and
    row filters.
-   Use Microsoft Entra ID and Managed Identity wherever supported.
-   Store credentials and application secrets in Azure Key Vault.
-   Avoid hard-coded secrets in notebooks, source code, pipeline
    definitions, and configuration files.
-   Audit access and operational actions according to organizational
    policy.

### 6. CI/CD and engineering practices

-   Use GitHub for version control of code, notebooks, scripts, and
    configuration.
-   Follow a feature-branch and pull-request review process.
-   Promote validated changes through Development, Testing/QA, UAT (if
    required), and Production.
-   Keep environment-specific configuration separate from application
    logic.
-   Use deployment approvals and rollback/recovery procedures
    appropriate to production risk.

## 🤖 AI assistant with MCP server integration

FinSight includes a planned AI-powered assistant that uses **MCP (Model
Context Protocol) servers** to connect natural-language requests to
approved platform tools.

### Intended use cases

  -----------------------------------------------------------------------
  Use case                            Example user request
  ----------------------------------- -----------------------------------
  ADF monitoring                      "Show me today's failed ADF
                                      pipeline runs."

  Databricks monitoring               "Which Databricks job took longer
                                      than usual?"

  Log investigation                   "Summarize the latest errors for
                                      the customer ingestion pipeline."

  Data discovery                      "Find the schema and description of
                                      the Gold customer table."

  Lineage exploration                 "Which upstream datasets feed this
                                      reporting table?"

  Troubleshooting                     "Help investigate why the
                                      incremental load failed."

  Operational assistance              "Show the status of the daily data
                                      readiness workflow."
  -----------------------------------------------------------------------

### MCP integration principles

-   Connect only to approved MCP servers and explicitly allow-listed
    tools.
-   Authenticate users and enforce authorization at the tool and data
    levels.
-   Use least-privilege access; separate read-only tools from
    write/execute tools.
-   Require explicit approval for sensitive or production-changing
    operations.
-   Keep credentials and tokens outside model prompts and
    assistant-visible responses.
-   Log tool invocations, user identity, outcomes, and approvals.
-   Treat retrieved logs, metadata, and other tool output as untrusted
    data.
-   Do not allow the assistant to bypass platform security, governance,
    or deployment controls.

**Important:** The assistant is intended to support engineering teams;
it does not replace production monitoring, incident procedures, code
review, or human approval.

## 📈 Monitoring, reliability & SLA

The platform is intended to provide operational visibility across
ingestion, transformation, and consumption.

-   Monitor ADF pipeline status, activity failures, duration, and
    retries.
-   Monitor Databricks job status, execution duration, and failed tasks.
-   Centralize relevant diagnostic logs in Log Analytics.
-   Use Azure Monitor metrics, alerts, and dashboards for platform
    health.
-   Investigate Spark performance using Spark UI.
-   Capture data quality outcomes and rejected-record counts.
-   Notify the responsible support group when agreed failure conditions
    occur.

### Target data-readiness objective

**Proposed target: required processing and reporting datasets ready by
6:00 AM.**

The client and delivery team must confirm the time zone, business-day
calendar, source availability assumptions, downstream refresh
expectations, and the exact definition of "ready" before this is treated
as an operational SLA.

## 🧭 Environments and naming conventions

Use consistent resource and component names across environments. The
examples below are proposed conventions and should be checked against
Azure service-specific naming rules and availability.

### Azure resource examples

  --------------------------------------------------------------------------------------------------
  Resource                Development example                  Production example
  ----------------------- ------------------------------------ -------------------------------------
  Data Factory            `adf-finsight-dev-centralindia-01`   `adf-finsight-prod-centralindia-01`

  Storage account         `stfinsightdevind01`                 `stfinsightprodind01`

  Key Vault               `kv-finsight-dev-01`                 `kv-finsight-prod-01`
  --------------------------------------------------------------------------------------------------

> Azure Storage Account names allow only lowercase letters and numbers,
> are 3--24 characters long, and must be globally unique. Hyphens are
> not permitted.

### ADF component prefixes

  Component             Prefix   Example
  --------------------- -------- --------------------------------
  Pipeline              `pl_`    `pl_customer_incremental_load`
  Dataset               `ds_`    `ds_sql_customer_source`
  Linked Service        `ls_`    `ls_adls_gen2`
  Trigger               `tr_`    `tr_customer_daily`
  Data Flow             `df_`    `df_customer_standardization`
  Activity              `ac_`    `ac_copy_customer_data`
  Parameter             `p_`     `p_load_date`
  Variable              `v_`     `v_record_count`
  Integration Runtime   `ir-`    `ir-selfhosted-prod`

## 📁 Suggested repository structure

Adapt this structure to the actual implementation and deployment
approach.

``` text
FinSight/
│
├── README.md
├── docs/
│   ├── architecture/
│   ├── data-dictionary/
│   ├── runbooks/
│   └── decisions/
│
├── adf/
│   ├── pipeline/
│   ├── dataset/
│   ├── linkedService/
│   ├── trigger/
│   └── integrationRuntime/
│
├── databricks/
│   ├── notebooks/
│   │   ├── bronze/
│   │   ├── silver/
│   │   └── gold/
│   ├── src/
│   ├── jobs/
│   └── tests/
│
├── data-quality/
│   ├── rules/
│   └── validation/
│
├── infrastructure/
│   ├── modules/
│   └── environments/
│
├── mcp/
│   ├── servers/
│   ├── tool-definitions/
│   └── policies/
│
├── powerbi/
│   ├── reports/
│   └── semantic-models/
│
├── config/
│   ├── dev/
│   ├── qa/
│   └── prod/
│
└── .github/
    └── workflows/
```

## 🚀 Delivery roadmap

1.  **Foundation and design** --- confirm source systems, environments,
    networking, identity, storage layout, and architecture.
2.  **Core ingestion** --- establish ADLS Gen2, ADF connectivity,
    reusable ingestion patterns, metadata configuration, and watermarks.
3.  **Lakehouse processing** --- implement Bronze/Silver/Gold
    transformations, Delta MERGE, data quality, and quarantine handling.
4.  **Modeling and consumption** --- deliver fact/dimension models, Gold
    datasets, and Power BI reporting.
5.  **Governance and security** --- configure Unity Catalog,
    permissions, masking, row filters, Key Vault, and managed
    identities.
6.  **Operations and optimization** --- implement monitoring, alerts,
    retries, performance tuning, and SLA measurement.
7.  **CI/CD and release** --- implement GitHub workflows, code review,
    environment promotion, and production deployment controls.
8.  **AI + MCP enablement** --- connect approved MCP servers, implement
    assistant use cases, and validate security and audit controls.

## ✅ Definition of done

A platform capability should not be considered complete until:

-   The functionality is implemented and deployed to the intended
    environment.
-   Positive, negative, retry, and recovery scenarios have been tested
    as appropriate.
-   Data outputs have been reconciled against agreed business rules.
-   Security permissions and sensitive-data protections have been
    validated.
-   Monitoring, logging, and operational ownership are in place.
-   Technical documentation and support/runbook information are
    available.
-   Required client review and acceptance have been completed.

## 📝 Decisions and client confirmations

The following items need confirmation during detailed design:

-   Final source-system inventory, connectivity, owners, and data
    volumes.
-   Which sources require batch, streaming, or near-real-time
    processing.
-   Required formats, schemas, schema-evolution rules, and data
    contracts.
-   Watermark fields, delete-handling strategy, and incremental-load
    behavior per source.
-   SCD requirements and business definitions for historical changes.
-   PII/PCI classification, masking rules, row-level access, and
    retention policies.
-   Delta Time Travel and `VACUUM` retention settings.
-   Environment strategy, deployment approvals, and
    infrastructure-as-code approach.
-   Power BI reports, KPIs, audiences, and refresh schedules.
-   The 6:00 AM readiness SLA definition, time zone, calendar, and
    escalation process.
-   Failure notification channels, support ownership, and incident
    response process.
-   Approved AI assistant use cases, MCP servers, tool permissions, and
    human approval requirements.

## 🔐 Security reminder

Never commit credentials, access keys, connection strings, tokens,
certificates, customer PII, or PCI data to GitHub. Use Key Vault or an
approved secret-management mechanism, managed identities where
supported, and environment-specific access controls.

## 📚 Documentation

-   [Azure Data Factory
    documentation](https://learn.microsoft.com/azure/data-factory/)
-   [Azure Data Lake Storage Gen2
    documentation](https://learn.microsoft.com/azure/storage/blobs/data-lake-storage-introduction)
-   [Azure Databricks
    documentation](https://learn.microsoft.com/azure/databricks/)
-   [Delta Lake documentation](https://docs.delta.io/)
-   [Unity Catalog
    documentation](https://learn.microsoft.com/azure/databricks/data-governance/unity-catalog/)
-   [Azure Event Hubs
    documentation](https://learn.microsoft.com/azure/event-hubs/)
-   [Azure Monitor
    documentation](https://learn.microsoft.com/azure/azure-monitor/)
-   [Microsoft Model Context Protocol
    overview](https://modelcontextprotocol.io/introduction)

------------------------------------------------------------------------

::: {align="center"}
**FinSight --- Turning governed data into trusted insights.**

*Build reliably. Govern responsibly. Deliver insight.*
:::