USE AIRLINE_DELAY_DW;
GO

DROP TABLE IF EXISTS raw.delay_cause;
GO

CREATE TABLE raw.delay_cause (
    year                NVARCHAR(10),
    month               NVARCHAR(10),
    carrier             NVARCHAR(10),
    carrier_name        NVARCHAR(200),
    airport             NVARCHAR(10),
    airport_name        NVARCHAR(200),
    arr_flights         NVARCHAR(30),
    arr_del15           NVARCHAR(30),
    carrier_ct          NVARCHAR(30),
    weather_ct          NVARCHAR(30),
    nas_ct              NVARCHAR(30),
    security_ct         NVARCHAR(30),
    late_aircraft_ct    NVARCHAR(30),
    arr_cancelled       NVARCHAR(30),
    arr_diverted        NVARCHAR(30),
    arr_delay           NVARCHAR(30),
    carrier_delay       NVARCHAR(30),
    weather_delay       NVARCHAR(30),
    nas_delay           NVARCHAR(30),
    security_delay      NVARCHAR(30),
    late_aircraft_delay NVARCHAR(30)
);
GO
