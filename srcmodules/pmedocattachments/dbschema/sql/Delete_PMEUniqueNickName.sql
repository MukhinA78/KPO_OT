IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEUniqueNickName') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEUniqueNickName]
	')
END