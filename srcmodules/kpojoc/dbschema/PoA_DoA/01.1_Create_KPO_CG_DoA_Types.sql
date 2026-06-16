IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_CG_DoA_Types') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_CG_DoA_Types](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Type] [nvarchar](200) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [Index_KPO_CG_DoA_Types] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
