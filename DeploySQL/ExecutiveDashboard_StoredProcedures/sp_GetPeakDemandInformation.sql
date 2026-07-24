USE [TBSEnergyMeterNew]
GO

/****** Object:  StoredProcedure [dbo].[sp_GetPeakDemandInformation]    Script Date: 25-07-2026 00:42:59 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[sp_GetPeakDemandInformation]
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

    IF @ToDate IS NULL
    BEGIN
        SELECT
            CAST(0 AS DECIMAL(18,2)) AS PeakDemandKW,
            CAST(NULL AS VARCHAR(30)) AS PeakDemandTime,
            CAST(0 AS DECIMAL(10,4)) AS PowerFactor;
        RETURN;
    END;

    ;WITH Readings AS
    (
        SELECT
            E.ReadingDateTime,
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
            (CASE WHEN E.Watts_Lighting_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Lighting_value (kW)]), 0) ELSE 0 END) AS TotalDemandKW,
            PowerFactor.PowerFactorSum,
            PowerFactor.PowerFactorCount
        FROM dbo.tblEMDDetails E
        OUTER APPLY
        (
            SELECT
                SUM(ABS(PF.Value)) AS PowerFactorSum,
                COUNT(PF.Value) AS PowerFactorCount
            FROM (VALUES
                (CASE WHEN E.PF_Chiller_1_status = '{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Chiller_1_value) END),
                (CASE WHEN E.PF_Chiller_2_status = '{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Chiller_2_value) END),
                (CASE WHEN E.PF_Chiller_3_status = '{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Chiller_3_value) END),
                (CASE WHEN E.PF_Heat_Pump_1_status = '{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Heat_Pump_1_value) END),
                (CASE WHEN E.PF_Heat_Pump_2_status = '{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Heat_Pump_2_value) END),
                (CASE WHEN E.PF_HWS_Pumps_status = '{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_HWS_Pumps_value) END),
                (CASE WHEN E.PF_CHWS_Pumps_Fans_status = '{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_CHWS_Pumps_Fans_value) END),
                (CASE WHEN E.PF_Lighting_status = '{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Lighting_value) END)
            ) PF(Value)
            WHERE PF.Value IS NOT NULL AND PF.Value <> 0
        ) PowerFactor
        WHERE E.ReadingDateTime >= @FromDate
          AND E.ReadingDateTime < DATEADD(DAY, 1, @ToDate)
    ),
    -- MAX(TotalDemandKW) alone can't tell you WHEN the peak happened, so the
    -- peak moment is pulled separately via TOP (1) ... ORDER BY. Ties broken by
    -- earliest timestamp so the result is deterministic. Power factor stays a
    -- plain aggregate over all readings in the range - it isn't tied to the
    -- peak moment specifically.
    PeakReading AS
    (
        SELECT TOP (1)
            TotalDemandKW,
            ReadingDateTime AS PeakDemandTime
        FROM Readings
        ORDER BY TotalDemandKW DESC, ReadingDateTime ASC
    ),
    PFAggregate AS
    (
        SELECT
            SUM(PowerFactorSum) AS PowerFactorSum,
            SUM(PowerFactorCount) AS PowerFactorCount
        FROM Readings
    )
    SELECT
        CAST(ISNULL(P.TotalDemandKW, 0) AS DECIMAL(18,2)) AS PeakDemandKW,
        FORMAT(P.PeakDemandTime, 'dd-MMM-yyyy hh:mm tt') AS PeakDemandTime,
        CAST(ISNULL(A.PowerFactorSum / NULLIF(A.PowerFactorCount, 0), 0) AS DECIMAL(10,4)) AS PowerFactor
    FROM PFAggregate A
    LEFT JOIN PeakReading P ON 1 = 1
    -- RECOMPILE: no #temp table here to force fresh cardinality estimates per
    -- call, so a plan cached for one date range's selectivity can be badly
    -- wrong for another (measured elsewhere in this app: a stale plan took
    -- several seconds vs milliseconds for the same query freshly compiled).
    OPTION (RECOMPILE);
END

GO