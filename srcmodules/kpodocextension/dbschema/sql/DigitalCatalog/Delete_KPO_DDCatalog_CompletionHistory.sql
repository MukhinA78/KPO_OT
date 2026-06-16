IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_CompletionHistory' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDCatalog_CompletionHistory]
	')
END