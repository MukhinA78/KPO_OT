IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDMailContractLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDMailContractLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[Type] [nvarchar]( 20 ) NULL,
	[Message] [nvarchar]( max ) NULL,
	[LogDate] [datetime] NOT NULL DEFAULT( GETDATE() )
)')
END