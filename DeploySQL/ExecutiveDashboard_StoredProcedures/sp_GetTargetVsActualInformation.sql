USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_GetTargetVsActualInformation]
    @FromDate DATE = NULL,
    @ToDate DATE = NULL,
    @PlantID INT = 1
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
            CAST(0 AS DECIMAL(18,2)) AS ActualValue,
            CAST(0 AS DECIMAL(18,2)) AS TargetValue
        WHERE 1 = 0;
        RETURN;
    END;

    -- This chart always shows the full financial year (Apr-Mar) that @ToDate
    -- falls in, regardless of the FromDate/ToDate range the dashboard filter
    -- is set to - so @FromDate is intentionally not used for filtering here.
    DECLARE @FYStartDate DATE = CASE WHEN MONTH(@ToDate) >= 4 THEN DATEFROMPARTS(YEAR(@ToDate), 4, 1) ELSE DATEFROMPARTS(YEAR(@ToDate) - 1, 4, 1) END;
    DECLARE @FYEndExclusive DATE = DATEADD(YEAR, 1, @FYStartDate);

    DECLARE @MonthlyTargetKWH DECIMAL(18,2) = 0;

    SELECT TOP (1) @MonthlyTargetKWH = ISNULL(MonthlyTargetKWH, 0)
    FROM dbo.tblEnergyTargetMst
    WHERE PlantID = @PlantID
    ORDER BY UpdatedOn DESC;

    ;WITH Months(MonthOffset) AS
    (
        SELECT 0
        UNION ALL
        SELECT MonthOffset + 1 FROM Months WHERE MonthOffset < 11
    ),
    MonthList AS
    (
        SELECT DATEADD(MONTH, MonthOffset, @FYStartDate) AS MonthStartDate
        FROM Months
    ),
    Readings AS
    (
        SELECT
            CAST(E.ReadingDateTime AS DATE) AS ReadingDate,
            E.ReadingDateTime,
            (CASE WHEN E.KWH_Chiller_1_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_1_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_Chiller_2_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_2_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_Chiller_3_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_3_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_CHWS_Pumps_Fans_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_CHWS_Pumps_Fans_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_Heat_Pump_1_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_1_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_Heat_Pump_2_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_2_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_HWS_Pumps_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_Pumps_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_HWS_SEC_PUMP_Blk_1_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_1_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_HWS_SEC_PUMP_Blk_2_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_2_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_HWS_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_value), 0) ELSE 0 END) +
            (CASE WHEN E.KWH_Lighting_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Lighting_value), 0) ELSE 0 END) AS TotalKWH
        FROM dbo.tblEMDDetails E
        WHERE E.ReadingDateTime >= @FYStartDate
          AND E.ReadingDateTime < @FYEndExclusive
    ),
    -- Energy per day = (day's last reading - day's first reading), floored at 0.
    -- Summing every 15-minute delta within a day (the previous approach) fully
    -- counts a transient bad reading that dips then recovers as manufactured
    -- consumption, since the recovery half of the glitch is a large positive
    -- delta with nothing to net it against. Using only the day's two endpoint
    -- readings makes a mid-day glitch invisible unless it happens to land on
    -- the very first or last reading of the day.
    DailyBounds AS
    (
        SELECT
            ReadingDate,
            TotalKWH,
            ROW_NUMBER() OVER (PARTITION BY ReadingDate ORDER BY ReadingDateTime ASC) AS RowAsc,
            ROW_NUMBER() OVER (PARTITION BY ReadingDate ORDER BY ReadingDateTime DESC) AS RowDesc
        FROM Readings
    ),
    DailyConsumption AS
    (
        SELECT
            ReadingDate,
            CASE
                WHEN MAX(CASE WHEN RowDesc = 1 THEN TotalKWH END) >= MAX(CASE WHEN RowAsc = 1 THEN TotalKWH END)
                THEN MAX(CASE WHEN RowDesc = 1 THEN TotalKWH END) - MAX(CASE WHEN RowAsc = 1 THEN TotalKWH END)
                ELSE 0
            END AS DailyKWH
        FROM DailyBounds
        GROUP BY ReadingDate
    ),
    MonthlyConsumption AS
    (
        SELECT
            DATEFROMPARTS(YEAR(ReadingDate), MONTH(ReadingDate), 1) AS MonthStartDate,
            SUM(DailyKWH) AS ActualValue
        FROM DailyConsumption
        GROUP BY DATEFROMPARTS(YEAR(ReadingDate), MONTH(ReadingDate), 1)
    )
    SELECT
        FORMAT(ML.MonthStartDate, 'MMM yyyy') AS MonthName,
        CAST(ISNULL(MC.ActualValue, 0) AS DECIMAL(18,2)) AS ActualValue,
        CAST(@MonthlyTargetKWH AS DECIMAL(18,2)) AS TargetValue
    FROM MonthList ML
    LEFT JOIN MonthlyConsumption MC ON MC.MonthStartDate = ML.MonthStartDate
    ORDER BY ML.MonthStartDate
    -- RECOMPILE: this statement has no #temp table to force fresh cardinality
    -- estimates, so a plan cached from one date range's selectivity can be
    -- catastrophically wrong for another (measured: a stale cached plan took
    -- 17s for a query that runs in 50ms with a plan compiled for its own
    -- parameters). The extra compile cost per call is a few ms - worth it to
    -- eliminate that cliff on a widget that runs once per user action.
    OPTION (MAXRECURSION 20, RECOMPILE);
END
GO
