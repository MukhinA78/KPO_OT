IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_LLAttrDefExtension' ) AND type = 'U')
BEGIN
	EXEC('
		DROP TABLE [KPO_DDCatalog_LLAttrDefExtension];
		DROP SEQUENCE KPO_DDCatalog_LLAttrDefExtension_Attr_seq
	')
END