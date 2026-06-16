IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_DocumentClasses') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_DocumentClasses](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Code] [nvarchar](5) NOT NULL,
	[Attr_Description] [nvarchar](100) NOT NULL,
	[Attr_Path] [nvarchar](256) NULL,
	[Attr_TemplateID] [numeric](10, 0) NULL,
	[Attr_RootID] [numeric](10, 0) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	
	CONSTRAINT [PK_EDPM_DocumentClasses] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
