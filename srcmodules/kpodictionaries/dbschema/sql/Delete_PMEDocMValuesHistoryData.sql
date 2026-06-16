IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesHistoryData') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [PMEDocMValuesHistoryData]
	')
END