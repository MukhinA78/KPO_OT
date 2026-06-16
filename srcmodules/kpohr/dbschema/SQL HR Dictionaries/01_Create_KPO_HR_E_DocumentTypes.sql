IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_E_DocumentTypes') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_HR_E_DocumentTypes](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Type] [nvarchar](400) NULL,
	[Attr_Description] [nvarchar](400) NULL,
	[Attr_NameTemplate] [nvarchar](max) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [PK_KPO_HR_E_DocumentTypes] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
