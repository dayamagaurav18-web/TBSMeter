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
        SELECT @ReportFilterDate = MAX(CAST(ReadingDateTime AS DATE))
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

    SELECT TOP (1) @Rate = ISNULL(CostPerUnit, @Rate)
    FROM dbo.tblEnergyRateMst
    WHERE PlantID = @PlantID
    ORDER BY UpdatedOn DESC;

    SET @TodayStartDate = @ReportFilterDate;
    SET @MonthStartDate = DATEFROMPARTS(YEAR(@ReportFilterDate), MONTH(@ReportFilterDate), 1);
    SET @QuarterStartDate = DATEADD(QUARTER, DATEDIFF(QUARTER, 0, @ReportFilterDate), 0);
    SET @FYStartDate = CASE WHEN MONTH(@ReportFilterDate) >= 4 THEN DATEFROMPARTS(YEAR(@ReportFilterDate), 4, 1) ELSE DATEFROMPARTS(YEAR(@ReportFilterDate) - 1, 4, 1) END;
    SET @NextDayStartDate = DATEADD(DAY, 1, @ReportFilterDate);
    SET @PreviousDayStartDate = DATEADD(DAY, -1, @TodayStartDate);
    SET @PreviousMonthStartDate = DATEADD(MONTH, -1, @MonthStartDate);
    SET @PreviousMonthEndExclusive = DATEADD(MONTH, -1, @NextDayStartDate);
    SET @PreviousQuarterStartDate = DATEADD(QUARTER, -1, @QuarterStartDate);
    SET @PreviousQuarterEndExclusive = DATEADD(QUARTER, -1, @NextDayStartDate);
    SET @PreviousFYStartDate = DATEADD(YEAR, -1, @FYStartDate);
    SET @PreviousFYEndExclusive = DATEADD(YEAR, -1, @NextDayStartDate);

    ;WITH Readings AS
    (
        SELECT E.ReadingDateTime,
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
        WHERE E.ReadingDateTime >= @PreviousFYStartDate AND E.ReadingDateTime < @NextDayStartDate
    ),
    MonthlyIntervals AS
    (
        SELECT
            TotalKWH,
            LAG(TotalKWH) OVER
            (
                PARTITION BY CAST(ReadingDateTime AS DATE)
                ORDER BY ReadingDateTime
            ) AS PreviousTotalKWH
        FROM Readings
        WHERE ReadingDateTime >= @MonthStartDate
          AND ReadingDateTime < @NextDayStartDate
    ),
    MonthlyConsumption AS
    (
        SELECT ISNULL(SUM(CASE WHEN TotalKWH >= PreviousTotalKWH THEN TotalKWH - PreviousTotalKWH ELSE 0 END), 0) AS MonthlyEnergyRaw
        FROM MonthlyIntervals
    ),
    Summary AS
    (
        SELECT
            ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @TodayStartDate ORDER BY ReadingDateTime DESC), 0) - ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @TodayStartDate ORDER BY ReadingDateTime ASC), 0) AS TodayEnergyRaw,
            (SELECT MonthlyEnergyRaw FROM MonthlyConsumption) AS MonthlyEnergyRaw,
            ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @TodayStartDate AND ReadingDateTime < @NextDayStartDate ORDER BY ReadingDateTime DESC), 0) - ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @QuarterStartDate AND ReadingDateTime < DATEADD(DAY, 1, @QuarterStartDate) ORDER BY ReadingDateTime ASC), 0) AS QuarterlyEnergyRaw,
            ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @TodayStartDate AND ReadingDateTime < @NextDayStartDate ORDER BY ReadingDateTime DESC), 0) - ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @FYStartDate AND ReadingDateTime < DATEADD(DAY, 1, @FYStartDate) ORDER BY ReadingDateTime ASC), 0) AS YearlyEnergyRaw,
            ISNULL((SELECT SUM(PowerFactorSum) / NULLIF(SUM(PowerFactorCount), 0) FROM Readings WHERE ReadingDateTime >= @TodayStartDate), 0) AS TodayPF,
            ISNULL((SELECT AVG(NULLIF(TotalDemandKW, 0)) FROM Readings WHERE ReadingDateTime >= @TodayStartDate), 0) AS TodayDemand,
            ISNULL((SELECT SUM(PowerFactorSum) / NULLIF(SUM(PowerFactorCount), 0) FROM Readings WHERE ReadingDateTime >= @MonthStartDate), 0) AS MonthlyPF,
            ISNULL((SELECT AVG(NULLIF(TotalDemandKW, 0)) FROM Readings WHERE ReadingDateTime >= @MonthStartDate), 0) AS MonthlyDemand,
            ISNULL((SELECT SUM(PowerFactorSum) / NULLIF(SUM(PowerFactorCount), 0) FROM Readings WHERE ReadingDateTime >= @QuarterStartDate), 0) AS QuarterlyPF,
            ISNULL((SELECT AVG(NULLIF(TotalDemandKW, 0)) FROM Readings WHERE ReadingDateTime >= @QuarterStartDate), 0) AS QuarterlyDemand,
            ISNULL((SELECT SUM(PowerFactorSum) / NULLIF(SUM(PowerFactorCount), 0) FROM Readings WHERE ReadingDateTime >= @FYStartDate), 0) AS YearlyPF,
            ISNULL((SELECT AVG(NULLIF(TotalDemandKW, 0)) FROM Readings WHERE ReadingDateTime >= @FYStartDate), 0) AS YearlyDemand,
            ISNULL((SELECT ROUND(SUM(TotalKWH) * 0.7117 / 1000, 2) FROM Readings WHERE ReadingDateTime >= @TodayStartDate), 0) AS CarbonReduction
    ),
    PreviousConsumption AS
    (
        SELECT
            ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @PreviousDayStartDate AND ReadingDateTime < @TodayStartDate ORDER BY ReadingDateTime DESC), 0) - ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @PreviousDayStartDate AND ReadingDateTime < @TodayStartDate ORDER BY ReadingDateTime ASC), 0) AS PreviousTodayEnergy,
            ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @PreviousMonthStartDate AND ReadingDateTime < @PreviousMonthEndExclusive ORDER BY ReadingDateTime DESC), 0) - ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @PreviousMonthStartDate AND ReadingDateTime < @PreviousMonthEndExclusive ORDER BY ReadingDateTime ASC), 0) AS PreviousMonthlyEnergy,
            ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @PreviousQuarterStartDate AND ReadingDateTime < @PreviousQuarterEndExclusive ORDER BY ReadingDateTime DESC), 0) - ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @PreviousQuarterStartDate AND ReadingDateTime < @PreviousQuarterEndExclusive ORDER BY ReadingDateTime ASC), 0) AS PreviousQuarterlyEnergy,
            ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @PreviousFYStartDate AND ReadingDateTime < @PreviousFYEndExclusive ORDER BY ReadingDateTime DESC), 0) - ISNULL((SELECT TOP (1) TotalKWH FROM Readings WHERE ReadingDateTime >= @PreviousFYStartDate AND ReadingDateTime < @PreviousFYEndExclusive ORDER BY ReadingDateTime ASC), 0) AS PreviousYearlyEnergy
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
    FROM ConsumptionFactors;
END
GO
