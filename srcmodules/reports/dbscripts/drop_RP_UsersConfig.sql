IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_UsersConfig') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [RP_UsersConfig]
	')
END