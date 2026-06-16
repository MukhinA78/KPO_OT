IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_CG_DoA_Years') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_CG_DoA_Years](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Year] [nvarchar](50) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [Index_KPO_CG_DoA_Years] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO