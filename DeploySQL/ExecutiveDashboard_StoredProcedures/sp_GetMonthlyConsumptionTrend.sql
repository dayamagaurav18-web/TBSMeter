USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_GetMonthlyConsumptionTrend]
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @Mode NVARCHAR(10) = N'12M'
AS
BEGIN
    SET NOCOUNT ON;

    IF @ToDate IS NULL
    BEGIN
        SELECT @ToDate = CAST(MAX(ReadingDateTime) AS DATE)
        FROM dbo.tblEMDDetails;
    END;

    IF @ToDate IS NULL
    BEGIN
        SELECT
            CAST('' AS NVARCHAR(20)) AS MonthName,
            CAST(0 AS DECIMAL(18,2)) AS GridValue,
            CAST(0 AS DECIMAL(18,2)) AS PreviousGridValue
        WHERE 1 = 0;
        RETURN;
    END;

    SET @FromDate = ISNULL(@FromDate, DATEADD(DAY, -29, @ToDate));

    IF @FromDate > @ToDate
    BEGIN
        DECLARE @InvalidFromDate DATE = @FromDate;
        SET @FromDate = @ToDate;
        SET @ToDate = @InvalidFromDate;
    END;

    DECLARE @EndDateExclusive DATE = DATEADD(DAY, 1, @ToDate);

    -- Differenced per METER, not on a combined TotalKWH column: if a single
    -- sub-meter's status flips between the day's first and last reading, it
    -- silently contributes 0 to only one side of a combined subtraction, which
    -- corrupts the whole day's total instead of just that meter's share. Unpivoting
    -- into one row per (timestamp, meter) and keeping only {ok} readings lets each
    -- meter be differenced against its OWN first/last valid reading of the day, so
    -- a meter dropping out mid-day only zeroes its own contribution for that day.
    --
    -- Materialized into indexed #temp tables instead of a chained CTE: a pure-CTE
    -- version forces SQL Server to plan the unpivot + two window-function passes as
    -- ONE query against a single cardinality guess, which made even a quick 7-day
    -- dropdown selection (a few thousand unpivoted rows) time out. This is the same
    -- pattern already proven fast on sp_GetExecutiveDashboardCardInformation, which
    -- handles a FULL YEAR of data this way. The clustered index below is ordered
    -- exactly as (ReadingDate, MeterName, ReadingDateTime) - the same partition/order
    -- the window functions need - so ROW_NUMBER can stream off the index instead of
    -- requiring its own separate sort.
    SELECT
        CAST(E.ReadingDateTime AS DATE) AS ReadingDate,
        E.ReadingDateTime,
        V.MeterName,
        V.MeterValue
    INTO #MeterReadings
    FROM dbo.tblEMDDetails E
    CROSS APPLY (VALUES
        ('Chiller_1',          CASE WHEN E.KWH_Chiller_1_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_1_value) END),
        ('Chiller_2',          CASE WHEN E.KWH_Chiller_2_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_2_value) END),
        ('Chiller_3',          CASE WHEN E.KWH_Chiller_3_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_3_value) END),
        ('CHWS_Pumps_Fans',    CASE WHEN E.KWH_CHWS_Pumps_Fans_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_CHWS_Pumps_Fans_value) END),
        ('Heat_Pump_1',        CASE WHEN E.KWH_Heat_Pump_1_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_1_value) END),
        ('Heat_Pump_2',        CASE WHEN E.KWH_Heat_Pump_2_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_2_value) END),
        ('HWS_Pumps',          CASE WHEN E.KWH_HWS_Pumps_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_Pumps_value) END),
        ('HWS_SEC_PUMP_Blk_1', CASE WHEN E.KWH_HWS_SEC_PUMP_Blk_1_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_1_value) END),
        ('HWS_SEC_PUMP_Blk_2', CASE WHEN E.KWH_HWS_SEC_PUMP_Blk_2_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_2_value) END),
        ('HWS',                CASE WHEN E.KWH_HWS_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_value) END),
        ('Lighting',           CASE WHEN E.KWH_Lighting_status = '{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Lighting_value) END)
    ) V(MeterName, MeterValue)
    WHERE E.ReadingDateTime >= @FromDate
      AND E.ReadingDateTime < @EndDateExclusive
      AND V.MeterValue IS NOT NULL;

    CREATE CLUSTERED INDEX IX_MeterReadings_Date_Meter_Time ON #MeterReadings (ReadingDate, MeterName, ReadingDateTime);

    SELECT
        ReadingDate,
        MeterName,
        MeterValue,
        ROW_NUMBER() OVER (PARTITION BY ReadingDate, MeterName ORDER BY ReadingDateTime ASC) AS RowAsc,
        ROW_NUMBER() OVER (PARTITION BY ReadingDate, MeterName ORDER BY ReadingDateTime DESC) AS RowDesc
    INTO #MeterDailyBounds
    FROM #MeterReadings;

    CREATE CLUSTERED INDEX IX_MeterDailyBounds_Date_Meter ON #MeterDailyBounds (ReadingDate, MeterName);

    ;WITH MeterDailyEnergy AS
    (
        SELECT
            ReadingDate,
            MeterName,
            CASE
                WHEN MAX(CASE WHEN RowDesc = 1 THEN MeterValue END) >= MAX(CASE WHEN RowAsc = 1 THEN MeterValue END)
                THEN MAX(CASE WHEN RowDesc = 1 THEN MeterValue END) - MAX(CASE WHEN RowAsc = 1 THEN MeterValue END)
                ELSE 0
            END AS MeterDailyEnergyKWH
        FROM #MeterDailyBounds
        GROUP BY ReadingDate, MeterName
    ),
    DailyConsumption AS
    (
        SELECT
            ReadingDate,
            SUM(MeterDailyEnergyKWH) AS GridValue
        FROM MeterDailyEnergy
        GROUP BY ReadingDate
    )
    SELECT
        CONVERT(NVARCHAR(10), ReadingDate, 23) AS MonthName,
        CAST(GridValue AS DECIMAL(18,2)) AS GridValue,
        CAST(0 AS DECIMAL(18,2)) AS PreviousGridValue
    FROM DailyConsumption
    ORDER BY ReadingDate
    -- RECOMPILE: the #temp tables above already force fresh statistics for
    -- their own scans, but this final statement can still reuse a cached plan
    -- shaped for a different call's date range. Cheap insurance against the
    -- same parameter-sniffing cliff found and fixed elsewhere in this app.
    OPTION (RECOMPILE);
END
GO
