IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_JOC_Resolution_Years') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_JOC_Resolution_Years](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Year] [nvarchar](50) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [PK_KPO_JOC_Resolution_Years] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO