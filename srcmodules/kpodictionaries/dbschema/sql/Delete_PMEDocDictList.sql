IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocDictList') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocDictList]
	')
END