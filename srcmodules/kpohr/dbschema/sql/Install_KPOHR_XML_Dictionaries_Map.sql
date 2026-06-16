IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPOHR_XML_Dictionaries_Map') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPOHR_XML_Dictionaries_Map](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Enabled] [bit] DEFAULT(1),
	[DictID] [bigint] NULL,
	[DictName]  [nvarchar](max) NULL,
	[KeyField]  [bigint] NULL,
	[FieldID] [bigint] NULL,
	[FieldName]  [nvarchar](max) NULL,
) ON [PRIMARY]')
END