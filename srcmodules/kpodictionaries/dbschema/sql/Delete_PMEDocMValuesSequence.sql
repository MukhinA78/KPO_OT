IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesSequence') AND type = 'SO')
BEGIN
	EXEC('
		DROP SEQUENCE [PMEDocMValuesSequence]
	')
END