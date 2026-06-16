IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_InvoiceAndXml') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_FIN_InvoiceAndXml]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_Invoice_Permissions_Map') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_FIN_Invoice_Permissions_Map]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_Audit') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_FIN_Audit]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_Signatures') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_FIN_Signatures]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_SentToUserHistory') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_FIN_SentToUserHistory]
	')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_FIN_ContentAudit') AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_FIN_ContentAudit]
	')
END