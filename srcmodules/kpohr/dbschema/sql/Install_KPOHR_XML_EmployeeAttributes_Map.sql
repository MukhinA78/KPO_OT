IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_EmployeeAttributes_Map') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPOHR_XML_EmployeeAttributes_Map](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[XMLTag] [nvarchar](256) NULL,
	[IsKey] [bit] DEFAULT(0),
	[IsMainDict] [bit] DEFAULT(0),
	[XMLValueTag] [nvarchar](256) NULL,
	[DictID] [bigint] NULL,
	[DictFieldID] [int] NULL,
	[CatID] [bigint] NULL,
	[AttrID] [bigint] NULL,
	[AttrType] [int] NULL
) ON [PRIMARY]')
END