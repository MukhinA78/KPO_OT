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
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_DictionariesList') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_DictionariesList](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[TableName] [nvarchar](256) NULL,
	[DictType] [bit] NOT NULL
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_AttrNames') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_AttrNames](
	[ID] [numeric](10, 0) NOT NULL,
	[AttrName] [nvarchar](256) NULL,
	[languageCode] [nvarchar](11) NULL
)')
END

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

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_DictionariesAttrs') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_DictionariesAttrs](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[DictId] [numeric](10, 0) NOT NULL,
	[InternalAttrName] [nvarchar](32) NOT NULL,	
	[InternalDataType] [nvarchar](64) NOT NULL,
	[DisplayOrder] [int] NOT NULL CONSTRAINT [DF_PMEDocs_DictionariesAttrs_DisplayOrder]  DEFAULT ((1)),
	[IsRequired] [bit] NOT NULL,
	[IsFiltering] [bit] NOT NULL CONSTRAINT [DF_PMEDocs_DictionariesAttrs_IsFiltering]  DEFAULT ((0)),
	[IsShowInTable] [bit] NOT NULL CONSTRAINT [DF_PMEDocs_DictionariesAttrs_IsShowInTable]  DEFAULT ((1)),
	[IsShowInChoice] [bit] NOT NULL CONSTRAINT [DF_PMEDocs_DictionariesAttrs_IsShowInChoice]  DEFAULT ((1)),
	[IsShowInAttribute] [bit] NOT NULL CONSTRAINT [DF_PMEDocs_DictionariesAttrs_IsShowInAttribute]  DEFAULT ((1)),
	[AttrDisplayType] [int] NOT NULL,
	[AttrValuesDivider] [nvarchar](16) NOT NULL,
	[IsOrdering] [bit] NOT NULL CONSTRAINT [DF_PMEDocs_DictionariesAttrs_IsOrdering]  DEFAULT ((0)),
	[IsAPrimaryKey] [bit] NOT NULL CONSTRAINT [DF_PMEDocs_DictionariesAttrs_IsAPrimaryKey]  DEFAULT ((0)),
	[refDictId] [numeric](10, 0) NULL,
	[refSubtypeId] [numeric](10, 0) NULL,
	[IsShowInFacet] [bit] NOT NULL  DEFAULT ((0))
)')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_CreatedCompaundDocs') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_CreatedCompaundDocs](
	[NodeID] [int] NOT NULL,
	[NodeName] [nvarchar](256) NULL,
	[IsCategoryCreated] [bit] NOT NULL CONSTRAINT [DF_PMEDocs_CreatedCompaundDocs_IsCategoryCreated]  DEFAULT ((0))
	CONSTRAINT [PK_PMEDocs_CreatedCompaundDocs] PRIMARY KEY CLUSTERED 
	(
		[NodeID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]')
END

IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_DictionariesAttrs') AND type = 'U')
AND NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID('PMEDocs_DictionariesAttrs') and name='IsShowInFacet')
BEGIN

	EXEC('ALTER TABLE [PMEDocs_DictionariesAttrs] ADD [IsShowInFacet] [bit] NOT NULL  DEFAULT ((0));')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocDictList') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocDictList](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[DocID] [bigint] NOT NULL,
	[CatID] [bigint] NOT NULL,
	[AttrID] [bigint] NOT NULL,
	[DictID] [bigint] NOT NULL,
	[RecID] [bigint] NOT NULL,
	[Version] [bigint] NOT NULL
) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocMValues') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocMValues]( [Value] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	 [Field] [int] NOT NULL
	) ON [PRIMARY]')
END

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

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DictsRecordsRights') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_DictsRecordsRights](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[DictionaryID] [bigint] NOT NULL,
	[RecordID] [bigint] NOT NULL,
	[RoleID] [bigint] NOT NULL,
	[RoleName] [nvarchar](max) NULL,
	[RoleType] [int] NOT NULL
) ON [PRIMARY]')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MDicts_Values') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_MDicts_Values](
	[ID] [numeric](10, 0)  IDENTITY(1,1) NOT NULL,
	[Value] [bigint] NOT NULL,
	[RecordID] [bigint] NULL,
	[DictID] [bigint] NULL,
	[Binded] [bit] NOT NULL DEFAULT ((0))
	)
	CREATE UNIQUE CLUSTERED INDEX [KPO_MDicts_Values_Index] ON [dbo].[KPO_MDicts_Values]
	(
		[Value] ASC,
		[RecordID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MDicts_HistValues') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_MDicts_HistValues](
	[ID] [numeric](10, 0)  IDENTITY(1,1) NOT NULL,
	[Value] [bigint] NOT NULL,
	[RecordID] [bigint] NULL
	)
	CREATE UNIQUE CLUSTERED INDEX [KPO_MDicts_HistValues_Index] ON [KPO_MDicts_HistValues]
	(
		[Value] ASC,
		[RecordID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MDicts_DisplayValues') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_MDicts_DisplayValues](
	[ID] [numeric](10, 0)  IDENTITY(1,1) NOT NULL,
	[Value] [bigint] NOT NULL,
	[DisplayValue] [nvarchar](max) NULL
	)
	CREATE UNIQUE CLUSTERED INDEX [KPO_MDicts_DisplayValues_Index] ON [KPO_MDicts_DisplayValues]
	(
		[Value] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
	')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_DictsFilters') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_DictsFilters](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[SecondaryDictID] [bigint] NOT NULL,
	[SecondaryAttributeID] [bigint] NOT NULL,
	[Condition] [nvarchar](20) NOT NULL,
	[PrimaryDictID] [bigint] NOT NULL,
	[PrimaryAttributeID] [bigint] NOT NULL,
	[AndOr] [nvarchar](5) NULL,
	[Order] [int] NOT NULL
	) 
	CREATE NONCLUSTERED INDEX [KPO_DictsFilters_Index1] ON [KPO_DictsFilters]
	(
		[PrimaryDictID] ASC,
		[PrimaryAttributeID] ASC
	)
	WITH ( PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON )
	CREATE NONCLUSTERED INDEX [KPO_DictsFilters_Index2] ON [KPO_DictsFilters]
	(
		[SecondaryDictID] ASC,
		[SecondaryAttributeID] ASC
	)
	WITH ( PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON
	)
	ON [PRIMARY]
')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_MainDictsForFilters') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_MainDictsForFilters](
	[ID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[SecondaryDictID] [bigint] NOT NULL,
	[PrimaryDictID] [bigint] NOT NULL,
	[AndOr] [nvarchar](5) NULL,
	[Order] [int] NOT NULL
	)
	CREATE NONCLUSTERED INDEX [KPO_MainDictsForFilters_Index1] ON [KPO_MainDictsForFilters]
	(
		[PrimaryDictID] ASC
	)
	WITH ( PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON )
	CREATE NONCLUSTERED INDEX [KPO_MainDictsForFilters_Index2] ON [KPO_MainDictsForFilters]
	(
		[SecondaryDictID] ASC
	)
	WITH ( PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON )
	ON [PRIMARY]
')
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DictsPerm' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_DictsPerm] (
	[ID] [numeric](10, 0) IDENTITY( 1, 1 ) NOT NULL,
	[DictID] [bigint] NOT NULL,
	[GroupID] [bigint] NOT NULL,
	[GroupName] [nvarchar](250) NOT NULL,
	[Mask] [bigint] NOT NULL
) ON [PRIMARY]')
END