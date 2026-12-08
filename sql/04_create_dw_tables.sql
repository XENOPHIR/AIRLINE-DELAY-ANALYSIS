USE AIRLINE_DELAY_DW;
GO

DROP TABLE IF EXISTS dw.fact_delay;
DROP TABLE IF EXISTS dw.dim_date;
DROP TABLE IF EXISTS dw.dim_airline;
DROP TABLE IF EXISTS dw.dim_airport;
GO

CREATE TABLE dw.dim_date (
    calendar_date DATE        NOT NULL PRIMARY KEY,
    year          INT         NOT NULL,
    quarter       CHAR(2)     NOT NULL,   -- Q1..Q4
    month         INT         NOT NULL,   -- 1..12, used for sorting
    month_name    VARCHAR(10) NOT NULL,   -- January
    month_short   CHAR(3)     NOT NULL,   -- Jan
    year_month    CHAR(7)     NOT NULL    -- 2019-01
);

CREATE TABLE dw.dim_airline (
    carrier       NVARCHAR(3)   NOT NULL PRIMARY KEY,
    airline_name  NVARCHAR(100) NOT NULL
);

CREATE TABLE dw.dim_airport (
    airport       NVARCHAR(3)   NOT NULL PRIMARY KEY,
    airport_name  NVARCHAR(100) NOT NULL,   -- Lehigh Valley International
    city          NVARCHAR(50)  NOT NULL,   -- Allentown/Bethlehem/Easton
    state         NCHAR(2)      NOT NULL,   -- PA
    full_name     NVARCHAR(200) NOT NULL    -- name as in the source file
);

CREATE TABLE dw.fact_delay (
    month_date          DATE         NOT NULL REFERENCES dw.dim_date (calendar_date),
    carrier             NVARCHAR(3)  NOT NULL REFERENCES dw.dim_airline (carrier),
    airport             NVARCHAR(3)  NOT NULL REFERENCES dw.dim_airport (airport),
    arr_flights         INT          NOT NULL,
    arr_del15           INT          NOT NULL,
    arr_cancelled       INT          NOT NULL,
    arr_diverted        INT          NOT NULL,
    on_time_flights     AS (arr_flights - arr_del15 - arr_cancelled - arr_diverted),
    carrier_ct          DECIMAL(9,2) NOT NULL,
    weather_ct          DECIMAL(9,2) NOT NULL,
    nas_ct              DECIMAL(9,2) NOT NULL,
    security_ct         DECIMAL(9,2) NOT NULL,
    late_aircraft_ct    DECIMAL(9,2) NOT NULL,
    arr_delay           INT          NOT NULL,
    carrier_delay       INT          NOT NULL,
    weather_delay       INT          NOT NULL,
    nas_delay           INT          NOT NULL,
    security_delay      INT          NOT NULL,
    late_aircraft_delay INT          NOT NULL,
    CONSTRAINT pk_fact_delay PRIMARY KEY (month_date, carrier, airport)
);
GO