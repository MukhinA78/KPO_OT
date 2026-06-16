IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_JOC_Users_Proxy') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_JOC_Users_Proxy]
	')
END