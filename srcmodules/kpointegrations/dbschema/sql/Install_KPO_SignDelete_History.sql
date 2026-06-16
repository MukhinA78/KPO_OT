IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_SignDelete_History') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_SignDelete_History](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[DeletedNodeID] [int] NULL,
	[DeletedNodeName] [nvarchar](255) NULL,
	[LinkedNodeID] [int] NULL,
	[LinkedNodeName] [nvarchar](255) NULL,
	[AttachFolderID] [int] NULL,
	[AttachFolderName] [nvarchar](50) NULL,
	[Comment] [nvarchar](50) NULL,
	CONSTRAINT UK_KPO_SignDelete_History UNIQUE(DeletedNodeID, LinkedNodeID)
)')
END