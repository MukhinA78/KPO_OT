IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_Settings' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDCatalog_Settings]
	')
END