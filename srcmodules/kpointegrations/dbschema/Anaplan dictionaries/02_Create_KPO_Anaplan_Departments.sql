IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_Anaplan_Departments') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_Anaplan_Departments](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Abbreviation] [nvarchar](100) NULL,
	[Attr_Name] [nvarchar](600) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT [PK_KPO_Anaplan_Departments] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO