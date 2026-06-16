IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDFRightsLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDDFRightsLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[Message] [nvarchar]( max ) NULL,
	[LogDate] [datetime] NOT NULL DEFAULT( GETDATE() )
)')
END