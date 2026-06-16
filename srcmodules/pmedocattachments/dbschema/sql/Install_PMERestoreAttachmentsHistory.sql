IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMERestoreAttachmentsHistory') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMERestoreAttachmentsHistory](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[DeletedNodeID] [int] NULL,
	[DeletedNodeName] [nvarchar](max) NULL,
	[LinkedNodeID] [int] NULL,
	[LinkedNodeName] [nvarchar](max) NULL,
	[AttachFolderID] [int] NULL,
	[AttachFolderName] [nvarchar](max) NULL
)')
END