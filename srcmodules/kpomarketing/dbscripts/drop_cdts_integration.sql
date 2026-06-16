IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('CDTS_Integration') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [CDTS_Integration]
	')
END