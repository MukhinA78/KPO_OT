IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_Invoice_Permissions_Map') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_FIN_Invoice_Permissions_Map]
	')
END