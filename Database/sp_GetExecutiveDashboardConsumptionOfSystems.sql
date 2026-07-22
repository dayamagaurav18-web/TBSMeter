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
        SELECT @ToDate = MAX(CAST(ReadingDateTime AS DATE))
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
    ),
    MeterReadings AS
    (
        SELECT E.ReadingDateTime, N'KWH_CHWS_Pumps_Fans' AS MeterName,
            TRY_CONVERT(DECIMAL(19,4), E.KWH_CHWS_Pumps_Fans_value) AS MeterValue,
            E.KWH_CHWS_Pumps_Fans_status AS MeterStatus
        FROM dbo.tblEMDDetails E
        WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_Chiller_1', TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_1_value), E.KWH_Chiller_1_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_Chiller_2', TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_2_value), E.KWH_Chiller_2_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_Chiller_3', TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_3_value), E.KWH_Chiller_3_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_Lighting', TRY_CONVERT(DECIMAL(19,4), E.KWH_Lighting_value), E.KWH_Lighting_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_HWS_SEC_PUMP_Blk_1', TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_1_value), E.KWH_HWS_SEC_PUMP_Blk_1_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_Heat_Pump_1', TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_1_value), E.KWH_Heat_Pump_1_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_Heat_Pump_2', TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_2_value), E.KWH_Heat_Pump_2_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_HWS_Pumps', TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_Pumps_value), E.KWH_HWS_Pumps_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_HWS_SEC_PUMP_Blk_2', TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_2_value), E.KWH_HWS_SEC_PUMP_Blk_2_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
        UNION ALL SELECT E.ReadingDateTime, N'KWH_HWS', TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_value), E.KWH_HWS_status FROM dbo.tblEMDDetails E WHERE E.ReadingDateTime >= @FromDate AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
    ),
    MeterConsumption AS
    (
        SELECT
            D.DepartmentName,
            ISNULL(ToReading.MeterValue, 0) - ISNULL(FromReading.MeterValue, 0) AS EnergyValue
        FROM MeterDefinitions D
        OUTER APPLY
        (
            SELECT TOP (1) R.MeterValue
            FROM MeterReadings R
            WHERE R.MeterName = D.MeterName
              AND CAST(R.ReadingDateTime AS DATE) = @ToDate
              AND R.MeterStatus = N'{ok}'
              AND R.MeterValue IS NOT NULL
            ORDER BY R.ReadingDateTime DESC
        ) ToReading
        OUTER APPLY
        (
            SELECT TOP (1) R.MeterValue
            FROM MeterReadings R
            WHERE R.MeterName = D.MeterName
              AND CAST(R.ReadingDateTime AS DATE) = @FromDate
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
    END;
END
GO