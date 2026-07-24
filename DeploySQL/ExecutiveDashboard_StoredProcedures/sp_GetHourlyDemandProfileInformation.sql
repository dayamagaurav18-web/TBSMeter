USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_GetHourlyDemandProfileInformation]
    @ReportFilterDate DATE = NULL,
    @CompareMode NVARCHAR(10) = N'Today'
AS
BEGIN
    SET NOCOUNT ON;

    IF @ReportFilterDate IS NULL
    BEGIN
        SELECT @ReportFilterDate = MAX(CAST(ReadingDateTime AS DATE))
        FROM dbo.tblEMDDetails;
    END;

    IF @ReportFilterDate IS NULL
    BEGIN
        SELECT
            CAST('' AS NVARCHAR(5)) AS TimeLabel,
            CAST(0 AS DECIMAL(18,2)) AS DemandKW,
            CAST(0 AS DECIMAL(18,2)) AS ComparisonDemandKW
        WHERE 1 = 0;
        RETURN;
    END;

    DECLARE @ComparisonDate DATE = CASE LOWER(@CompareMode)
        WHEN N'week' THEN DATEADD(DAY, -7, @ReportFilterDate)
        WHEN N'month' THEN DATEADD(MONTH, -1, @ReportFilterDate)
        ELSE DATEADD(DAY, -1, @ReportFilterDate)
    END;

    ;WITH Hours AS
    (
        SELECT HourNumber
        FROM (VALUES
            (0), (1), (2), (3), (4), (5), (6), (7), (8), (9), (10), (11),
            (12), (13), (14), (15), (16), (17), (18), (19), (20), (21), (22), (23)
        ) H(HourNumber)
    ),
    Readings AS
    (
        SELECT
            CAST(E.ReadingDateTime AS DATE) AS ReadingDate,
            DATEPART(HOUR, E.ReadingDateTime) AS HourNumber,
            (CASE WHEN E.Watts_Chiller_1_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Chiller_1_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_Chiller_2_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Chiller_2_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_Chiller_3_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Chiller_3_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_CHWS_Pumps_Fans_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_CHWS_Pumps_Fans_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_Heat_Pump_1_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Heat_Pump_1_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_Heat_Pump_2_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Heat_Pump_2_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_HWS_Pumps_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_HWS_Pumps_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_HWS_SEC_PUMP_Blk_1_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_HWS_SEC_PUMP_Blk_1_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_HWS_SEC_PUMP_Blk_2_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_HWS_SEC_PUMP_Blk_2_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_HWS_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_HWS_value (kW)]), 0) ELSE 0 END) +
            (CASE WHEN E.Watts_Lighting_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Lighting_value (kW)]), 0) ELSE 0 END) AS TotalDemandKW
        FROM dbo.tblEMDDetails E
        WHERE E.ReadingDateTime >= @ComparisonDate
          AND E.ReadingDateTime < DATEADD(DAY, 1, @ReportFilterDate)
    ),
    HourlyPeakDemand AS
    (
        SELECT
            ReadingDate,
            HourNumber,
            MAX(TotalDemandKW) AS PeakDemandKW
        FROM Readings
        GROUP BY ReadingDate, HourNumber
    )
    SELECT
        RIGHT('0' + CONVERT(VARCHAR(2), H.HourNumber), 2) + ':00' AS TimeLabel,
        CAST(ISNULL(CurrentDemand.PeakDemandKW, 0) AS DECIMAL(18,2)) AS DemandKW,
        CAST(ISNULL(ComparisonDemand.PeakDemandKW, 0) AS DECIMAL(18,2)) AS ComparisonDemandKW
    FROM Hours H
    LEFT JOIN HourlyPeakDemand CurrentDemand
        ON CurrentDemand.ReadingDate = @ReportFilterDate
       AND CurrentDemand.HourNumber = H.HourNumber
    LEFT JOIN HourlyPeakDemand ComparisonDemand
        ON ComparisonDemand.ReadingDate = @ComparisonDate
       AND ComparisonDemand.HourNumber = H.HourNumber
    ORDER BY H.HourNumber
    -- RECOMPILE: no #temp table here to force fresh cardinality estimates per
    -- call, so a plan cached for one date range's selectivity can be badly
    -- wrong for another (measured elsewhere in this app: a stale plan took
    -- seconds vs milliseconds for the same query freshly compiled).
    OPTION (RECOMPILE);
END
GO
