IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDPermTemplatesIDS') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDPermTemplatesIDS](
	[ID] [bigint] NOT NULL
	)
	INSERT INTO [PAWDPermTemplatesIDS]( ID ) VALUES ( 1 )	
')
END 

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDPermTemplatesData') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDPermTemplatesData](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[TemplateID] [bigint] NOT NULL,
	[TemplateName] [nvarchar](255) NOT NULL,
	[TemplateDescription] [nvarchar](max) NULL,
	[UserID] [bigint] NOT NULL,
	[UserName] [nvarchar](255) NOT NULL,
	[PermissionMask] [bigint] NULL,
	[ClearOwnerRights] [bit] NOT NULL DEFAULT 0 
)')
END 

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDFRightsPrevAudit') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDDFRightsPrevAudit](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[DataID] [bigint] NOT NULL,
	[UGID] [bigint] NOT NULL,
	[mask] [int] NULL 
)')
END 

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDDFRightsLog') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDDFRightsLog](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[Message] [nvarchar]( max ) NULL,
	[LogDate] [datetime] NOT NULL DEFAULT( GETDATE() )
)')
END