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
        SELECT @ToDate = MAX(CAST(ReadingDateTime AS DATE))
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

    ;WITH DailyReadings AS
    (
        SELECT
            CAST(E.ReadingDateTime AS DATE) AS ReadingDate,
            E.ReadingDateTime,
            ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_1_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_2_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_3_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_CHWS_Pumps_Fans_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_1_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_2_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_Pumps_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_1_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_2_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_value), 0)
            + ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Lighting_value), 0) AS TotalKWH
        FROM dbo.tblEMDDetails E
        WHERE E.ReadingDateTime >= @FromDate
          AND E.ReadingDateTime < @EndDateExclusive
    ),
    IntervalConsumption AS
    (
        SELECT
            ReadingDate,
            TotalKWH,
            LAG(TotalKWH) OVER (PARTITION BY ReadingDate ORDER BY ReadingDateTime) AS PreviousKWH
        FROM DailyReadings
    ),
    DailyConsumption AS
    (
        SELECT
            ReadingDate,
            SUM(CASE WHEN PreviousKWH IS NULL THEN 0 WHEN TotalKWH >= PreviousKWH THEN TotalKWH - PreviousKWH ELSE 0 END) AS GridValue
        FROM IntervalConsumption
        GROUP BY ReadingDate
    )
    SELECT
        CONVERT(NVARCHAR(10), ReadingDate, 23) AS MonthName,
        CAST(GridValue AS DECIMAL(18,2)) AS GridValue,
        CAST(0 AS DECIMAL(18,2)) AS PreviousGridValue
    FROM DailyConsumption
    ORDER BY ReadingDate;
END
GO
