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

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEUniqueNickName') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEUniqueNickName](
	[ID] [bigint] IDENTITY(1000,1) NOT NULL,
	[NickName] [bigint] NULL
)')
END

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