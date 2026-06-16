IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_RevisionNumbers') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_RevisionNumbers](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Code] [nvarchar](5) NOT NULL,
	[Attr_Description] [nvarchar](100) NOT NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	
	CONSTRAINT [PK_EDPM_RevisionNumbers] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
