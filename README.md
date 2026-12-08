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
