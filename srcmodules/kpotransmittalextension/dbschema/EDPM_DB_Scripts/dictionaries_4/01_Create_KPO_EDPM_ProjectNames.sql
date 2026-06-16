IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_ProjectNames') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_ProjectNames](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Code] [nvarchar](10), 
	[Attr_Description] [nvarchar](100), 
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	
	CONSTRAINT [PK_EDPM_ProjectNames] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
