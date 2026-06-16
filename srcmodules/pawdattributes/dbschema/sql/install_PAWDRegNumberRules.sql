IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDRegNumberRules') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDRegNumberRules](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[FolderID] [int] NOT NULL,
	[FolderName] [nvarchar]( max ) NULL,
	[InitNumber] [bigint] NOT NULL
)')
END