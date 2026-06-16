IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_BravaExt_UseHistory' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_BravaExt_UseHistory(
		ID bigint IDENTITY,
		UserID bigint not null,
		NoDeleted bit not null default( 0 ),
		LastDate datetime null
	)
	ON [PRIMARY]'
	)
END