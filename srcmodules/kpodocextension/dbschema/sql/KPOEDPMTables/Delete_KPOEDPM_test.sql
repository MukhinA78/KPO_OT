IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPOEDPM_test' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPOEDPM_test]
	')
END