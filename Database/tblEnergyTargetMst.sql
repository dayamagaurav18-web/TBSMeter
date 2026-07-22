USE [TBSEnergyMeterNew]
GO

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

IF OBJECT_ID(N'[dbo].[tblEnergyTargetMst]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[tblEnergyTargetMst]
    (
        [ID]               INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        [PlantID]          INT NOT NULL,
        [MonthlyTargetKWH] DECIMAL(18,2) NOT NULL,
        [UpdatedOn]        DATETIME NOT NULL CONSTRAINT DF_tblEnergyTargetMst_UpdatedOn DEFAULT (GETDATE())
    );

    CREATE INDEX IX_tblEnergyTargetMst_PlantID_UpdatedOn
        ON [dbo].[tblEnergyTargetMst] ([PlantID], [UpdatedOn] DESC);
END
GO
