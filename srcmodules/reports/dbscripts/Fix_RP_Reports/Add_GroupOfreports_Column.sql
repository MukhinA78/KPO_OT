BEGIN TRANSACTION;
	IF COL_LENGTH(OBJECT_ID('RP_Reports','U'),'GroupOfReports') IS NULL
	BEGIN
		ALTER TABLE [RP_Reports] ADD [GroupOfReports] [nvarchar](50) default null
	END
COMMIT;