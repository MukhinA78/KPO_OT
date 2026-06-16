IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMERestoreAttachmentsHistory') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMERestoreAttachmentsHistory]
	')
END