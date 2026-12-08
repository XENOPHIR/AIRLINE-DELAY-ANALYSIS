USE AIRLINE_DELAY_DW;
GO

-- 1. Reconciliation: totals of the raw rows with numbers and of dw.fact_delay must be equal
WITH r AS (
    SELECT COUNT(*)                                                     AS row_count,
           SUM(CAST(arr_flights   AS DECIMAL(12,2)))                    AS arr_flights,
           SUM(ISNULL(CAST(NULLIF(arr_del15, '') AS DECIMAL(12,2)), 0)) AS arr_del15,
           SUM(CAST(arr_cancelled AS DECIMAL(12,2)))                    AS arr_cancelled,
           SUM(CAST(arr_diverted  AS DECIMAL(12,2)))                    AS arr_diverted,
           SUM(CAST(arr_delay     AS DECIMAL(12,2)))                    AS arr_delay
    FROM raw.delay_cause
    WHERE NULLIF(arr_flights, '') IS NOT NULL
),
f AS (
    SELECT COUNT(*)                           AS row_count,
           SUM(CAST(arr_flights   AS BIGINT)) AS arr_flights,
           SUM(CAST(arr_del15     AS BIGINT)) AS arr_del15,
           SUM(CAST(arr_cancelled AS BIGINT)) AS arr_cancelled,
           SUM(CAST(arr_diverted  AS BIGINT)) AS arr_diverted,
           SUM(CAST(arr_delay     AS BIGINT)) AS arr_delay
    FROM dw.fact_delay
)
SELECT c.check_name, c.raw_value, c.dw_value,
       CASE WHEN c.raw_value = c.dw_value THEN 'OK' ELSE 'CHECK' END AS status
FROM r
CROSS JOIN f
CROSS APPLY (VALUES
    ('Rows',             r.row_count,     f.row_count),
    ('Arriving flights', r.arr_flights,   f.arr_flights),
    ('Delayed 15+ min',  r.arr_del15,     f.arr_del15),
    ('Cancelled',        r.arr_cancelled, f.arr_cancelled),
    ('Diverted',         r.arr_diverted,  f.arr_diverted),
    ('Delay minutes',    r.arr_delay,     f.arr_delay)
) AS c (check_name, raw_value, dw_value);

-- 2. Data tests: number of problem rows compared with the expected number
WITH q AS (
    SELECT 'on_time_flights below 0' AS check_name, 0 AS expected, COUNT(*) AS actual
    FROM dw.fact_delay
    WHERE on_time_flights < 0
    UNION ALL
    SELECT 'Cause counts differ from arr_del15 by more than 2', 0, COUNT(*)
    FROM dw.fact_delay
    WHERE ABS(arr_del15 - (carrier_ct + weather_ct + nas_ct + security_ct + late_aircraft_ct)) > 2
    UNION ALL
    SELECT 'Cause minutes differ from arr_delay (known issue)', 20, COUNT(*)
    FROM dw.fact_delay
    WHERE ABS(arr_delay - (carrier_delay + weather_delay + nas_delay + security_delay + late_aircraft_delay)) > 1
    UNION ALL
    SELECT 'Airlines without facts', 0, COUNT(*)
    FROM dw.dim_airline AS a
    WHERE NOT EXISTS (SELECT 1 FROM dw.fact_delay AS f WHERE f.carrier = a.carrier)
    UNION ALL
    SELECT 'Airports without facts', 0, COUNT(*)
    FROM dw.dim_airport AS p
    WHERE NOT EXISTS (SELECT 1 FROM dw.fact_delay AS f WHERE f.airport = p.airport)
    UNION ALL
    SELECT 'Months without facts', 0, COUNT(*)
    FROM (SELECT DISTINCT DATEFROMPARTS(year, month, 1) AS month_date FROM dw.dim_date) AS m
    WHERE NOT EXISTS (SELECT 1 FROM dw.fact_delay AS f WHERE f.month_date = m.month_date)
)
SELECT check_name, expected, actual,
       CASE WHEN expected = actual THEN 'OK' ELSE 'CHECK' END AS status
FROM q;