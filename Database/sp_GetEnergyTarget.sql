USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_GetEnergyTarget]
    @PlantID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        PlantID,
        MonthlyTargetKWH
    FROM dbo.tblEnergyTargetMst
    WHERE PlantID = @PlantID
    ORDER BY UpdatedOn DESC;
END
GO
