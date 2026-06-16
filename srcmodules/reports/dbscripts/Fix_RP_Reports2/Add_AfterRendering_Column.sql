BEGIN TRANSACTION;
	IF COL_LENGTH(OBJECT_ID('RP_Reports','U'),'AfterRendering') IS NULL
	BEGIN
		ALTER TABLE [RP_Reports] ADD [AfterRendering] [nvarchar](max) default null
	END
COMMIT;