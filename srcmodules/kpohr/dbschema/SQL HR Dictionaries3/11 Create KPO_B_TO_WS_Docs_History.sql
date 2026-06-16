IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_B_TO_WS_Docs_History') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_B_TO_WS_Docs_History](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[BinderDocID] [int] NOT NULL,
	[WSDocID] [int] NOT NULL,
	[Status] [bit] NOT NULL,
	[Message] [nvarchar](max) NULL
) ON [PRIMARY]')
END