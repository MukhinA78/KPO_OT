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
	[IsShowInFacet] [bit] NOT NULL  DEFAULT ((0)),
	[SortOrder] [int] NULL,
	[DateFormat] [nvarchar](64) NULL
)')
END