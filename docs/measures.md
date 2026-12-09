# DAX measures

All 20 measures live in the table `_Measures` of `powerbi/AIRLINE-DELAY-ANALYSIS.pbix`. Rates are always a ratio of sums (for example, on-time flights ÷ flights in the current filter), never an average of rates, so a big airline or airport weighs more than a small one.

## Volume

```dax
Flights = SUM ( fact_delay[arr_flights] )
On-time flights = SUM ( fact_delay[on_time_flights] )
Delayed flights = SUM ( fact_delay[arr_del15] )
Cancelled flights = SUM ( fact_delay[arr_cancelled] )
```

`on_time_flights` is a computed column in SQL Server: arriving flights minus delayed (15+ minutes), cancelled and diverted flights.

## Rates

```dax
On-time rate = DIVIDE ( [On-time flights], [Flights] )
Delay rate = DIVIDE ( [Delayed flights], [Flights] )
Cancellation rate = DIVIDE ( [Cancelled flights], [Flights] )
```

## Delay minutes

```dax
Delay minutes = SUM ( fact_delay[arr_delay] )
Avg delay per delayed flight = DIVIDE ( [Delay minutes], [Delayed flights] )
```

## Causes (question 3)

```dax
Carrier delay min = SUM ( fact_delay[carrier_delay] )
Weather delay min = SUM ( fact_delay[weather_delay] )
NAS delay min = SUM ( fact_delay[nas_delay] )
Security delay min = SUM ( fact_delay[security_delay] )
Late aircraft delay min = SUM ( fact_delay[late_aircraft_delay] )
Cause delay min = [Carrier delay min] + [Weather delay min] + [NAS delay min]
    + [Security delay min] + [Late aircraft delay min]
Airline-controlled share = DIVIDE ( [Carrier delay min], [Cause delay min] )
```

The share divides by the sum of the five causes, so the cause shares always add up to 100%. For 2019–2025, Cause delay min is 6,270 minutes lower than Delay minutes: the known issue of 20 source rows described in the [data dictionary](data_dictionary.md).

## Year over year (question 1)

```dax
On-time rate LY =
IF ( HASONEVALUE ( dim_date[year] ),
     CALCULATE ( [On-time rate], SAMEPERIODLASTYEAR ( dim_date[calendar_date] ) ) )

On-time rate change (pp) =
IF ( HASONEVALUE ( dim_date[year] )
     && NOT ISBLANK ( [On-time rate LY] )
     && NOT ISBLANK ( [On-time rate] ),
     ( [On-time rate] - [On-time rate LY] ) * 100 )
```

Both measures stay empty for the total row and for 2019, the first year of the data. The check on `[On-time rate]` keeps the change empty when an airline has no flights in a year: without it, an airline that stopped reporting would show a drop of its whole previous rate.

## Targets (question 2)

```dax
On-time target = DIVIDE ( SUMX ( dim_airline, [Flights] * dim_airline[on_time_target] ), [Flights] )
Target gap (pp) = ( [On-time rate] - [On-time target] ) * 100
```

SUMX goes through the airlines one by one, so the target of a group of airlines is weighted by their flights. For a single airline it is that airline's own target from `data/targets/airline_targets.xlsx`.

## Formats

| Measures | Format |
| --- | --- |
| Counts and minutes | Whole number with a thousands separator |
| Rates and shares | Percentage with one decimal |
| Avg delay per delayed flight | Decimal number with one decimal (minutes) |
| On-time rate change (pp), Target gap (pp) | Custom: `+0.0" pp";-0.0" pp";0.0" pp"` |

## Check values (all airlines)

| Year | Flights | On-time rate | Change vs last year | Target | Gap |
| --- | --- | --- | --- | --- | --- |
| 2019 | 8,091,684 | 79.0% | | 80.8% | −1.8 pp |
| 2020 | 5,022,397 | 84.5% | +5.5 pp | 80.7% | +3.8 pp |
| 2021 | 6,311,871 | 81.1% | −3.4 pp | 80.7% | +0.3 pp |
| 2022 | 7,013,508 | 76.7% | −4.4 pp | 80.8% | −4.1 pp |
| 2023 | 7,278,739 | 78.3% | +1.6 pp | 80.8% | −2.5 pp |
| 2024 | 7,546,968 | 78.1% | −0.2 pp | 80.8% | −2.7 pp |
| 2025 | 7,736,770 | 76.4% | −1.7 pp | 80.8% | −4.4 pp |
| Total | 49,001,937 | 78.9% | | 80.8% | −1.9 pp |

The flight totals match the raw file and SQL Server (`sql/06_quality_checks.sql`).
