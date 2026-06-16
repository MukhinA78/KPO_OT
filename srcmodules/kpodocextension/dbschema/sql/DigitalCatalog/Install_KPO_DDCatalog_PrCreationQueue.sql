IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_PrCreationQueue' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDCatalog_PrCreationQueue(
		ID bigint IDENTITY,
		PrCompaundID bigint not null,
		PrformerID int not null,
		Status nvarchar( 20 ) null,
		cDate datetime DEFAULT GETDATE()
	)
	ON [PRIMARY]'
	)
END