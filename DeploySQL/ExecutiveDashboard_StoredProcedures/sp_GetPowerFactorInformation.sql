USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_GetPowerFactorInformation]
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
            CAST(0 AS DECIMAL(10,4)) AS PowerFactor,
            CAST(0 AS DECIMAL(18,2)) AS PeakDemandKW;
        RETURN;
    END;

    ;WITH Readings AS
    (
        SELECT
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
    )
    SELECT
        CAST(ISNULL(SUM(PowerFactorSum) / NULLIF(SUM(PowerFactorCount), 0), 0) AS DECIMAL(10,4)) AS PowerFactor,
        CAST(ISNULL(MAX(TotalDemandKW), 0) AS DECIMAL(18,2)) AS PeakDemandKW
    FROM Readings
    -- RECOMPILE: no #temp table here to force fresh cardinality estimates per
    -- call, so a plan cached for one date range's selectivity can be badly
    -- wrong for another (measured: a stale cached plan took 3.7s vs
    -- milliseconds for the same query freshly compiled).
    OPTION (RECOMPILE);
END
GO
