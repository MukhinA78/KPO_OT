IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PAWDAttributesSAPAttrMapping') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PAWDAttributesSAPAttrMapping](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[ClassID] [int] NOT NULL,
	[AttrID] [int] NULL,
	[CatID] [int] NULL,
	[ObjAttrID] [int] NULL,
	[ObjCatID] [int] NULL
)')
END 