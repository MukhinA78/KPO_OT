IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ReportsHistory') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_ReportsHistory(
		ID bigint IDENTITY,
		UserID bigint not null,
		NodeID bigint not null,
		VersionNum int not null,
		FPAL nvarchar( 50 ),
		FPAL_Description nvarchar( 255 ),
		CreateDate datetime DEFAULT( getdate() )
	)
	ON [PRIMARY]'
	)
END