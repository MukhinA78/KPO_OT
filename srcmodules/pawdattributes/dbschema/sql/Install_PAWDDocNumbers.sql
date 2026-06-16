IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDocNumbers') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDDocNumbers](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[FolderID] [int] NOT NULL,
	[FolderName] [nvarchar]( max ) NULL,
	[NodeID] [bigint] NOT NULL,
	[Number] [bigint] NULL,
	[FullNumber] [nvarchar]( max ) NOT NULL,
	[RegDate] [date] NOT NULL
)')
END 