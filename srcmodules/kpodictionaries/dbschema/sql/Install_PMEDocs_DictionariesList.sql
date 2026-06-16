IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_DictionariesList') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_DictionariesList](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[TableName] [nvarchar](256) NULL,
	[DictType] [bit] NOT NULL
)')
END