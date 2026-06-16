IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesHistoryData') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocMValuesHistoryData](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[DocID] [bigint] NOT NULL,
	[CatID] [bigint] NOT NULL,
	[AttrID] [bigint] NOT NULL,
	[DictID] [bigint] NOT NULL,
	[RecID] [bigint] NOT NULL,
	[Version] [bigint] NOT NULL
) ON [PRIMARY]')
END