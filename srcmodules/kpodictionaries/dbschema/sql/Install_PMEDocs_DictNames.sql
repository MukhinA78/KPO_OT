IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_DictNames') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_DictNames](
	[ID] [numeric](10, 0) NOT NULL,
	[DictName] [nvarchar](256) NULL,
	[DictDescr] [nvarchar](1028) NULL,
	[languageCode] [nvarchar](11) NULL
)')
END