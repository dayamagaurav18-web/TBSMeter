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
        SELECT @ToDate = MAX(CAST(ReadingDateTime AS DATE))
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

    SET @FromDate = ISNULL(@FromDate, DATEFROMPARTS(YEAR(@ToDate), MONTH(@ToDate), 1));

    IF @FromDate > @ToDate
    BEGIN
        DECLARE @TemporaryDate DATE = @FromDate;
        SET @FromDate = @ToDate;
        SET @ToDate = @TemporaryDate;
    END;

    DECLARE @MonthlyTargetKWH DECIMAL(18,2) = 0;

    SELECT TOP (1) @MonthlyTargetKWH = ISNULL(MonthlyTargetKWH, 0)
    FROM dbo.tblEnergyTargetMst
    WHERE PlantID = @PlantID
    ORDER BY UpdatedOn DESC;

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
            SUM(CASE WHEN PreviousKWH IS NULL THEN 0 WHEN TotalKWH >= PreviousKWH THEN TotalKWH - PreviousKWH ELSE 0 END) AS DailyKWH
        FROM IntervalConsumption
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
        FORMAT(MonthStartDate, 'MMM yyyy') AS MonthName,
        CAST(ActualValue AS DECIMAL(18,2)) AS ActualValue,
        CAST(@MonthlyTargetKWH AS DECIMAL(18,2)) AS TargetValue
    FROM MonthlyConsumption
    ORDER BY MonthStartDate;
END
GO
