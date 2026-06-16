IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValues') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocMValues]
	')
END