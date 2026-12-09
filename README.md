# AIRLINE-DELAY-ANALYSIS

Power BI analysis of US airline on-time performance and delay causes, built on official data from the Bureau of Transportation Statistics (BTS) with SQL Server as the data store.

**Status:** complete. Report: [powerbi/AIRLINE-DELAY-ANALYSIS.pbix](powerbi/AIRLINE-DELAY-ANALYSIS.pbix) · PDF version: [docs/AIRLINE-DELAY-ANALYSIS-report.pdf](docs/AIRLINE-DELAY-ANALYSIS-report.pdf) · Presentation: [docs/AIRLINE-DELAY-ANALYSIS-presentation.pptx](docs/AIRLINE-DELAY-ANALYSIS-presentation.pptx)

![Overview page of the report](images/overview.png)

---

## Key insights

1. **Punctuality has not returned to the pre-pandemic level.** In 2025, 76.4% of flights arrived on time: 2.6 percentage points (pp) below 2019 (79.0%) and the lowest of the seven years, although there were 4% fewer flights than in 2019. Delayed flights were also late for longer: 74 minutes on average, up from 70.
2. **Almost every airline misses its target.** Only 1 of 21 airlines met its on-time target in 2025 (Mesa Airlines, +0.0 pp), down from 8 of 21 in 2023. PSA Airlines (69.0%), GoJet (69.3%) and Frontier (70.7%) were the least punctual; Hawaiian (81.9%) and Horizon (81.1%) the most.
3. **Knock-on delays are the largest cause.** In 2019–2025, aircraft arriving late from a previous flight caused 39% of all delay minutes, the airlines' own causes (carrier) 35%, the air traffic system (NAS) 20% and extreme weather 6%. The airline-controlled share differs widely: in 2025 it ranged from 62% at Hawaiian to about 20% at Envoy and GoJet.
4. **Busy airports are not the most delayed.** Among the 113 airports with at least 10,000 arrivals in 2025, airport size and delay rate are not related (correlation −0.07). The highest delay rates were at Orlando Sanford (36.0%), Washington National (27.3%), West Palm Beach (27.2%) and Newark (26.8%); the lowest at Kahului (12.0%) and Lihue (12.6%) in Hawaii and at Salt Lake City (15.1%).
5. **Summer and December are the hardest months.** Over 2019–2025 the delay rate peaks in June and July (23.8%) and December (20.7%) and is lowest from September to November (about 15%). Cancellations peak in March and April only because of the 2020 pandemic; without 2020 they are highest in January and February (3.3% and 2.7%).

**What this suggests for operations managers** (an interpretation of the data, not a tested cause): larger time buffers between flights of the same aircraft in June, July and December would target the largest cause, knock-on delays; and high delay rates at single airports call for airport-level analysis, because traffic volume alone does not explain them.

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

## Report

Three pages of 1280 × 720 px in one style: cyan, white and black. The Year slicer on the Airlines and Airports pages is synced between the pages and set to 2025.

| Page | Questions | Visuals |
| --- | --- | --- |
| Overview | 1, 5 | 2025 KPI cards, monthly on-time rate against the target, delay and cancellation rate by month, summary by year, airline slicer |
| Airlines | 2, 3 | Airlines ranked by on-time rate with the gap to the target, delay minutes by cause for each airline |
| Airports | 4 | Delay rate by airport (10,000+ flights), flights against delay rate with a trend line |

![Airlines page](images/airlines.png)

![Airports page](images/airports.png)

## Data model

![Data model in Power BI](images/data_model.png)

A star schema imported from the `dw` layer in SQL Server. The fact table `fact_delay` (one row per airline, airport and month) has one-to-many relationships with `dim_airline`, `dim_airport` and `dim_date`, all with single filter direction. `dim_date` is a daily calendar marked as the date table. The on-time targets come from Excel and are merged into `dim_airline` in Power Query. The fact table is hidden in the report view, so every filter comes from a dimension and every number from a measure.

## Measures

20 DAX measures in the table `_Measures`. The full code is in [docs/measures.md](docs/measures.md).

| Group | Measures |
| --- | --- |
| Volume | Flights, On-time flights, Delayed flights, Cancelled flights |
| Rates | On-time rate, Delay rate, Cancellation rate |
| Delay minutes | Delay minutes, Avg delay per delayed flight |
| Causes | Carrier, Late aircraft, NAS, Weather and Security delay min; Cause delay min; Airline-controlled share |
| Year over year | On-time rate LY, On-time rate change (pp) |
| Targets | On-time target (weighted by flights), Target gap (pp) |

The totals were reconciled across all layers: the raw file, SQL Server and Power BI all give 49,001,937 arriving flights for 2019–2025.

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

## How to open

- **Just look:** open the PDF in `docs/` or see the screenshots above.
- **Explore:** install the free [Power BI Desktop](https://learn.microsoft.com/en-us/power-bi/fundamentals/desktop-get-the-desktop) (Windows) and open `powerbi/AIRLINE-DELAY-ANALYSIS.pbix`. The data is imported into the file, so it opens without SQL Server.
- **Rebuild from the source:** create the database with the scripts in `sql/`, then choose Home → Refresh in Power BI. The connection expects a local SQL Server (`localhost`) with the database `AIRLINE_DELAY_DW`.

## Tools

SQL Server 2025 and SSMS 22 · Power BI Desktop (Power Query, DAX) · Excel · Git and GitHub

## Repository structure

```
AIRLINE-DELAY-ANALYSIS/
├── data/
│   ├── raw/          BTS files as downloaded
│   └── targets/      illustrative on-time targets (Excel)
├── docs/             data dictionary, DAX measures, report as PDF, presentation
├── images/           report screenshots and the model diagram
├── powerbi/          Power BI report and its theme
└── sql/              database scripts 01–06
```
