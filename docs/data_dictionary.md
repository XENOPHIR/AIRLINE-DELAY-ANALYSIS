# Data dictionary

Source data of the AIRLINE-DELAY-ANALYSIS project: what each column means, how the numbers are defined and which issues are known.

## Source

- **Publisher:** Bureau of Transportation Statistics (BTS), U.S. Department of Transportation
- **Dataset:** Airline On-Time Statistics and Delay Causes ([download page](https://www.transtats.bts.gov/ot_delay/OT_DelayCause1.asp))
- **Selection:** all carriers, all airports, January 2019 to December 2025
- **Downloaded:** 8 December 2026
- **Files in `data/raw/`**, kept exactly as downloaded:
  - `Airline_Delay_Cause.csv`: the data
  - `Download_Column_Definitions.xlsx`: official column definitions from BTS

## Grain and size

- **One row** = one airline at one arrival airport in one month.
- **Unique key:** `year` + `month` + `carrier` + `airport`. The file has no duplicates on this key.
- **Size:** 161,415 rows, 21 columns, 84 months, 26 airline codes, 393 airports.
- **Coverage:** domestic flights of the U.S. airlines that report on-time data to BTS (at least 0.5% of domestic scheduled passenger revenue), plus their branded codeshare partners, which BTS has included since 2018.

## Definitions

- **Arriving flights** (`arr_flights`): all scheduled arrivals, including cancelled and diverted flights.
- **On time:** the flight arrived less than 15 minutes after its scheduled arrival time.
- **Delayed** (`arr_del15`): the flight arrived 15 minutes or more after its scheduled time.
- **On-time flights** (derived): `arr_flights − arr_del15 − arr_cancelled − arr_diverted`. Checked: never negative in this file.
- **Delay minutes** (`arr_delay` and the five cause columns) count only the delayed flights.
- **Delay causes:** for each delayed flight the airline reports one of five cause categories. When several causes apply, the flight and its minutes are split between them in proportion to the minutes, so the cause counts (`*_ct`) have decimals.

| Cause | Columns | Meaning |
| --- | --- | --- |
| Air carrier | `carrier_ct`, `carrier_delay` | Within the airline's control: maintenance, crew, aircraft cleaning, baggage loading, fueling |
| Extreme weather | `weather_ct`, `weather_delay` | Severe weather, actual or forecast, that delays or prevents a flight, such as a hurricane, blizzard or tornado |
| National Aviation System (NAS) | `nas_ct`, `nas_delay` | Non-extreme weather, airport operations, heavy traffic and air traffic control |
| Security | `security_ct`, `security_delay` | Terminal evacuation, re-boarding after a security breach, broken screening equipment, long screening lines |
| Late-arriving aircraft | `late_aircraft_ct`, `late_aircraft_delay` | The previous flight of the same aircraft arrived late |

Cause definitions follow BTS: [Understanding the Reporting of Causes of Flight Delays and Cancellations](https://www.bts.gov/topics/airlines-and-airports/understanding-reporting-causes-flight-delays-and-cancellations).

## Columns

All counts and minutes are whole numbers, written with two decimals in the CSV (for example `62.00`). Only the cause counts have real fractions.

| Column | Type | Description | Notes |
| --- | --- | --- | --- |
| `year` | Whole number | Year, YYYY | 2019–2025 |
| `month` | Whole number | Month, 1–12 | |
| `carrier` | Text, 2 characters | Airline code assigned by U.S. DOT | 26 codes |
| `carrier_name` | Text, up to 41 characters | Airline name | See [Notes on airlines](#notes-on-airlines) |
| `airport` | Text, 3 characters | Arrival airport code | 393 airports |
| `airport_name` | Text, up to 70 characters | Airport as `City, ST: Airport name` | Every row follows this pattern, so city and state can be split out |
| `arr_flights` | Whole number | Scheduled arrivals, including cancelled and diverted flights | |
| `arr_del15` | Whole number | Arrivals 15 minutes or more late | Empty in some rows, see known issues |
| `carrier_ct` | Decimal, 2 places | Delayed arrivals caused by the airline | Prorated count |
| `weather_ct` | Decimal, 2 places | Delayed arrivals caused by extreme weather | Prorated count |
| `nas_ct` | Decimal, 2 places | Delayed arrivals caused by the National Aviation System | Prorated count |
| `security_ct` | Decimal, 2 places | Delayed arrivals caused by security | Prorated count |
| `late_aircraft_ct` | Decimal, 2 places | Delayed arrivals caused by a late-arriving aircraft | Prorated count |
| `arr_cancelled` | Whole number | Cancelled flights | |
| `arr_diverted` | Whole number | Diverted flights | |
| `arr_delay` | Whole number | Total arrival delay of the delayed flights, in minutes | Never negative here, although the BTS definition mentions negative values for early arrivals |
| `carrier_delay` | Whole number | Delay minutes caused by the airline | |
| `weather_delay` | Whole number | Delay minutes caused by extreme weather | |
| `nas_delay` | Whole number | Delay minutes caused by the National Aviation System | |
| `security_delay` | Whole number | Delay minutes caused by security | |
| `late_aircraft_delay` | Whole number | Delay minutes caused by a late-arriving aircraft | |

## Known data quality issues

Found by profiling the raw file. The file itself is not changed; the rules are applied when the data is loaded into SQL Server.

| Issue | Rows | Rule |
| --- | --- | --- |
| A row has an airline, an airport and a month but no numbers at all; mostly 2020 | 294 | Remove |
| `arr_del15` is empty although the row has flights; all its cause counts and minutes are 0 | 243 | Treat as 0 |
| `arr_delay` differs from the sum of the five cause minutes by more than one minute, by up to 1,633 minutes. 12 of the rows are Southwest in September–November 2025, the rest are single rows of Frontier, United, Delta, CommuteAir and Air Wisconsin; 6,270 minutes in total, 0.001% of all delay minutes | 20 | Keep. Cause shares are calculated from the five cause columns, so they are not affected |
| One airline code has two names over time (C5, EV) | 2 codes | Use the latest name |
| One airport code has different names over time | 33 airports | Use the latest name |

## Notes on airlines

- Since 2018 BTS also publishes branded codeshare partners, such as Piedmont, Horizon and GoJet. That is why the file has up to 26 airlines per year, not only the 17 largest reporting ones.
- AA, AS, DL, HA and UA are named "... Network" in the file, but their numbers are the airline's own flights: American had 947 thousand arrivals in 2019. Regional partners such as Envoy Air and SkyWest are separate rows, so no flight is counted twice.
- Six airlines stopped reporting during the period: Peninsula Airways (KS, last month October 2019), Trans States (AX) and Compass (CP, April 2020), ExpressJet (EV, September 2020), Empire (EM, January 2021) and Air Wisconsin (ZW, April 2025).

## Clean tables in SQL Server (dw schema)

Built by `sql/05_load_dw_tables.sql` from `raw.delay_cause` and checked by `sql/06_quality_checks.sql`.

| Table | One row = | Key | Main columns | Rows |
| --- | --- | --- | --- | --- |
| `dw.fact_delay` | one airline at one airport in one month | `month_date` + `carrier` + `airport` | the 18 numeric columns of the source, plus `on_time_flights` | 161,121 |
| `dw.dim_date` | one day, 2019-01-01 to 2025-12-31 | `calendar_date` | `year`, `quarter`, `month`, `month_name`, `month_short`, `year_month` | 2,557 |
| `dw.dim_airline` | one airline | `carrier` | `airline_name` | 26 |
| `dw.dim_airport` | one airport | `airport` | `airport_name`, `city`, `state`, `full_name` | 393 |

Rules applied while loading:

- Rows without numbers are removed (294 rows), and an empty `arr_del15` becomes 0 (243 rows).
- `month_date` is the first day of the month. It links the monthly facts to the daily calendar.
- `on_time_flights` is a computed column: `arr_flights − arr_del15 − arr_cancelled − arr_diverted`.
- Airline and airport names are the latest names of each code. The word "Network" is removed from AA, AS, DL, HA and UA, because their numbers are the airlines' own flights.
- `airport_name` from the source is split into `city`, `state` and the airport's own name; the source text is kept in `full_name`.
- Counts and minutes are stored as whole numbers (INT), cause counts as DECIMAL(9,2).

## Targets file

- **File:** `data/targets/airline_targets.xlsx`. Sheet `Targets` holds the Excel table `Targets`; sheet `About` explains the rule.
- **Grain:** one row per airline, 26 rows. The same target applies to every year.
- **Rule:** 80% of flights on time for every airline. An airline that was above 80% in 2019 gets its own 2019 on-time rate, rounded to a whole percent: Hawaiian 88%, Delta 85%, Empire and Horizon 82%, Endeavor and Compass 81%.
- **Status:** illustrative values made for this project, not official targets of the airlines.

| Column | Type | Description |
| --- | --- | --- |
| `carrier` | Text, 2 characters | Airline code, the key to the BTS data |
| `airline` | Text | Latest airline name in the BTS data |
| `on_time_target` | Decimal | Target share of on-time flights, for example 0.80 = 80% |
