IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Binders_TO_Workspaces_History') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_Binders_TO_Workspaces_History](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[BinderID] [int] NOT NULL,
	[WSID] [int] NOT NULL,
	[BinderName] [nvarchar](max) NULL,
	[Status] [bit] NOT NULL,
	[Message] [nvarchar](max) NULL
) ON [PRIMARY]')
END