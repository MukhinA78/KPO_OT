IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Anaplan_Package_Types') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_Anaplan_Package_Types](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Package_Type] [nvarchar](300) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [PK_KPO_Anaplan_Package_Types] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
