IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_Settings' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDCatalog_Settings(
		ID bigint IDENTITY,
		NodeID bigint not null,
		Settings nvarchar( max ) null
	)
	ON [PRIMARY]'
	)
END