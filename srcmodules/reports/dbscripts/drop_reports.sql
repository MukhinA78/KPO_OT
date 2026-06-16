IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_Access') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [RP_Access]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_Columns') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [RP_Columns]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_Parameters') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [RP_Parameters]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_Reports') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [RP_Reports]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('RP_UsersConfig') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [RP_UsersConfig]
	')
END