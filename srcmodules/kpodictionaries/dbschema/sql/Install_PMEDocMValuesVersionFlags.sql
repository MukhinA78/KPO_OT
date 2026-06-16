IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesVersionFlags') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocMValuesVersionFlags](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[DocID] [bigint] NOT NULL,
	[CatID] [bigint] NOT NULL,
	[AttrID] [bigint] NOT NULL,
	[FirstInit] [int] NOT NULL,
	[Version] [bigint] NOT NULL
) ON [PRIMARY]')
END