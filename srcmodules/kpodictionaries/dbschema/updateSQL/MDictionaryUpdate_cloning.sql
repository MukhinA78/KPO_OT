use [csdev210];
--Create clones of tables
/*
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocDictList_clone003') AND type = 'U')
BEGIN
	CREATE TABLE [PMEDocDictList_clone003](
		[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
		[DocID] [bigint] NOT NULL,
		[CatID] [bigint] NOT NULL,
		[AttrID] [bigint] NOT NULL,
		[DictID] [bigint] NOT NULL,
		[RecID] [bigint] NOT NULL,
		[Version] [bigint] NOT NULL CONSTRAINT [DF_PMEDocDictList_Version_clone003]  DEFAULT ((1))
	) ON [PRIMARY]
	CREATE NONCLUSTERED INDEX [PMEDocDictList_IndexCatIDAttrIDDictID_clone003] ON [PMEDocDictList_clone003]
	(
		[CatID] ASC,
		[AttrID] ASC,
		[DictID] ASC
	)
	INCLUDE ( 	[DocID],
		[RecID]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	CREATE NONCLUSTERED INDEX [PMEDocDictList_IndexDocIDCatIDAttrIDDictID_clone003] ON [dbo].[PMEDocDictList_clone003]
	(
		[DocID] ASC,
		[CatID] ASC,
		[AttrID] ASC,
		[DictID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesHistoryData_clone003') AND type = 'U')
BEGIN
	CREATE TABLE [PMEDocMValuesHistoryData_clone003](
		[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
		[DocID] [bigint] NOT NULL,
		[CatID] [bigint] NOT NULL,
		[AttrID] [bigint] NOT NULL,
		[DictID] [bigint] NOT NULL,
		[RecID] [bigint] NOT NULL,
		[Version] [bigint] NOT NULL
	) ON [PRIMARY]
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesVersionFlags_clone003') AND type = 'U')
BEGIN
	CREATE TABLE [PMEDocMValuesVersionFlags_clone003](
		[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
		[DocID] [bigint] NOT NULL,
		[CatID] [bigint] NOT NULL,
		[AttrID] [bigint] NOT NULL,
		[FirstInit] [int] NOT NULL,
		[Version] [bigint] NOT NULL
	) ON [PRIMARY]
END
*/
--Filling the cloning tables 

--insert into [PMEDocDictList_clone003] select [DocID],[CatID],[AttrID],[DictID],[RecID],[Version] from [PMEDocDictList];
--insert into [PMEDocMValuesHistoryData_clone003] select [DocID],[CatID],[AttrID],[DictID],[RecID],[Version] from [PMEDocMValuesHistoryData];
--insert into [PMEDocMValuesVersionFlags_clone003] select [DocID],[CatID],[AttrID],[FirstInit],[Version] from [PMEDocMValuesVersionFlags];

/*
--Drop cloned tables
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocDictList_clone003') AND type = 'U')
BEGIN
	DROP INDEX [PMEDocDictList_IndexCatIDAttrIDDictID_clone003] ON [PMEDocDictList_clone003]
	DROP INDEX [PMEDocDictList_IndexDocIDCatIDAttrIDDictID_clone003] ON [dbo].[PMEDocDictList_clone003]
	DROP TABLE [PMEDocDictList_clone003]
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesHistoryData_clone003') AND type = 'U')
BEGIN
	DROP TABLE [PMEDocMValuesHistoryData_clone003]
END
IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValuesHistoryData_clone003') AND type = 'U')
BEGIN
	DROP TABLE [PMEDocMValuesVersionFlags_clone003]
END
*/