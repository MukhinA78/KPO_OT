IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_LLAttrDefExtension' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE SEQUENCE KPO_DDCatalog_LLAttrDefExtension_Attr_seq
	START WITH 500
	INCREMENT BY 1 ;
	CREATE TABLE KPO_DDCatalog_LLAttrDefExtension(
		ID bigint IDENTITY,
		CatID bigint null,
		AttrID bigint NOT NULL  DEFAULT (NEXT VALUE FOR KPO_DDCatalog_LLAttrDefExtension_Attr_seq),
		AttrName nvarchar(100) null,
		AttrType int null,
		Def nvarchar(max)DEFAULT null
	)
	ON [PRIMARY]'
	)
END