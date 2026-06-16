DECLARE @Tmp TABLE(DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
		,DisplayOrder int,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
		,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsRequired bit,IsShowInFacet bit)

-- KPO_FIN_Memo_Types
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_Memo_Types'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_Memo_Types'),
		InternalAttrName=N'Attr_MemoType', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
-- KPO_FIN_CategoriesOfMemo
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_CategoriesOfMemo'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_CategoriesOfMemo'),
		InternalAttrName=N'Attr_MemoType', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_CategoriesOfMemo'),
		InternalAttrName=N'Attr_MemoCategory', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_CategoriesOfMemo'),
		InternalAttrName=N'Attr_FCApproval', InternalDataType=N'Integer',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_CategoriesOfMemo'),
		InternalAttrName=N'Attr_APApproval', InternalDataType=N'Integer',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_CategoriesOfMemo'),
		InternalAttrName=N'Attr_FAApproval', InternalDataType=N'Integer',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_CategoriesOfMemo'),
		InternalAttrName=N'Attr_TrApproval', InternalDataType=N'Integer',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1

-- KPO_FIN_Memo_MenagersRoles
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_Memo_MenagersRoles'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer',
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_Memo_MenagersRoles'),
		InternalAttrName=N'Attr_Abriviature', InternalDataType=N'String',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_Memo_MenagersRoles'),
		InternalAttrName=N'Attr_ECMFinishFolder', InternalDataType=N'Integer',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1


INSERT INTO [PMEDocs_DictionariesAttrs]
	([DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
	,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired],[IsShowInFacet])
select
	t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
	,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired],t.[IsShowInFacet] from @Tmp t
