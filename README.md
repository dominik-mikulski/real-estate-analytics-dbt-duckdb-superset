# Real Estate Price Analytics (Poland)

## Overview

End-to-end analytics platform for Polish real estate transaction data sourced from the National Register of Prices (RCN).

The pipeline ingests raw transaction data for flats, buildings, and land plots, applies data quality validation and geographic enrichment, and produces analytical datasets for price trend monitoring and market activity analysis.

The project is designed to answer three core questions: whether a listed price is fair relative to the local market, whether the market is active or stagnant, and which direction prices are trending.

## Architecture

The pipeline follows a four-layer dbt architecture backed by DuckDB, with Apache Superset as the BI layer.

```
Raw Parquet files (RCN + TERC)
        ↓
Staging      — normalisation, data quality flags
        ↓
Intermediate — cleaning, geographic enrichment (TERC join)
        ↓
Marts        — analytical tables with derived metrics
        ↓
Aggregates   — pre-aggregated monthly metrics
        ↓
Apache Superset — dashboards, maps, KPIs
```

## Project Structure

```
real-estate-analytics/
├── data/          # Raw source files (not versioned)
├── dbt/           # dbt project — models, sources, tests
├── notebooks/     # Exploration and profiling
├── superset/      # Docker-based Superset setup
├── .gitignore
└── requirements.txt
```

## Data Sources

| Source | Description |
|---|---|
| RCN | Official Polish property transaction register |
| TERC | Territorial division encoding — voivodeships, counties, municipalities |

## How to Run

**1. Environment setup**

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
```

**2. Set environment variables**

```bash
export DATA_DIR=/path/to/data
export DB_DIR=/path/to/db
```

**3. Run dbt**

```bash
cd dbt/property_prices
dbt debug && dbt run && dbt test
```

**4. Launch Superset**

```bash
cd superset && docker-compose up -d
# Available at http://localhost:8088
```

## Key Concepts Demonstrated

- End-to-end analytical pipeline from raw Parquet files to interactive dashboards
- Layered dbt architecture with consistent data quality flagging across all asset types
- DuckDB as a high-performance local analytical engine with direct Parquet ingestion
- Geographic enrichment using the official TERC registry to resolve administrative units
- Geospatial processing — coordinate reprojection from EPSG:2180 to WGS84
- Dockerised Apache Superset with map layers, time-series trends, and KPI indicators

## Roadmap

- [ ] Monthly aggregate model for flats
- [ ] Price percentile bands (p25 / p50 / p75) per municipality
- [ ] Fair price scoring API
- [ ] Market activity signal (hot / neutral / cold) by area
- [ ] Consumer-facing web interface

---

Dominik Mikulski — Data Engineer & Analytics Lead
[LinkedIn](https://www.linkedin.com/in/dominikmikulski/) | dominik.mikulski@gmail.com