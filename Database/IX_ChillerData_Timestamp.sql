USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- Supports the date-range filter in sp_GetAssetPerformance
-- (WHERE C.[timestamp] >= @SelectedDate AND C.[timestamp] < @NextDateExclusive),
-- which otherwise scans the full Chiller_Data table on every call.
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_ChillerData_Timestamp'
      AND object_id = OBJECT_ID(N'[dbo].[Chiller_Data]')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_ChillerData_Timestamp
    ON dbo.Chiller_Data ([timestamp]);
END
GO
