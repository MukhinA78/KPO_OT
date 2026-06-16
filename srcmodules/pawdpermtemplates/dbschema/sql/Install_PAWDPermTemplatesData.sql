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