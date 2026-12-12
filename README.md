# 🏗️ Sales Data Warehouse: Snowflake + dbt

An end-to-end data warehouse built on **Snowflake** and transformed with **dbt**, following the **Medallion Architecture** (Bronze → Silver → Gold).

Raw data from two source systems (**CRM** and **ERP**) is ingested, cleaned and standardized, then modeled into a **star schema** ready for analytics and BI.

---

## 📐 Architecture

```mermaid
flowchart LR
    subgraph Sources
        CRM[CRM files]
        ERP[ERP files]
    end

    subgraph Snowflake["Snowflake · SALES_DB"]
        B[(BRONZE<br/>raw data)]
        S[(SILVER<br/>cleaned & standardized)]
        G[(GOLD<br/>star schema)]
    end

    CRM --> B
    ERP --> B
    B -->|dbt| S
    S -->|dbt| G
    G --> BI[BI / Analytics]
```

| Layer | Schema | Materialization | Purpose |
|---|---|---|---|
| **Bronze** | `BRONZE` | Tables (loaded as-is) | Raw data exactly as received from the source systems. Never modified. |
| **Silver** | `SILVER` | Views | Cleaning, deduplication, type casting, standardization. |
| **Gold** | `GOLD` | Tables | Business-ready dimensions and fact tables (star schema). |

---

## 🔗 Data Lineage

Generated with `dbt docs`:

```
BRONZE                      SILVER                      GOLD
──────                      ──────                      ────
CRM_CUST_INFO     ──►  stg_CRM_CUST_INFO     ─┐
ERP_CUST_AZ12     ──►  stg_ERP_CUST_AZ12     ─┼──►  dim_customers ──┐
ERP_LOC_A101      ──►  stg_ERP_LOC_A101      ─┘                     │
                                                                    ├──►  fact_sales
CRM_PRD_INFO      ──►  stg_CRM_PRD_INFO      ─┐                     │
ERP_PX_CAT_G1V2   ──►  stg_ERP_PX_CAT_G1V2   ─┴──►  dim_products  ──┤
                                                                    │
CRM_SALES_DETAILS ──►  stg_CRM_SALES_DETAILS ───────────────────────┘
```

> 📸 *Add a screenshot of the dbt lineage graph here:* `![Lineage](docs/lineage.png)`

---

## 🧱 Data Model (Gold Layer)

The Gold layer is a **star schema** with one fact table and two dimensions.

### `dim_customers`
Customer master data, combining CRM customer info with ERP demographics and location.

| Source models | Description |
|---|---|
| `stg_CRM_CUST_INFO` · `stg_ERP_CUST_AZ12` · `stg_ERP_LOC_A101` | One row per customer, with a surrogate key |

### `dim_products`
Current product catalog, enriched with category data. Historical product versions are filtered out (`prd_end_dt IS NULL`).

| Column | Description |
|---|---|
| `product_key` | Surrogate key |
| `product_id` | Source product ID |
| `product_number` | Product key used to join with sales |
| `product_name` | Product name |
| `category_id`, `category`, `subcategory` | Product hierarchy |
| `maintenance` | Maintenance flag |
| `cost` | Product cost |
| `product_line` | Product line |
| `start_date` | Product start date |

### `fact_sales`
Sales transactions, one row per order line, linked to `dim_products` and `dim_customers` through their surrogate keys.

---

## 🛠️ Tech Stack

| Tool | Role |
|---|---|
| **Snowflake** | Cloud data warehouse |
| **dbt (dbt-snowflake)** | Transformations, testing, documentation, lineage |
| **SQL** | Transformation logic |

---

## 📁 Project Structure

```
sales_warehouse/
├── dbt_project.yml
├── macros/
│   └── generate_schema_name.sql     # custom schema names (SILVER / GOLD)
├── models/
│   ├── bronze/
│   │   └── sources.yml              # source definitions
│   ├── silver/
│   │   ├── stg_CRM_CUST_INFO.sql
│   │   ├── stg_CRM_PRD_INFO.sql
│   │   ├── stg_CRM_SALES_DETAILS.sql
│   │   ├── stg_ERP_CUST_AZ12.sql
│   │   ├── stg_ERP_LOC_A101.sql
│   │   ├── stg_ERP_PX_CAT_G1V2.sql
│   │   └── schema.yml               # Silver tests
│   └── gold/
│       ├── dimensions/
│       │   ├── dim_customers.sql
│       │   └── dim_products.sql
│       ├── facts/
│       │   └── fact_sales.sql
│       └── schema.yml               # Gold tests
└── tests/                           # singular (custom SQL) tests
```

---

## ✅ Data Quality & Testing

Tests run with dbt at every layer, so bad data is caught before it reaches Gold.

- **Generic tests** (`schema.yml`): `unique`, `not_null`, `accepted_values`, `relationships`
- **Referential integrity**: every row in `fact_sales` must match a row in `dim_products` and `dim_customers`
- **Singular tests** (`tests/`): custom business rules written in SQL

```bash
dbt test                        # all tests
dbt test --select silver        # Silver layer only
dbt test --select gold          # Gold layer only
```

---

## 🚀 Getting Started

### Prerequisites
- Snowflake account and a database named `SALES_DB`
- Python 3.9+
- dbt-snowflake

### Setup

```bash
# 1. Clone the repo
git clone <your-repo-url>
cd sales_warehouse

# 2. Create a virtual environment and install dependencies
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install dbt-snowflake

# 3. Configure your Snowflake connection in ~/.dbt/profiles.yml

# 4. Create the schemas in Snowflake
#    CREATE SCHEMA IF NOT EXISTS SALES_DB.BRONZE;
#    CREATE SCHEMA IF NOT EXISTS SALES_DB.SILVER;
#    CREATE SCHEMA IF NOT EXISTS SALES_DB.GOLD;

# 5. Verify the connection
dbt debug
```

### Run the project

```bash
dbt build                  # run models + tests in dependency order
dbt docs generate          # build the documentation
dbt docs serve             # open lineage graph and docs in the browser
```

---

## 💡 Key Takeaways

- Implemented the **Medallion Architecture** with one schema per layer in Snowflake
- Used `ref()` and `source()` so dbt builds the dependency graph and run order automatically
- Overrode `generate_schema_name` to control exactly which schema each layer lands in
- Built a **star schema** with surrogate keys for analytics
- Added automated **data quality tests** at the Silver and Gold layers

---

