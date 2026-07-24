USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- Returns one row per monitored asset (10 sub-meters unpivoted from
-- dbo.tblEMDDetails) for the Asset Performance table on the Executive
-- Dashboard, for a single selected day.
--
-- Column notes / assumptions (confirmed with the requester where ambiguous):
--   FinancialYearID - the starting year of the April-March financial year the
--     selected date falls in, matching the @FYStartDate convention already
--     used by sp_GetExecutiveDashboardCardInformation.
--   LiveKW - literally the average of the KWH_<asset>_value columns (the
--     cumulative energy register), NOT the Watts_<asset>_value (kW) columns,
--     per explicit instruction even though the values aren't physical kW.
--   Utilization - left at 0 for every asset for now (not implemented) -
--     deferred per request.
--   HealthStatus - not specified in the request; derived from PowerFactor
--     using the same thresholds as the PF gauge elsewhere on this dashboard
--     (>=0.97 Healthy, >=0.95 Warning, else Critical).
--   CostPerHour - not specified in the request; LiveKW * @Rate, reusing the
--     same tblEnergyRateMst lookup pattern already used elsewhere.
CREATE OR ALTER PROCEDURE [dbo].[sp_GetAssetPerformance]
    @PlantID INT = NULL,
    @SelectedDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Rate DECIMAL(10,4) = 8.00;

    IF @SelectedDate IS NULL
    BEGIN
        SELECT @SelectedDate = CAST(MAX(ReadingDateTime) AS DATE)
        FROM dbo.tblEMDDetails;
    END;

    IF @SelectedDate IS NULL
    BEGIN
        SELECT
            CAST(0 AS INT) AS ID,
            CAST(0 AS INT) AS FinancialYearID,
            CAST(N'' AS NVARCHAR(50)) AS MachineName,
            CAST(N'' AS NVARCHAR(50)) AS Department,
            CAST(0 AS DECIMAL(18,2)) AS LiveKW,
            CAST(0 AS DECIMAL(10,2)) AS Utilization,
            CAST(N'' AS NVARCHAR(20)) AS HealthStatus,
            CAST(N'' AS NVARCHAR(10)) AS MachineStatus,
            CAST(0 AS DECIMAL(18,2)) AS TodayEnergy,
            CAST(0 AS DECIMAL(18,2)) AS CostPerHour,
            CAST(0 AS DECIMAL(10,4)) AS PowerFactor
        WHERE 1 = 0;
        RETURN;
    END;

    DECLARE @NextDateExclusive DATE = DATEADD(DAY, 1, @SelectedDate);
    DECLARE @FYStartDate DATE = CASE
        WHEN MONTH(@SelectedDate) >= 4 THEN DATEFROMPARTS(YEAR(@SelectedDate), 4, 1)
        ELSE DATEFROMPARTS(YEAR(@SelectedDate) - 1, 4, 1)
    END;
    DECLARE @FinancialYearID INT = YEAR(@FYStartDate);

    SELECT TOP (1) @Rate = ISNULL(CostPerUnit, @Rate)
    FROM dbo.tblEnergyRateMst
    WHERE PlantID = @PlantID
    ORDER BY UpdatedOn DESC;

    ;WITH AssetDefinitions AS
    (
        SELECT 1  AS ID, N'CHWS_Pumps_Fans'    AS MeterSuffix, N'CW Pumps'        AS MachineName, N'CHWS'    AS Department UNION ALL
        SELECT 2,        N'Chiller_1',                          N'Chiller 01',                    N'CHWS'    UNION ALL
        SELECT 3,        N'Chiller_2',                          N'Chiller 02',                    N'CHWS'    UNION ALL
        SELECT 4,        N'Chiller_3',                          N'Chiller 03',                    N'CHWS'    UNION ALL
        SELECT 5,        N'HWS_SEC_PUMP_Blk_1',                 N'SEC PUMP Blk 1',                N'HWS'     UNION ALL
        SELECT 6,        N'Heat_Pump_1',                        N'Heat Pump 01',                  N'HWS'     UNION ALL
        SELECT 7,        N'Heat_Pump_2',                        N'Heat Pump 02',                  N'HWS'     UNION ALL
        SELECT 8,        N'HWS_Pumps',                          N'HW Pumps',                      N'HWS'     UNION ALL
        SELECT 9,        N'HWS_SEC_PUMP_Blk_2',                 N'SEC PUMP Blk 2',                N'HWS'     UNION ALL
        SELECT 10,       N'Lighting',                           N'Lighting',                      N'Utility'
    )
    SELECT * INTO #AssetDefinitions FROM AssetDefinitions;

    -- One row per (timestamp, asset). KWHValue/PFValue are NULL unless that
    -- asset's status was {ok} at that reading, so every downstream AVG / first-
    -- last calc automatically only considers ok-status readings. KWHStatusRaw
    -- keeps the literal status text (even when NOT ok) so MachineStatus can
    -- report the TRUE last reading's state, independent of whether the value
    -- itself converted cleanly.
    SELECT
        E.ReadingDateTime,
        V.MeterSuffix,
        V.KWHValue,
        V.KWHStatusRaw,
        V.PFValue
    INTO #Readings
    FROM dbo.tblEMDDetails E
    CROSS APPLY (VALUES
        (N'CHWS_Pumps_Fans',    CASE WHEN E.KWH_CHWS_Pumps_Fans_status    = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_CHWS_Pumps_Fans_value)    END, E.KWH_CHWS_Pumps_Fans_status,    CASE WHEN E.PF_CHWS_Pumps_Fans_status    = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_CHWS_Pumps_Fans_value)    END),
        (N'Chiller_1',          CASE WHEN E.KWH_Chiller_1_status          = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_1_value)          END, E.KWH_Chiller_1_status,          CASE WHEN E.PF_Chiller_1_status          = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Chiller_1_value)          END),
        (N'Chiller_2',          CASE WHEN E.KWH_Chiller_2_status          = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_2_value)          END, E.KWH_Chiller_2_status,          CASE WHEN E.PF_Chiller_2_status          = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Chiller_2_value)          END),
        (N'Chiller_3',          CASE WHEN E.KWH_Chiller_3_status          = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Chiller_3_value)          END, E.KWH_Chiller_3_status,          CASE WHEN E.PF_Chiller_3_status          = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Chiller_3_value)          END),
        (N'HWS_SEC_PUMP_Blk_1', CASE WHEN E.KWH_HWS_SEC_PUMP_Blk_1_status = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_1_value) END, E.KWH_HWS_SEC_PUMP_Blk_1_status, CASE WHEN E.PF_HWS_SEC_PUMP_Blk_1_status = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_HWS_SEC_PUMP_Blk_1_value) END),
        (N'Heat_Pump_1',        CASE WHEN E.KWH_Heat_Pump_1_status        = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_1_value)        END, E.KWH_Heat_Pump_1_status,        CASE WHEN E.PF_Heat_Pump_1_status        = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Heat_Pump_1_value)        END),
        (N'Heat_Pump_2',        CASE WHEN E.KWH_Heat_Pump_2_status        = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Heat_Pump_2_value)        END, E.KWH_Heat_Pump_2_status,        CASE WHEN E.PF_Heat_Pump_2_status        = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Heat_Pump_2_value)        END),
        (N'HWS_Pumps',          CASE WHEN E.KWH_HWS_Pumps_status          = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_Pumps_value)          END, E.KWH_HWS_Pumps_status,          CASE WHEN E.PF_HWS_Pumps_status          = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_HWS_Pumps_value)          END),
        (N'HWS_SEC_PUMP_Blk_2', CASE WHEN E.KWH_HWS_SEC_PUMP_Blk_2_status = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_HWS_SEC_PUMP_Blk_2_value) END, E.KWH_HWS_SEC_PUMP_Blk_2_status, CASE WHEN E.PF_HWS_SEC_PUMP_Blk_2_status = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_HWS_SEC_PUMP_Blk_2_value) END),
        (N'Lighting',           CASE WHEN E.KWH_Lighting_status           = N'{ok}' THEN TRY_CONVERT(DECIMAL(19,4), E.KWH_Lighting_value)           END, E.KWH_Lighting_status,           CASE WHEN E.PF_Lighting_status           = N'{ok}' THEN TRY_CONVERT(DECIMAL(10,4), E.PF_Lighting_value)           END)
    ) V(MeterSuffix, KWHValue, KWHStatusRaw, PFValue)
    WHERE E.ReadingDateTime >= @SelectedDate
      AND E.ReadingDateTime < @NextDateExclusive;

    CREATE CLUSTERED INDEX IX_Readings_Meter_Time ON #Readings (MeterSuffix, ReadingDateTime);

    -- First/last VALID (ok-status) reading per asset, for TodayEnergy's
    -- last-minus-first delta. Only rows with a non-NULL KWHValue (status was
    -- ok) are ranked, so a bad reading at the literal start/end of the day
    -- can't corrupt the delta.
    SELECT
        MeterSuffix,
        KWHValue,
        ROW_NUMBER() OVER (PARTITION BY MeterSuffix ORDER BY ReadingDateTime ASC)  AS RowAsc,
        ROW_NUMBER() OVER (PARTITION BY MeterSuffix ORDER BY ReadingDateTime DESC) AS RowDesc
    INTO #ValidKWHBounds
    FROM #Readings
    WHERE KWHValue IS NOT NULL;

    -- Status of the chronologically LAST reading of the day, regardless of
    -- whether it was ok - this is what MachineStatus (On/Off) reports, distinct
    -- from the last VALID reading used for TodayEnergy above.
    SELECT
        MeterSuffix,
        KWHStatusRaw,
        ROW_NUMBER() OVER (PARTITION BY MeterSuffix ORDER BY ReadingDateTime DESC) AS RowDesc
    INTO #LastStatus
    FROM #Readings;

    ;WITH AssetEnergy AS
    (
        SELECT
            MeterSuffix,
            MAX(CASE WHEN RowDesc = 1 THEN KWHValue END) AS LastValidKWH,
            MAX(CASE WHEN RowAsc  = 1 THEN KWHValue END) AS FirstValidKWH
        FROM #ValidKWHBounds
        GROUP BY MeterSuffix
    ),
    AssetLastStatus AS
    (
        SELECT MeterSuffix, KWHStatusRaw
        FROM #LastStatus
        WHERE RowDesc = 1
    ),
    AssetAverages AS
    (
        SELECT
            MeterSuffix,
            AVG(CASE WHEN KWHValue IS NOT NULL AND KWHValue <> 0 THEN KWHValue END) AS AvgLiveKW,
            AVG(CASE WHEN PFValue  IS NOT NULL AND PFValue  <> 0 THEN PFValue  END) AS AvgPowerFactor
        FROM #Readings
        GROUP BY MeterSuffix
    )
    SELECT
        D.ID,
        @FinancialYearID AS FinancialYearID,
        D.MachineName,
        D.Department,
        CAST(ISNULL(AA.AvgLiveKW, 0) AS DECIMAL(18,2)) AS LiveKW,
        CAST(0 AS DECIMAL(10,2)) AS Utilization,
        CASE
            WHEN ISNULL(AA.AvgPowerFactor, 0) >= 0.97 THEN N'Healthy'
            WHEN ISNULL(AA.AvgPowerFactor, 0) >= 0.95 THEN N'Warning'
            ELSE N'Critical'
        END AS HealthStatus,
        CASE WHEN AL.KWHStatusRaw = N'{ok}' THEN N'On' ELSE N'Off' END AS MachineStatus,
        CAST(ISNULL(
            CASE WHEN AE.LastValidKWH >= AE.FirstValidKWH THEN AE.LastValidKWH - AE.FirstValidKWH ELSE 0 END
        , 0) AS DECIMAL(18,2)) AS TodayEnergy,
        CAST(ISNULL(AA.AvgLiveKW, 0) * @Rate AS DECIMAL(18,2)) AS CostPerHour,
        CAST(ISNULL(AA.AvgPowerFactor, 0) AS DECIMAL(10,4)) AS PowerFactor
    FROM #AssetDefinitions D
    LEFT JOIN AssetAverages AA   ON AA.MeterSuffix = D.MeterSuffix
    LEFT JOIN AssetEnergy AE     ON AE.MeterSuffix = D.MeterSuffix
    LEFT JOIN AssetLastStatus AL ON AL.MeterSuffix = D.MeterSuffix
    ORDER BY D.ID
    -- RECOMPILE: the #temp tables above already force fresh statistics for
    -- their own scans, but this final statement can still reuse a cached plan
    -- shaped for a different call's date. Cheap insurance against the same
    -- parameter-sniffing cliff found and fixed elsewhere in this app.
    OPTION (RECOMPILE);
END
GO
