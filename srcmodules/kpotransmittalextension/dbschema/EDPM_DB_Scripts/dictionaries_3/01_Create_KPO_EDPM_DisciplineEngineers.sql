IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_DisciplineEngineers') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_DisciplineEngineers](
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Discipline] [nvarchar](100) NOT NULL,
	[Attr_Engineers] [nvarchar](100) NOT NULL,
	[Attr_SharedMail] [nvarchar](50) NOT NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	
	CONSTRAINT [PK_EDPM_DisciplineEngineers] PRIMARY KEY ([Attr_RecordID] ASC)
	)
	')
END

GO
