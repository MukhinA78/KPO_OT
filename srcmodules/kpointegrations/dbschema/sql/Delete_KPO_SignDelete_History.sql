IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SignDelete_History') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_SignDelete_History]
	')
END