IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOFolderOrganizeSettings') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPOFolderOrganizeSettings](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[Level] [bigint] NOT NULL,
	[RootID] [bigint] NOT NULL,
	[RootName] [nvarchar]( max ) NOT NULL,
	[CatID] [bigint] NOT NULL,
	[AttrID] [bigint] NOT NULL,
	[AttrType] [int] NOT NULL,
	[DictID] [bigint] NULL,
	[FieldID] [int] NULL,
	[ClassificationID] [bigint] NULL
)')
END