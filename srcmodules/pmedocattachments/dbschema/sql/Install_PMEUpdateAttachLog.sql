IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEUpdateAttachLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEUpdateAttachLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[Type] [nvarchar]( 20 ) NULL,
	[Message] [nvarchar]( max ) NULL,
	[LogDate] [datetime] NOT NULL DEFAULT( GETDATE() )
)')
END