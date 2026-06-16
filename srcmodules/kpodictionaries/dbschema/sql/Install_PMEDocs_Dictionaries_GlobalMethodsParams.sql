IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_Dictionaries_GlobalMethodsParams') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_Dictionaries_GlobalMethodsParams](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[methodId] [numeric](10, 0) NOT NULL,
	[paramName] [nvarchar](32) NOT NULL,
	[fieldName] [nvarchar](32) NOT NULL
)')
END