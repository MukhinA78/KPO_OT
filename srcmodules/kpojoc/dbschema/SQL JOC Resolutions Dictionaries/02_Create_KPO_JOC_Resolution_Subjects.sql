IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_JOC_Resolution_Subjects') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_JOC_Resolution_Subjects](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Subject] [nvarchar](200) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [PK_KPO_JOC_Resolution_Subjects] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
