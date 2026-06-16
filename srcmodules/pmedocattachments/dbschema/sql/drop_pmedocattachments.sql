IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMERestoreAttachmentsHistory') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMERestoreAttachmentsHistory]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEUniqueNickName') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEUniqueNickName]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEUpdateAttachLog') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEUpdateAttachLog]
	')
END