BEGIN TRANSACTION;
	IF COL_LENGTH(OBJECT_ID('RP_Reports','U'),'CSSstyles') IS NULL
	BEGIN
		ALTER TABLE [RP_Reports] ADD [CSSstyles] [nvarchar](max) default null
	END
COMMIT;