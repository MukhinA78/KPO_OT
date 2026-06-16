--
-- Start Transaction
--
BEGIN TRANSACTION
GO

--
-- Create column [DeletedUserID] on table [dbo].[KPO_InitiateWF_Data]
--
ALTER TABLE dbo.KPO_InitiateWF_Data
  ADD DeletedUserID bigint NULL
GO
IF @@ERROR<>0 OR @@TRANCOUNT=0 BEGIN IF @@TRANCOUNT>0 ROLLBACK SET NOEXEC ON END
GO

--
-- Create column [DeletedDate] on table [dbo].[KPO_InitiateWF_Data]
--
ALTER TABLE dbo.KPO_InitiateWF_Data
  ADD DeletedDate datetime NULL
GO
IF @@ERROR<>0 OR @@TRANCOUNT=0 BEGIN IF @@TRANCOUNT>0 ROLLBACK SET NOEXEC ON END
GO

--
-- Create column [AdditionalInfo] on table [dbo].[KPO_InitiateWF_Data]
--
ALTER TABLE dbo.KPO_InitiateWF_Data
  ADD AdditionalInfo nvarchar(max) NULL
GO
IF @@ERROR<>0 OR @@TRANCOUNT=0 BEGIN IF @@TRANCOUNT>0 ROLLBACK SET NOEXEC ON END
GO

--
-- Commit Transaction
--
IF @@TRANCOUNT>0 COMMIT TRANSACTION
GO