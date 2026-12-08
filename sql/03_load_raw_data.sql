USE AIRLINE_DELAY_DW;
GO

TRUNCATE TABLE raw.delay_cause;

BULK INSERT raw.delay_cause
FROM 'C:\Users\absol\Documents\Portfolio - Projects\AIRLINE-DELAY-ANALYSIS\data\raw\Airline_Delay_Cause.csv'
WITH (
    FORMAT          = 'CSV', 
    FIRSTROW        = 2,  
    FIELDTERMINATOR = ',',
    ROWTERMINATOR   = '0x0d0a',
    CODEPAGE        = '65001', 
    TABLOCK  
);
GO

-- Check: rows per year must match the file profile
SELECT ISNULL(year, 'TOTAL') AS year, COUNT(*) AS rows_loaded
FROM raw.delay_cause
GROUP BY ROLLUP(year)
ORDER BY year;
