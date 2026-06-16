IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('regNumBlock') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [regNumBlock]
	')
END