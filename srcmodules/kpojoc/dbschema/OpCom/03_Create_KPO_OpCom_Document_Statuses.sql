IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_OpCom_Statuses') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_OpCom_Statuses](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Status] [nvarchar](200) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [PK_KPO_OpCom_Statuses] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO