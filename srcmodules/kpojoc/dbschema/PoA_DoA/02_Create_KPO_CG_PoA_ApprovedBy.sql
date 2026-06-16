IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_CG_PoA_ApprovedBy') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_CG_PoA_ApprovedBy](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_ApprovedBy] [nvarchar](200) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [Index_KPO_CG_PoA_ApprovedBy] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
