USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[sp_GetExecutiveDashboardCardInformation]', N'P') IS NOT NULL
    DROP PROCEDURE [dbo].[sp_GetExecutiveDashboardCardInformation];
GO

CREATE PROCEDURE [dbo].[sp_GetExecutiveDashboardCardInformation]
    @PlantID INT = NULL,
    @EngeryType NVARCHAR(50) = NULL,
    @ReportFilterDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Rate DECIMAL(10,4) = 8.00;
    DECLARE @TodayStartDate DATE;
    DECLARE @MonthStartDate DATE;
    DECLARE @QuarterStartDate DATE;
    DECLARE @FYStartDate DATE;
    DECLARE @NextDayStartDate DATE;
    DECLARE @PreviousDayStartDate DATE;
    DECLARE @PreviousMonthStartDate DATE;
    DECLARE @PreviousMonthEndExclusive DATE;
    DECLARE @PreviousQuarterStartDate DATE;
    DECLARE @PreviousQuarterEndExclusive DATE;
    DECLARE @PreviousFYStartDate DATE;
    DECLARE @PreviousFYEndExclusive DATE;

    IF @ReportFilterDate IS NULL
    BEGIN
        -- CAST(MAX(x)) is sargable (index seek); MAX(CAST(x)) is not (forces a scan).
        SELECT @ReportFilterDate = CAST(MAX(ReadingDateTime) AS DATE)
        FROM dbo.tblEMDDetails;
    END;

    IF @ReportFilterDate IS NULL
    BEGIN
        SELECT
            CAST(0 AS DECIMAL(18,2)) AS TodayEnergy,
            CAST(0 AS DECIMAL(18,2)) AS MonthlyEnergy,
            CAST(0 AS DECIMAL(18,2)) AS QuarterlyEnergy,
            CAST(0 AS DECIMAL(18,2)) AS YearlyEnergy,
            CAST(0 AS DECIMAL(18,2)) AS PrevMonthEnergy,
            CAST(0 AS DECIMAL(18,2)) AS PrevQuarterEnergy,
            CAST(0 AS DECIMAL(18,2)) AS PrevYearEnergy,
            CAST(0 AS DECIMAL(10,4)) AS TodayPF,
            CAST(0 AS DECIMAL(18,2)) AS TodayDemand,
            CAST(0 AS DECIMAL(10,4)) AS MonthlyPF,
            CAST(0 AS DECIMAL(18,2)) AS MonthlyDemand,
            CAST(0 AS DECIMAL(10,4)) AS QuarterlyPF,
            CAST(0 AS DECIMAL(18,2)) AS QuarterlyDemand,
            CAST(0 AS DECIMAL(10,4)) AS YearlyPF,
            CAST(0 AS DECIMAL(18,2)) AS YearlyDemand,
            CAST(0 AS DECIMAL(10,2)) AS TodayConsumptionFactor,
            CAST(0 AS DECIMAL(10,2)) AS MonthlyConsumptionFactor,
            CAST(0 AS DECIMAL(10,2)) AS QuarterlyConsumptionFactor,
            CAST(0 AS DECIMAL(10,2)) AS YearlyConsumptionFactor,
            CAST(0 AS DECIMAL(18,2)) AS CarbonReduction;
        RETURN;
    END;

    SET @NextDayStartDate = DATEADD(DAY, 1, @ReportFilterDate);

    IF NOT EXISTS (
        SELECT 1 FROM dbo.tblEMDDetails
        WHERE ReadingDateTime >= @ReportFilterDate AND ReadingDateTime < @NextDayStartDate
    )
    BEGIN
        SELECT
            CAST(0 AS DECIMAL(18,2)) AS TodayEnergy,
            CAST(0 AS DECIMAL(18,2)) AS MonthlyEnergy,
            CAST(0 AS DECIMAL(18,2)) AS QuarterlyEnergy,
            CAST(0 AS DECIMAL(18,2)) AS YearlyEnergy,
            CAST(0 AS DECIMAL(18,2)) AS PrevMonthEnergy,
            CAST(0 AS DECIMAL(18,2)) AS PrevQuarterEnergy,
            CAST(0 AS DECIMAL(18,2)) AS PrevYearEnergy,
            CAST(0 AS DECIMAL(10,4)) AS TodayPF,
            CAST(0 AS DECIMAL(18,2)) AS TodayDemand,
            CAST(0 AS DECIMAL(10,4)) AS MonthlyPF,
            CAST(0 AS DECIMAL(18,2)) AS MonthlyDemand,
            CAST(0 AS DECIMAL(10,4)) AS QuarterlyPF,
            CAST(0 AS DECIMAL(18,2)) AS QuarterlyDemand,
            CAST(0 AS DECIMAL(10,4)) AS YearlyPF,
            CAST(0 AS DECIMAL(18,2)) AS YearlyDemand,
            CAST(0 AS DECIMAL(10,2)) AS TodayConsumptionFactor,
            CAST(0 AS DECIMAL(10,2)) AS MonthlyConsumptionFactor,
            CAST(0 AS DECIMAL(10,2)) AS QuarterlyConsumptionFactor,
            CAST(0 AS DECIMAL(10,2)) AS YearlyConsumptionFactor,
            CAST(0 AS DECIMAL(18,2)) AS CarbonReduction;
        RETURN;
    END;

    SELECT TOP (1) @Rate = ISNULL(CostPerUnit, @Rate)
    FROM dbo.tblEnergyRateMst
    WHERE PlantID = @PlantID
    ORDER BY UpdatedOn DESC;

    SET @TodayStartDate = @ReportFilterDate;
    SET @MonthStartDate = DATEFROMPARTS(YEAR(@ReportFilterDate), MONTH(@ReportFilterDate), 1);
    SET @QuarterStartDate = DATEADD(QUARTER, DATEDIFF(QUARTER, 0, @ReportFilterDate), 0);
    SET @FYStartDate = CASE WHEN MONTH(@ReportFilterDate) >= 4 THEN DATEFROMPARTS(YEAR(@ReportFilterDate), 4, 1) ELSE DATEFROMPARTS(YEAR(@ReportFilterDate) - 1, 4, 1) END;
    SET @PreviousDayStartDate = DATEADD(DAY, -1, @TodayStartDate);
    SET @PreviousMonthStartDate = DATEADD(MONTH, -1, @MonthStartDate);
    SET @PreviousMonthEndExclusive = DATEADD(MONTH, -1, @NextDayStartDate);
    SET @PreviousQuarterStartDate = DATEADD(QUARTER, -1, @QuarterStartDate);
    SET @PreviousQuarterEndExclusive = DATEADD(QUARTER, -1, @NextDayStartDate);
    SET @PreviousFYStartDate = DATEADD(YEAR, -1, @FYStartDate);
    SET @PreviousFYEndExclusive = DATEADD(YEAR, -1, @NextDayStartDate);

    -- Materialize the per-row calculation ONCE. SQL Server does not cache/materialize
    -- CTEs: referencing "Readings" repeatedly below (as the original version did) re-runs
    -- this full per-device CASE/OUTER APPLY expansion, and the key lookups it requires
    -- against this 116-column table, on every single reference. A #temp table computes
    -- it exactly once for the whole procedure call.
    SELECT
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
        (CASE WHEN E.KWH_Lighting_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.KWH_Lighting_value), 0) ELSE 0 END) AS TotalKWH,
        (CASE WHEN E.Watts_Chiller_1_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Chiller_1_value (kW)]), 0) ELSE 0 END) +
        (CASE WHEN E.Watts_Chiller_2_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Chiller_2_value (kW)]), 0) ELSE 0 END) +
        (CASE WHEN E.Watts_Chiller_3_status = '{ok}' THEN ISNULL(TRY_CONVERT(DECIMAL(19,4), E.[Watts_Chiller_3_value (kW)]), 0) ELSE 0 END) AS TotalDemandKW,
        PowerFactor.PowerFactorSum,
        PowerFactor.PowerFactorCount
    INTO #Readings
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
    WHERE E.ReadingDateTime >= @PreviousFYStartDate AND E.ReadingDateTime < @NextDayStartDate;

    CREATE CLUSTERED INDEX IX_Readings_ReadingDateTime ON #Readings (ReadingDateTime);

    -- Energy per day = (day's last reading - day's first reading), floored at 0.
    -- This is the SAME method TodayEnergy already used, and it is immune to a bad
    -- reading in the *middle* of a day (e.g. a sensor glitch that dips low then
    -- recovers): only the day's two endpoint readings matter, so a transient mid-day
    -- artifact never gets counted as manufactured consumption. Monthly/Quarterly/
    -- Yearly are then just a SUM of each day's energy in the period - consistent
    -- with Today by construction, instead of each period using a different formula.
    --
    -- Differenced per METER, not on the combined TotalKWH column: if a single
    -- sub-meter's status flips between the day's first and last reading, it
    -- silently contributes 0 to only one side of a combined subtraction, which
    -- corrupts the whole day's total instead of just that meter's share. Unpivoting
    -- into one row per (timestamp, meter) and keeping only {ok} readings lets each
    -- meter be differenced against its OWN first/last valid reading of the day, so
    -- a meter dropping out mid-day only zeroes its own contribution for that day.
    SELECT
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
    WHERE E.ReadingDateTime >= @PreviousFYStartDate AND E.ReadingDateTime < @NextDayStartDate
      AND V.MeterValue IS NOT NULL;

    CREATE CLUSTERED INDEX IX_MeterReadings_Time_Meter ON #MeterReadings (ReadingDateTime, MeterName);

    SELECT
        CAST(ReadingDateTime AS DATE) AS ReadingDate,
        MeterName,
        MeterValue,
        ROW_NUMBER() OVER (PARTITION BY CAST(ReadingDateTime AS DATE), MeterName ORDER BY ReadingDateTime ASC) AS RowAsc,
        ROW_NUMBER() OVER (PARTITION BY CAST(ReadingDateTime AS DATE), MeterName ORDER BY ReadingDateTime DESC) AS RowDesc
    INTO #MeterDailyBounds
    FROM #MeterReadings;

    -- Materialized into a #temp table (not a CTE) for the same reason #Readings is:
    -- Summary/PreviousConsumption below need 8 different date-range slices of this
    -- set (Today/Month/Quarter/Year, current and previous period), and a CTE would
    -- recompute the two window-function passes + GROUP BY from scratch on every one
    -- of those 8 references.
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
    )
    SELECT
        ReadingDate,
        SUM(MeterDailyEnergyKWH) AS DailyEnergyKWH
    INTO #DailyEnergy
    FROM MeterDailyEnergy
    GROUP BY ReadingDate;

    CREATE CLUSTERED INDEX IX_DailyEnergy_ReadingDate ON #DailyEnergy (ReadingDate);

    ;WITH
    -- Single aggregation pass over #DailyEnergy computing every period's energy
    -- figure (current and previous) at once instead of 8 separate correlated
    -- subqueries each re-scanning the same small per-day set.
    EnergyAggregates AS
    (
        SELECT
            MAX(CASE WHEN ReadingDate = @TodayStartDate THEN DailyEnergyKWH END) AS TodayEnergyRaw,
            SUM(CASE WHEN ReadingDate >= @MonthStartDate AND ReadingDate <= @TodayStartDate THEN DailyEnergyKWH END) AS MonthlyEnergyRaw,
            SUM(CASE WHEN ReadingDate >= @QuarterStartDate AND ReadingDate <= @TodayStartDate THEN DailyEnergyKWH END) AS QuarterlyEnergyRaw,
            SUM(CASE WHEN ReadingDate >= @FYStartDate AND ReadingDate <= @TodayStartDate THEN DailyEnergyKWH END) AS YearlyEnergyRaw,
            MAX(CASE WHEN ReadingDate = @PreviousDayStartDate THEN DailyEnergyKWH END) AS PreviousTodayEnergy,
            SUM(CASE WHEN ReadingDate >= @PreviousMonthStartDate AND ReadingDate < @PreviousMonthEndExclusive THEN DailyEnergyKWH END) AS PreviousMonthlyEnergy,
            SUM(CASE WHEN ReadingDate >= @PreviousQuarterStartDate AND ReadingDate < @PreviousQuarterEndExclusive THEN DailyEnergyKWH END) AS PreviousQuarterlyEnergy,
            SUM(CASE WHEN ReadingDate >= @PreviousFYStartDate AND ReadingDate < @PreviousFYEndExclusive THEN DailyEnergyKWH END) AS PreviousYearlyEnergy
        FROM #DailyEnergy
    ),
    -- Single aggregation pass over #Readings computing every period's PF ratio,
    -- average demand, and carbon figure at once instead of 9 separate correlated
    -- subqueries each re-scanning the same rows.
    PeriodAggregates AS
    (
        SELECT
            SUM(CASE WHEN ReadingDateTime >= @TodayStartDate THEN PowerFactorSum END) AS TodayPFSum,
            SUM(CASE WHEN ReadingDateTime >= @TodayStartDate THEN PowerFactorCount END) AS TodayPFCount,
            AVG(CASE WHEN ReadingDateTime >= @TodayStartDate THEN NULLIF(TotalDemandKW, 0) END) AS TodayDemand,
            SUM(CASE WHEN ReadingDateTime >= @TodayStartDate THEN TotalKWH END) AS TodayKWHSum,

            SUM(CASE WHEN ReadingDateTime >= @MonthStartDate THEN PowerFactorSum END) AS MonthlyPFSum,
            SUM(CASE WHEN ReadingDateTime >= @MonthStartDate THEN PowerFactorCount END) AS MonthlyPFCount,
            AVG(CASE WHEN ReadingDateTime >= @MonthStartDate THEN NULLIF(TotalDemandKW, 0) END) AS MonthlyDemand,

            SUM(CASE WHEN ReadingDateTime >= @QuarterStartDate THEN PowerFactorSum END) AS QuarterlyPFSum,
            SUM(CASE WHEN ReadingDateTime >= @QuarterStartDate THEN PowerFactorCount END) AS QuarterlyPFCount,
            AVG(CASE WHEN ReadingDateTime >= @QuarterStartDate THEN NULLIF(TotalDemandKW, 0) END) AS QuarterlyDemand,

            SUM(CASE WHEN ReadingDateTime >= @FYStartDate THEN PowerFactorSum END) AS YearlyPFSum,
            SUM(CASE WHEN ReadingDateTime >= @FYStartDate THEN PowerFactorCount END) AS YearlyPFCount,
            AVG(CASE WHEN ReadingDateTime >= @FYStartDate THEN NULLIF(TotalDemandKW, 0) END) AS YearlyDemand
        FROM #Readings
    ),
    Summary AS
    (
        SELECT
            ISNULL(EA.TodayEnergyRaw, 0) AS TodayEnergyRaw,
            ISNULL(EA.MonthlyEnergyRaw, 0) AS MonthlyEnergyRaw,
            ISNULL(EA.QuarterlyEnergyRaw, 0) AS QuarterlyEnergyRaw,
            ISNULL(EA.YearlyEnergyRaw, 0) AS YearlyEnergyRaw,
            ISNULL(PA.TodayPFSum / NULLIF(PA.TodayPFCount, 0), 0) AS TodayPF,
            ISNULL(PA.TodayDemand, 0) AS TodayDemand,
            ISNULL(PA.MonthlyPFSum / NULLIF(PA.MonthlyPFCount, 0), 0) AS MonthlyPF,
            ISNULL(PA.MonthlyDemand, 0) AS MonthlyDemand,
            ISNULL(PA.QuarterlyPFSum / NULLIF(PA.QuarterlyPFCount, 0), 0) AS QuarterlyPF,
            ISNULL(PA.QuarterlyDemand, 0) AS QuarterlyDemand,
            ISNULL(PA.YearlyPFSum / NULLIF(PA.YearlyPFCount, 0), 0) AS YearlyPF,
            ISNULL(PA.YearlyDemand, 0) AS YearlyDemand,
            ISNULL(ROUND(PA.TodayKWHSum * 0.7117 / 1000, 2), 0) AS CarbonReduction
        FROM PeriodAggregates PA
        CROSS JOIN EnergyAggregates EA
    ),
    PreviousConsumption AS
    (
        SELECT
            ISNULL(PreviousTodayEnergy, 0) AS PreviousTodayEnergy,
            ISNULL(PreviousMonthlyEnergy, 0) AS PreviousMonthlyEnergy,
            ISNULL(PreviousQuarterlyEnergy, 0) AS PreviousQuarterlyEnergy,
            ISNULL(PreviousYearlyEnergy, 0) AS PreviousYearlyEnergy
        FROM EnergyAggregates
    ),
    ConsumptionFactors AS
    (
        SELECT S.*,
            P.PreviousMonthlyEnergy AS PrevMonthEnergy,
            P.PreviousQuarterlyEnergy AS PrevQuarterEnergy,
            P.PreviousYearlyEnergy AS PrevYearEnergy,
            CASE WHEN S.TodayEnergyRaw > 0 THEN (1 - P.PreviousTodayEnergy / S.TodayEnergyRaw) * 100 ELSE 0 END AS TodayConsumptionFactor,
            CASE WHEN S.MonthlyEnergyRaw > 0 THEN (1 - P.PreviousMonthlyEnergy / S.MonthlyEnergyRaw) * 100 ELSE 0 END AS MonthlyConsumptionFactor,
            CASE WHEN S.QuarterlyEnergyRaw > 0 THEN (1 - P.PreviousQuarterlyEnergy / S.QuarterlyEnergyRaw) * 100 ELSE 0 END AS QuarterlyConsumptionFactor,
            CASE WHEN S.YearlyEnergyRaw > 0 THEN (1 - P.PreviousYearlyEnergy / S.YearlyEnergyRaw) * 100 ELSE 0 END AS YearlyConsumptionFactor
        FROM Summary S
        CROSS JOIN PreviousConsumption P
    )
    SELECT
        CAST(CASE WHEN LOWER(@EngeryType) = 'cost' THEN ROUND(TodayEnergyRaw * @Rate, 2) ELSE TodayEnergyRaw END AS DECIMAL(18,2)) AS TodayEnergy,
        CAST(CASE WHEN LOWER(@EngeryType) = 'cost' THEN ROUND(MonthlyEnergyRaw * @Rate, 2) ELSE MonthlyEnergyRaw END AS DECIMAL(18,2)) AS MonthlyEnergy,
        CAST(CASE WHEN LOWER(@EngeryType) = 'cost' THEN ROUND(QuarterlyEnergyRaw * @Rate, 2) ELSE QuarterlyEnergyRaw END AS DECIMAL(18,2)) AS QuarterlyEnergy,
        CAST(CASE WHEN LOWER(@EngeryType) = 'cost' THEN ROUND((YearlyEnergyRaw / 1000.0) * @Rate, 2) ELSE YearlyEnergyRaw / 1000.0 END AS DECIMAL(18,2)) AS YearlyEnergy,
        CAST(CASE WHEN LOWER(@EngeryType) = 'cost' THEN ROUND(PrevMonthEnergy * @Rate, 2) ELSE PrevMonthEnergy END AS DECIMAL(18,2)) AS PrevMonthEnergy,
        CAST(CASE WHEN LOWER(@EngeryType) = 'cost' THEN ROUND(PrevQuarterEnergy * @Rate, 2) ELSE PrevQuarterEnergy END AS DECIMAL(18,2)) AS PrevQuarterEnergy,
        CAST(CASE WHEN LOWER(@EngeryType) = 'cost' THEN ROUND(PrevYearEnergy * @Rate, 2) ELSE PrevYearEnergy END AS DECIMAL(18,2)) AS PrevYearEnergy,
        CAST(TodayPF AS DECIMAL(10,4)) AS TodayPF, CAST(TodayDemand AS DECIMAL(18,2)) AS TodayDemand,
        CAST(MonthlyPF AS DECIMAL(10,4)) AS MonthlyPF, CAST(MonthlyDemand AS DECIMAL(18,2)) AS MonthlyDemand,
        CAST(QuarterlyPF AS DECIMAL(10,4)) AS QuarterlyPF, CAST(QuarterlyDemand AS DECIMAL(18,2)) AS QuarterlyDemand,
        CAST(YearlyPF AS DECIMAL(10,4)) AS YearlyPF, CAST(YearlyDemand AS DECIMAL(18,2)) AS YearlyDemand,
        CAST(TodayConsumptionFactor AS DECIMAL(10,2)) AS TodayConsumptionFactor,
        CAST(MonthlyConsumptionFactor AS DECIMAL(10,2)) AS MonthlyConsumptionFactor,
        CAST(QuarterlyConsumptionFactor AS DECIMAL(10,2)) AS QuarterlyConsumptionFactor,
        CAST(YearlyConsumptionFactor AS DECIMAL(10,2)) AS YearlyConsumptionFactor,
        CAST(CarbonReduction AS DECIMAL(18,2)) AS CarbonReduction
    FROM ConsumptionFactors
    -- RECOMPILE: the #temp tables above already force fresh statistics for
    -- their own scans, but this final statement can still reuse a cached plan
    -- shaped for a different call's date range. Cheap insurance against the
    -- same parameter-sniffing cliff found and fixed elsewhere in this file.
    OPTION (RECOMPILE);
END
GO
