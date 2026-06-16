DECLARE @Tmp TABLE(DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
		,DisplayOrder int,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
		,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsRequired bit,IsShowInFacet bit, SortOrder int)


INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'),
		InternalAttrName=N'Attr_MatDocNum', InternalDataType=N'String', 
		DisplayOrder=7,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=1,SortOrder=6

INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_COCPrefix', InternalDataType=N'String', 
		DisplayOrder=0,IsFiltering=1,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0,SortOrder=0

INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'),
		InternalAttrName=N'Attr_FinNum', InternalDataType=N'String', 
		DisplayOrder=0,IsFiltering=1,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0,SortOrder=0

INSERT INTO [PMEDocs_DictionariesAttrs]
	([DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
	,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired],[IsShowInFacet],SortOrder)
select
	t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
	,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired],t.[IsShowInFacet],t.SortOrder from @Tmp t
