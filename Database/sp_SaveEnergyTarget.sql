USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_SaveEnergyTarget]
    @PlantID INT,
    @MonthlyTargetKWH DECIMAL(18,2)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.tblEnergyTargetMst (PlantID, MonthlyTargetKWH, UpdatedOn)
    VALUES (@PlantID, @MonthlyTargetKWH, GETDATE());
END
GO
