# IPRET — End-to-End Loan Tracking Data Warehouse

![Snowflake](https://img.shields.io/badge/Snowflake-29B5E8?style=for-the-badge&logo=snowflake&logoColor=white)
![dbt](https://img.shields.io/badge/dbt-FF694B?style=for-the-badge&logo=dbt&logoColor=white)
![Talend](https://img.shields.io/badge/Talend_Open_Studio_8-FF6D70?style=for-the-badge&logo=talend&logoColor=white)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)

An end-to-end Modern Data Stack pipeline for loan origination and repayment analytics, built for the **EDD (Data Warehouse)** module (**ISTIC — Master 2 MIAGE**). The project ingests **1.45M+ raw records** from Google Drive into **Snowflake** via **Talend Open Studio 8**, transforms and historizes them across **53 modular dbt SQL models** (Bronze / Silver Snowflake Schema / Gold Star Schema) with **200+ automated tests** in **dbt Core & dbt Cloud**, and serves an interactive **Power BI** dashboard.

---

## Executive Dashboard Preview

![IPRET Power BI Dashboard](assets/powerBI_dashboard.png)

* **Portfolio Overview:** Tracks **490,448 loans** totaling **41.61B** in originated loan volume (**4.12%** average interest rate) and **615.27M** in repayments across four payment methods.
* **Dynamic Analytics:** Uses a Power BI **Field Parameter (`Indicateur`)** so users can toggle all charts dynamically between *Total Loan Amount*, *Total Loans*, and *Total Repaid Amount*, paired with cross-filtering across *Borrower Type*, *Region*, *Year*, *Loan Type*, and *Loan Status*.

---

## Architecture Overview

```text
┌──────────────┐     ┌───────────────────────┐     ┌──────────────────────────────────────────────────────────┐     ┌────────────┐
│ Google Drive │────▶│ Talend Open Studio 8  │────▶│                        Snowflake                         │────▶│  Power BI  │
│  (9 CSVs)    │     │  (ipret_ingestion)    │     │                       Database: IPRET                    │     │ Dashboard  │
└──────────────┘     │  • OAuth 2.0 Download │     │                                                          │     └────────────┘
                     │  • Generic File Clean │     │  ┌─────────────┐   ┌──────────────┐   ┌──────────────┐   │
                     │  • 9 Bronze Load Jobs │     │  │   BRONZE    │──▶│    SILVER    │──▶│     GOLD     │   │
                     │  • Master Job (.bat)  │     │  │ Raw Tables  │   │  SCD Type 2  │   │ Star Schema  │   │
                     └───────────────────────┘     │  │ + Staging   │   │  Snapshots   │   │ (Denormalized│   │
                                                   │  │ + Rejects   │   │  Snowflake   │   │  Dims/Facts) │   │
                     ┌───────────────────────┐     │  │ + Geo Seed  │   │  Schema      │   │              │   │
                     │  dbt Core & dbt Cloud │────▶│  └─────────────┘   └──────────────┘   └──────────────┘   │
                     │  • 53 SQL Models      │     └──────────────────────────────────────────────────────────┘
                     │  • 200+ Data Tests    │
                     │  • Docs & Lineage DAG │
                     └───────────────────────┘
```

---

## Tech Stack

| Layer | Technology | Role |
| :--- | :--- | :--- |
| **Source Storage** | Google Drive | Hosts the 9 raw pipe-delimited CSV files |
| **Ingestion (EL)** | Talend Open Studio 8 (`ipret_ingestion`) | Downloads files via OAuth 2.0, runs a reusable Java whitespace/line cleaner, and loads raw tables into `IPRET.BRONZE` |
| **Cloud Data Warehouse** | Snowflake (`IPRET`) | Stores Bronze, Silver, and Gold schemas and executes dbt transformations |
| **Transformation (T)** | dbt Core (`dbt-snowflake`), dbt Fusion & `dbt_utils` | Medallion modeling, incremental rejection tracking, SCD Type 2 snapshots, seeds, tests, and documentation |
| **Orchestration** | `scripts/run_dbt.bat` & dbt Cloud | Automated dependency installation (`dbt deps`), full DAG builds (`dbt build`), and catalog generation (`dbt docs generate`) |
| **Business Intelligence** | Power BI Desktop | Connects to `IPRET.GOLD` Star Schema to visualize loan volume, repayment performance, and borrower profiles |

---

## Repository Structure

```text
ipret/
├── assets/
│   ├── powerBI_dashboard.png        # Final Power BI executive dashboard screenshot
│   ├── powerBI_star_schema.png      # Power BI Star Schema semantic model view
│   └── dbt_lineage_graph.png        # End-to-end dbt Docs lineage DAG
├── dbt_project.yml                  # Project configuration, schema routing, and seed delimiter/types
├── packages.yml                     # dbt-labs/dbt_utils dependency (surrogate keys for rejections)
├── macros/
│   └── generate_schema_name.sql     # Custom schema naming macro (creates clean SILVER & GOLD schemas)
├── models/
│   ├── staging/                     # Bronze source declarations + 30 staging views & incremental reject tables
│   │   ├── _sources.yml             # External Snowflake Bronze source definitions (9 tables)
│   │   ├── schema.yml               # Staging documentation and data quality tests
│   │   ├── _stg_*_deduplicated.sql  # Cleaning, parsing, standardization, and ROW_NUMBER() deduplication
│   │   ├── stg_*.sql                # Validated, cleaned staging views
│   │   └── stg_*_rejected.sql       # Incremental rejection history tables with rejection_id & reason
│   ├── silver/                      # Normalized Snowflake Schema (17 tables + schema.yml)
│   │   ├── dim_*.sql                # 6 reference sub-dims, 4 geo sub-dims, calendar, 2 SCD Type 2 dims
│   │   ├── fact_*.sql               # fact_pret, fact_remboursement, and Silver fact rejection tables
│   │   └── schema.yml               # Silver documentation and referential integrity tests
│   └── gold/                        # Denormalized Star Schema for BI (6 aliased tables + schema.yml)
│       ├── gold_dim_*.sql           # dim_calendar, dim_emprunteur, dim_pret, dim_mode_remboursement
│       ├── gold_fact_*.sql          # fact_pret, fact_remboursement
│       └── schema.yml               # Gold documentation and Star Schema integrity tests
├── seeds/
│   └── file_zone_geographique.csv   # Static French geographic reference (39,200 rows, pipe-delimited)
├── snapshots/
│   ├── snap_emprunteur.sql          # SCD Type 2 snapshot tracking borrower attribute changes
│   └── snap_pret.sql                # SCD Type 2 snapshot tracking loan status and terms changes
├── scripts/
│   └── run_dbt.bat                  # Automated local execution script (dbt deps + dbt build -> logs/)
└── tests/                           # Custom singular tests directory
```

---

## Data Sources, Cleaning Rules & Reconciliation

All 9 external CSV files are ingested as raw `VARCHAR` columns into `IPRET.BRONZE` so ingestion never fails on malformed values; all parsing, standardization, deduplication, and rejection routing happen transparently in dbt with **100% row-level accountability** (zero silent data loss).

| Source | Raw Rows | Key Anomalies Handled in Staging | Staging Clean | Staging Rejected | Silver/Gold Fact Rejected |
| :--- | ---: | :--- | ---: | ---: | ---: |
| `TB_TYPE_PRET.csv` | 5 | Whitespace duplicates & double spaces | 3 | 2 | 0 |
| `TB_STATUT_PRET.csv` | 5 | Whitespace duplicates & extra spaces | 3 | 2 | 0 |
| `TB_TYPE_EMPRUNTEUR.csv` | 7 | Whitespace duplicates & extra spaces | 5 | 2 | 0 |
| `TB_STATUT_EMPRUNTEUR.csv` | 6 | Whitespace duplicates & extra spaces | 4 | 2 | 0 |
| `TB_MODE_REMBOURSEMENT.csv` | 6 | Whitespace duplicates & extra spaces | 4 | 2 | 0 |
| `TB_PERIODICITE_REMBOURSEMENT.csv` | 6 | Whitespace duplicates & extra spaces | 4 | 2 | 0 |
| `TB_EMPRUNTEUR.csv` | 200,000 | Placeholder strings (`''`, `'-'`, `'N/A'`, `'NULL'`), 5-digit postal padding (`LPAD`), missing postal codes | 196,143 | 3,857 | 0 |
| `TB_PRET.csv` | 502,000 | 2,000 exact duplicate `ID_PRET` rows, 5 mixed date formats (`DD/MM/YYYY`, `YYYY-MM-DD`, `DD-MM-YYYY`, `DD.MM.YYYY`, `DD/MM/YY`), currency/percent formatting (`€`, `%`, spaces, commas) | 500,000 | 2,000 | 9,552 *(orphan borrower)* |
| `TB_REMBOURSEMENT.csv` | 750,500 | 5 mixed date formats, currency formatting (`€`, spaces, commas) across total, principal, and interest amounts | 750,500 | 0 | 14,517 *(orphan loan)* |
| `file_zone_geographique.csv` *(Seed)* | 39,200 | Duplicate `(code_commune_postal, code_postal)` rows, single-digit department padding (`01`–`09`), Corsica (`2A`/`2B`) preservation | 36,369 | 2,831 | 0 |

---

## Medallion Layer Details

### 1. Bronze & Staging (`IPRET.BRONZE`)
* **3-Model Pattern per Entity:** Every source table and the geographic seed is processed through `_stg_<entity>_deduplicated` (cleaning + `ROW_NUMBER()`), `stg_<entity>` (valid records), and `stg_<entity>_rejected`.
* **Incremental Rejection History:** Every `*_rejected` model is materialized as `incremental` with `unique_key='rejection_id'` (via `dbt_utils.generate_surrogate_key`), a `rejected_reason` label, and an `Europe/Paris` `rejected_at` timestamp so historical anomalies are preserved across runs without duplication.

### 2. Snapshots & Silver (`IPRET.SILVER` — Normalized Snowflake Schema)
* **SCD Type 2 Historization:** `snap_emprunteur` and `snap_pret` use `strategy='check'` to version historical changes with `dbt_valid_from`, `dbt_valid_to`, and `dbt_scd_id`. Silver dimensions expose `valid_from`, `valid_to`, and `is_current_version` (`1` active, `0` historical).
* **Normalized Snowflake Schema (17 Models):**
  * **Reference Sub-Dimensions (6):** `dim_type_pret`, `dim_statut_pret`, `dim_type_emprunteur`, `dim_statut_emprunteur`, `dim_mode_remboursement`, `dim_periodicite_remboursement`.
  * **Geographic Hierarchy (4):** `dim_country` (1) → `dim_region` (22) → `dim_department` (105) → `dim_postal_code` (6,328).
  * **Calendar (`dim_calendar`):** 4,383 days (`2015-01-01` to `2026-12-31`) with integer `YYYYMMDD` keys and French day/month/quarter/semester attributes.
  * **Historized Dimensions (2):** `dim_emprunteur` (`196,143` rows), `dim_pret` (`500,000` rows).
  * **Facts & Silver Rejections (4):**
    * `fact_pret`: `490,448` valid rows | `fact_pret_rejected`: `9,552` rows (loans tied to borrowers rejected for missing postal codes).
    * `fact_remboursement`: `735,983` valid rows | `fact_remboursement_rejected`: `14,517` rows.

### 3. Gold (`IPRET.GOLD` — Denormalized Star Schema)
Denormalized **Star Schema** tables materialized with clean BI names via `{{ config(alias='...') }}`:

| dbt Model File | Snowflake Table (`IPRET.GOLD`) | Row Count | Description |
| :--- | :--- | ---: | :--- |
| `gold_dim_calendar.sql` | `DIM_CALENDAR` | 3,921 | Calendar scoped to exact min/max fact dates |
| `gold_dim_emprunteur.sql` | `DIM_EMPRUNTEUR` | 196,143 | Denormalized borrower profile + type + status + full French geography |
| `gold_dim_pret.sql` | `DIM_PRET` | 500,000 | Denormalized loan attributes + type + status + repayment periodicity |
| `gold_dim_mode_remboursement.sql` | `DIM_MODE_REMBOURSEMENT` | 4 | Repayment method dimension |
| `gold_fact_pret.sql` | `FACT_PRET` | 490,448 | Loan origination fact table (principal, duration, interest rate, loan count) |
| `gold_fact_remboursement.sql` | `FACT_REMBOURSEMENT` | 735,983 | Repayment fact table (amount paid, capital paid, interest paid, count) |

---

## Data Lineage & Quality Testing

![dbt Lineage Graph](assets/dbt_lineage_graph.png)

Each layer contains a dedicated `schema.yml` documenting models, columns, and all four generic dbt tests (`unique`, `not_null`, `accepted_values`, `relationships`), written using the modern `arguments:` YAML syntax compatible with both **dbt Core 1.10+** and **dbt Fusion**.

* **Latest `dbt build` Summary:** **`200 PASS`** | **`2 WARN`** | **`0 ERROR`**
* **Intentional Non-Blocking Warnings (`severity: warn`):**
  1. `stg_emprunteur.lb_email_emprunteur` (`not_null`): Flags borrowers whose source email contained placeholder values (`-`, `N/A`, `NULL`) without discarding otherwise valid borrower records.
  2. `stg_pret.id_emprunteur` (`relationships`): Flags loans whose borrower was rejected in Staging for a missing postal code; these rows are cleanly isolated in `IPRET.SILVER.FACT_PRET_REJECTED`.

Generate and inspect the interactive documentation and lineage DAG locally:

```bash
dbt docs generate
dbt docs serve
```

---

## Power BI Semantic Model

![Power BI Star Schema](assets/powerBI_star_schema.png)

Power BI Desktop connects directly to `IPRET.GOLD` in Import mode, implementing a clean **Star Schema (Fact Constellation)** with **7 active single-direction `1:*` relationships** and zero fact-to-fact or bi-directional loops:

* **Conformed Dimensions (`Calendar`, `Emprunteur`, `Pret`):** Each filters both `Fact Pret` and `Fact Remboursement` via integer surrogate keys (`ID_DIM_CALENDAR`, `ID_DIM_EMPRUNTEUR`, `ID_DIM_PRET`).
* **Repayment Dimension (`Mode Remboursement`):** Filters `Fact Remboursement` on `ID_DIM_MODE_REMBOURSEMENT`.
* **DAX Layer:** Includes a `Full Name` calculated column, 6 core DAX measures (`Total Loan Amount`, `Total Loans`, `Avg Interest Rate`, `Total Repaid Amount`, `Total Principal Paid`, `Total Interest Paid`), and the disconnected `Indicateur` **Field Parameter** table driving dynamic chart selection.

---

## Getting Started (Local Execution)

### Prerequisites
* Python 3.10+ with a virtual environment (`dbt-env`) and `dbt-snowflake` installed
* Snowflake account with the `IPRET.BRONZE` tables created and populated via the Talend Master Job
* Local `~/.dbt/profiles.yml` configured with profile `ipret` targeting database `ipret` and default schema `bronze`

### Setup & Manual Run

```bash
# 1. Activate virtual environment
..\dbt-env\Scripts\Activate.ps1

# 2. Verify Snowflake connection & install dbt_utils
dbt debug
dbt deps

# 3. Build the entire DAG in dependency order (seed -> staging -> snapshots -> silver -> gold -> tests)
dbt build
```

### Automated Script Run (Windows)
Update the virtual environment path inside `scripts/run_dbt.bat`, then run from `scripts/`:

```cmd
run_dbt.bat
```

The script automatically switches to the project root, runs `dbt deps`, executes `dbt build`, and appends all output to `logs/run_dbt.log`.

---

## dbt Cloud Orchestration

This repository is deployed and verified on **dbt Cloud** (compatible with the **dbt Fusion** engine):
* **Environment:** `prod` targeting Snowflake database `IPRET` (default schema `bronze`)
* **Deploy Job (`pipeline_ipret`):**
  1. `dbt build`
  2. `dbt docs generate`

---

## End-to-End Demo Workflow

1. **Snowflake:** Drop and recreate database `IPRET`, schema `BRONZE`, and the 9 empty Bronze tables.
2. **Google Drive & Local Staging:** Confirm the 9 CSVs are hosted on Drive and clear the local staging directory.
3. **Talend (`ipret_ingestion`):** Execute the exported Master Job `.bat` to download all 9 CSVs and load `IPRET.BRONZE`.
4. **dbt Core (`ipret`):** Run `scripts\run_dbt.bat` (or step through `dbt seed`, `dbt snapshot`, `dbt run`, `dbt test`, `dbt docs generate`, `dbt docs serve`) and present the lineage graph.
5. **dbt Cloud:** Trigger `pipeline_ipret` and confirm identical execution results (`200 PASS, 2 WARN, 0 ERROR`).
6. **Power BI:** Refresh the report connected to `IPRET.GOLD` to display live loan and repayment KPIs.
