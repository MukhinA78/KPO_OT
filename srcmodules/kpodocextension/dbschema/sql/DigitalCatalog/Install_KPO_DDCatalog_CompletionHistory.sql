IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_CompletionHistory' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDCatalog_CompletionHistory(
		ID bigint IDENTITY,
		NodeID bigint not null,
		StatusID int not null,
		StatusTxt nvarchar(50) not null,
		eDate datetime DEFAULT GETDATE(),
		Message nvarchar(255)DEFAULT null
	)
	ON [PRIMARY]'
	)
END