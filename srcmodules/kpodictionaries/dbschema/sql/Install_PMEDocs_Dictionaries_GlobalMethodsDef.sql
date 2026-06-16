IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_Dictionaries_GlobalMethodsDef') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_Dictionaries_GlobalMethodsDef](
	[ID] [numeric](10, 0)  IDENTITY(1,1) NOT NULL,
	[methodName] [nvarchar](256) NULL,
	[methodDescription] [nvarchar](1024) NULL,
	[DictId] [int] NOT NULL
)')
END