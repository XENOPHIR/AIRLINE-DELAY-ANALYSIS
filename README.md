# AIRLINE-DELAY-ANALYSIS

Power BI analysis of US airline on-time performance and delay causes, built on official data from the Bureau of Transportation Statistics (BTS) with SQL Server as the data store.

**Status:** in progress.

---

## Business questions

- **Audience:** airline operations managers who compare punctuality with competitors and look for the causes of delays.
- **Scope:** US domestic flights of reporting airlines, full years 2019–2025, monthly data from the BTS.
- **Targets:** illustrative on-time targets in a separate Excel file (assumed values, not official).

The report answers five questions:

1. **Trend.** How has on-time performance changed from 2019 to 2025, and has it returned to the pre-pandemic level?
2. **Airlines.** Which airlines are the most and the least punctual, and how far is each from its on-time target?
3. **Causes.** What causes delays, and what share of delay minutes is within the airline's control?
4. **Airports.** Which airports have the highest delay rates, and is it only the busiest ones?
5. **Seasonality.** In which months are delays and cancellations most frequent?

## Data

- **Source:** Bureau of Transportation Statistics (BTS), [Airline On-Time Statistics and Delay Causes](https://www.transtats.bts.gov/ot_delay/OT_DelayCause1.asp), downloaded on 8 December 2026.
- **Selection:** all carriers and all airports, January 2019 to December 2025.
- **Size:** 161,415 rows; one row = one airline at one arrival airport in one month.
- **Raw files:** `data/raw/`, kept exactly as downloaded.
- **Columns, definitions and known issues:** [docs/data_dictionary.md](docs/data_dictionary.md).
- **Targets:** `data/targets/airline_targets.xlsx`, illustrative on-time targets: 80% for every airline, or its own 2019 level if that was higher.

## Database

SQL Server database `AIRLINE_DELAY_DW` with two layers:

- `raw`: the BTS file exactly as downloaded (`raw.delay_cause`, every column as text).
- `dw`: the clean star schema that Power BI reads: `fact_delay` (one row per airline, airport and month) with the dimensions `dim_date`, `dim_airline` and `dim_airport`.

To rebuild it, run the scripts in `sql/` in order:

| Script | What it does |
| --- | --- |
| `01_create_database.sql` | Creates the database and the `raw` and `dw` schemas |
| `02_create_raw_tables.sql` | Creates the raw table |
| `03_load_raw_data.sql` | Loads the CSV with BULK INSERT (change the file path first) |
| `04_create_dw_tables.sql` | Creates the star schema tables with keys |
| `05_load_dw_tables.sql` | Fills the star schema from the raw layer with the rules from the data dictionary |
| `06_quality_checks.sql` | Compares totals between the layers and runs data tests; every row must show OK |
