IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_LLAttrDataExtension' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDCatalog_LLAttrDataExtension(
		ID bigint IDENTITY,

		NodeID bigint null,
		CatID bigint not null,
		AttrID int null,
		AttrType int null,
		Value nvarchar(max)DEFAULT null
	)
	ON [PRIMARY]'
	)
END