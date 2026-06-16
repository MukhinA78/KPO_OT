IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_AttrNames') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_AttrNames](
	[ID] [numeric](10, 0) NOT NULL,
	[AttrName] [nvarchar](256) NULL,
	[languageCode] [nvarchar](11) NULL
)')
END