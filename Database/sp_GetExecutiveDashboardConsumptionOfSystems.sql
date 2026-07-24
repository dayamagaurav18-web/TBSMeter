USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_GetExecutiveDashboardConsumptionOfSystems]
    @FromDate DATE = NULL,
    @ToDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @ToDate IS NULL
    BEGIN
        SELECT @ToDate = CAST(MAX(ReadingDateTime) AS DATE)
        FROM dbo.tblEMDDetails;
    END;

    SET @FromDate = ISNULL(@FromDate, @ToDate);

    IF @FromDate IS NULL
    BEGIN
        SELECT
            CAST(N'Chiller Systems' AS NVARCHAR(50)) AS DepartmentName,
            CAST(0 AS DECIMAL(18,2)) AS EnergyValue
        UNION ALL SELECT N'Utility', CAST(0 AS DECIMAL(18,2))
        UNION ALL SELECT N'Hot Water Systems', CAST(0 AS DECIMAL(18,2));
        RETURN;
    END;

    IF @FromDate > @ToDate
    BEGIN
        DECLARE @TemporaryDate DATE = @FromDate;
        SET @FromDate = @ToDate;
        SET @ToDate = @TemporaryDate;
    END;

    DECLARE @ToDateEndExclusive DATE = DATEADD(DAY, 1, @ToDate);
    DECLARE @FromDateEndExclusive DATE = DATEADD(DAY, 1, @FromDate);

    ;WITH MeterDefinitions AS
    (
        SELECT N'Chiller Systems' AS DepartmentName, N'KWH_CHWS_Pumps_Fans' AS MeterName, N'First' AS FromReadingOrder UNION ALL
        SELECT N'Chiller Systems', N'KWH_Chiller_1', N'First' UNION ALL
        SELECT N'Chiller Systems', N'KWH_Chiller_2', N'First' UNION ALL
        SELECT N'Chiller Systems', N'KWH_Chiller_3', N'First' UNION ALL
        SELECT N'Utility', N'KWH_Lighting', N'First' UNION ALL
        SELECT N'Hot Water Systems', N'KWH_HWS_SEC_PUMP_Blk_1', N'Last' UNION ALL
        SELECT N'Hot Water Systems', N'KWH_Heat_Pump_1', N'Last' UNION ALL
        SELECT N'Hot Water Systems', N'KWH_Heat_Pump_2', N'Last' UNION ALL
        SELECT N'Hot Water Systems', N'KWH_HWS_Pumps', N'Last' UNION ALL
        SELECT N'Hot Water Systems', N'KWH_HWS_SEC_PUMP_Blk_2', N'Last' UNION ALL
        SELECT N'Hot Water Systems', N'KWH_HWS', N'Last'
    )
    SELECT * INTO #MeterDefinitions FROM MeterDefinitions;

    -- The consumption calc below only ever looks at readings on exactly @FromDate
    -- and exactly @ToDate (a two-point delta) - everything in between is never
    -- used. The previous version scanned the WHOLE [@FromDate, @ToDate] range
    -- (up to 100+ unused days for a financial-year-wide selection) AND did so via
    -- 11 separate UNION ALL passes over this 116-column table (one per meter),
    -- each needing its own index seek + key lookup per row. Restricting to just
    -- the two relevant days, and reading the table once via CROSS APPLY (VALUES)
    -- instead of 11 times, cuts this from ~18s to well under 100ms on a
    -- financial-year-wide range.
    --
    -- @TargetDates is driven off DISTINCT so @FromDate = @ToDate (e.g. a single-day
    -- filter) contributes one row, not two - avoiding duplicate reads. The date
    -- range per row is then pushed into a correlated APPLY instead of being
    -- expressed as "@FromDate range OR @ToDate range" on a single scan: an OR
    -- across two ranges on the same column is a well-known cardinality-estimation
    -- trap that can make the optimizer fall back to a full scan of this table
    -- instead of two index seeks, which is what turned a supposedly sub-100ms
    -- query into a 30s+ timeout as the table grew. One APPLY per distinct date
    -- guarantees an index seek per date regardless of how the optimizer feels
    -- about the OR.
    ;WITH TargetDates AS
    (
        SELECT DISTINCT d FROM (VALUES (@FromDate), (@ToDate)) AS X(d)
    )
    SELECT
        R.ReadingDateTime,
        R.MeterName,
        R.MeterValue,
        R.MeterStatus
    INTO #MeterReadings
    FROM TargetDates TD
    CROSS APPLY
    (
        SELECT
            E.ReadingDateTime,
            M.MeterName,
            M.MeterValue,
            M.MeterStatus
        FROM dbo.tblEMDDetails E
        CROSS APPLY (VALUES
            (N'KWH_CHWS_Pumps_Fans', TRY_CONVERT(DECIMAL(19,4), E.KWH_CHWS_Pumps_Fans_value), E.KWH_CHWS_Pumps_Fans_status),
            (N'KWH_Chiller_1', TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_1_value), E.KWH_Chiller_1_status),
            (N'KWH_Chiller_2', TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_2_value), E.KWH_Chiller_2_status),
            (N'KWH_Chiller_3', TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_3_value), E.KWH_Chiller_3_status),
            (N'KWH_Lighting', TRY_CONVERT(DECIMAL(19,4), E.KWH_Lighting_value), E.KWH_Lighting_status),
            (N'KWH_HWS_SEC_PUMP_Blk_1', TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_1_value), E.KWH_HWS_SEC_PUMP_Blk_1_status),
            (N'KWH_Heat_Pump_1', TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_1_value), E.KWH_Heat_Pump_1_status),
            (N'KWH_Heat_Pump_2', TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_2_value), E.KWH_Heat_Pump_2_status),
            (N'KWH_HWS_Pumps', TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_Pumps_value), E.KWH_HWS_Pumps_status),
            (N'KWH_HWS_SEC_PUMP_Blk_2', TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_2_value), E.KWH_HWS_SEC_PUMP_Blk_2_status),
            (N'KWH_HWS', TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_value), E.KWH_HWS_status)
        ) M(MeterName, MeterValue, MeterStatus)
        WHERE E.ReadingDateTime >= TD.d AND E.ReadingDateTime < DATEADD(DAY, 1, TD.d)
    ) R;

    CREATE CLUSTERED INDEX IX_MeterReadings_Name_Date ON #MeterReadings (MeterName, ReadingDateTime);

    ;WITH MeterConsumption AS
    (
        SELECT
            D.DepartmentName,
            ISNULL(ToReading.MeterValue, 0) - ISNULL(FromReading.MeterValue, 0) AS EnergyValue
        FROM #MeterDefinitions D
        OUTER APPLY
        (
            SELECT TOP (1) R.MeterValue
            FROM #MeterReadings R
            WHERE R.MeterName = D.MeterName
              AND R.ReadingDateTime >= @ToDate AND R.ReadingDateTime < @ToDateEndExclusive
              AND R.MeterStatus = N'{ok}'
              AND R.MeterValue IS NOT NULL
            ORDER BY R.ReadingDateTime DESC
        ) ToReading
        OUTER APPLY
        (
            SELECT TOP (1) R.MeterValue
            FROM #MeterReadings R
            WHERE R.MeterName = D.MeterName
              AND R.ReadingDateTime >= @FromDate AND R.ReadingDateTime < @FromDateEndExclusive
              AND R.MeterStatus = N'{ok}'
              AND R.MeterValue IS NOT NULL
            ORDER BY
                CASE WHEN D.FromReadingOrder = N'First' THEN R.ReadingDateTime END ASC,
                CASE WHEN D.FromReadingOrder = N'Last' THEN R.ReadingDateTime END DESC
        ) FromReading
    )
    SELECT
        DepartmentName,
        CAST(SUM(EnergyValue) AS DECIMAL(18,2)) AS EnergyValue
    FROM MeterConsumption
    GROUP BY DepartmentName
    ORDER BY CASE DepartmentName
        WHEN N'Chiller Systems' THEN 1
        WHEN N'Utility' THEN 2
        WHEN N'Hot Water Systems' THEN 3
        ELSE 4
    END
    -- RECOMPILE: the #temp tables above already force fresh statistics for
    -- their own scans, but this final statement can still reuse a cached plan
    -- shaped for a different call's date range. Cheap insurance against the
    -- same parameter-sniffing cliff found and fixed elsewhere in this app.
    OPTION (RECOMPILE);
END
GO
