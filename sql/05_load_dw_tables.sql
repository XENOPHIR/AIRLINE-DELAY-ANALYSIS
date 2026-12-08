USE AIRLINE_DELAY_DW;
GO

SET LANGUAGE us_english;

-- CALENDAR - ONE DAY PER ROW [2019-01-01 TO 2025-12-31]
INSERT INTO dw.dim_date (calendar_date, year, quarter, month, month_name, month_short, year_month)
SELECT d.calendar_date,
       YEAR(d.calendar_date),
       CONCAT('Q', DATEPART(QUARTER, d.calendar_date)),
       MONTH(d.calendar_date),
       DATENAME(MONTH, d.calendar_date),
       LEFT(DATENAME(MONTH, d.calendar_date), 3),
       FORMAT(d.calendar_date, 'yyyy-MM')
FROM (
    SELECT DATEADD(DAY, value, CAST('2019-01-01' AS DATE)) AS calendar_date
    FROM GENERATE_SERIES(0, DATEDIFF(DAY, '2019-01-01', '2025-12-31'))
) AS d;

-- AIRLINES
INSERT INTO dw.dim_airline (carrier, airline_name)
SELECT carrier,
       REPLACE(carrier_name, ' Network', '')
FROM (
    SELECT carrier, carrier_name,
           ROW_NUMBER() OVER (PARTITION BY carrier
                              ORDER BY CAST(year AS INT) DESC, CAST(month AS INT) DESC) AS rn
    FROM raw.delay_cause
) AS r
WHERE rn = 1;

-- 4. AIRPORTS
INSERT INTO dw.dim_airport (airport, airport_name, city, state, full_name)
SELECT airport,
       SUBSTRING(airport_name, CHARINDEX(':', airport_name) + 2, 200),   -- after ": "
       LEFT(airport_name, CHARINDEX(':', airport_name) - 5),             -- before ", ST:"
       SUBSTRING(airport_name, CHARINDEX(':', airport_name) - 2, 2),     -- two letters before ":"
       airport_name
FROM (
    SELECT airport, airport_name,
           ROW_NUMBER() OVER (PARTITION BY airport
                              ORDER BY CAST(year AS INT) DESC, CAST(month AS INT) DESC) AS rn
    FROM raw.delay_cause
) AS r
WHERE rn = 1;

-- 5. FACTS
INSERT INTO dw.fact_delay (
    month_date, carrier, airport,
    arr_flights, arr_del15, arr_cancelled, arr_diverted,
    carrier_ct, weather_ct, nas_ct, security_ct, late_aircraft_ct,
    arr_delay, carrier_delay, weather_delay, nas_delay, security_delay, late_aircraft_delay)
SELECT
    DATEFROMPARTS(CAST(year AS INT), CAST(month AS INT), 1),   -- first day of the month
    carrier,
    airport,
    CAST(arr_flights AS DECIMAL(12,2)),
    ISNULL(CAST(NULLIF(arr_del15, '') AS DECIMAL(12,2)), 0),   -- empty arr_del15 = 0
    CAST(arr_cancelled AS DECIMAL(12,2)),
    CAST(arr_diverted AS DECIMAL(12,2)),
    CAST(carrier_ct AS DECIMAL(12,2)),
    CAST(weather_ct AS DECIMAL(12,2)),
    CAST(nas_ct AS DECIMAL(12,2)),
    CAST(security_ct AS DECIMAL(12,2)),
    CAST(late_aircraft_ct AS DECIMAL(12,2)),
    CAST(arr_delay AS DECIMAL(12,2)),
    CAST(carrier_delay AS DECIMAL(12,2)),
    CAST(weather_delay AS DECIMAL(12,2)),
    CAST(nas_delay AS DECIMAL(12,2)),
    CAST(security_delay AS DECIMAL(12,2)),
    CAST(late_aircraft_delay AS DECIMAL(12,2))
FROM raw.delay_cause
WHERE NULLIF(arr_flights, '') IS NOT NULL;                    -- rows without numbers are removed
GO

-- CHECK - EXPECT [2,557 / 26 / 393 / 161,121]
SELECT 'dim_date' AS table_name, COUNT(*) AS row_count FROM dw.dim_date
UNION ALL SELECT 'dim_airline', COUNT(*) FROM dw.dim_airline
UNION ALL SELECT 'dim_airport', COUNT(*) FROM dw.dim_airport
UNION ALL SELECT 'fact_delay',  COUNT(*) FROM dw.fact_delay;
