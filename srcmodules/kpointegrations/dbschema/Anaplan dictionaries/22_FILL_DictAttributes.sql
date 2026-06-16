DECLARE @Tmp TABLE(DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
			,DisplayOrder int,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
			,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsRequired bit,IsShowInFacet bit)

-- KPO_Anaplan_Package_Types
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Package_Types'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Package_Types'),
		InternalAttrName=N'Attr_Package_Type', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1

-- KPO_Anaplan_Departments
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Departments'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Departments'),
		InternalAttrName=N'Attr_Abbreviation', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Departments'),
		InternalAttrName=N'Attr_Name', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
-- KPO_Anaplan_Budget_Revisions
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Budget_Revisions'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Budget_Revisions'),
		InternalAttrName=N'Attr_Budget_Revision', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
-- KPO_Anaplan_Years
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Years'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Years'),
		InternalAttrName=N'Attr_Year', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
		
-- KPO_Anaplan_Budget_Categories
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Budget_Categories'),
		InternalAttrName=N'Attr_RecordID', InternalDataType=N'Integer', 
		DisplayOrder=0,IsFiltering=0,IsShowInTable=0,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=0,
		AttrValuesDivider=N'',IsOrdering=0,IsAPrimaryKey=1,refDictId=NULL,refSubtypeId=NULL,IsRequired=0,IsShowInFacet=0
INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Budget_Categories'),
		InternalAttrName=N'Attr_Category', InternalDataType=N'String', 
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=1,IsShowInAttribute=1,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1
	
INSERT INTO [PMEDocs_DictionariesAttrs]
	([DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
	,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired],[IsShowInFacet])
select
	t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
	,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired],t.[IsShowInFacet] from @Tmp t


