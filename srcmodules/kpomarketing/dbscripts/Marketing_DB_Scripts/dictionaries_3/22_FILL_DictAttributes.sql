DECLARE @Tmp TABLE(ID numeric(10,0), DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
           ,DisplayOrder int,IsRequired bit,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
           ,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsShowInFacet bit, SortOrder int, [DateFormat] nvarchar(64))

-- KPO_Marketing_CS_Company
INSERT @Tmp SELECT 
			ID=33055, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_CS_Company'),
			InternalAttrName=N'Attr_RecordID',
			InternalDataType=N'Integer', 
			DisplayOrder=0,
			IsRequired=0,
			IsFiltering=0,
			IsShowInTable=0,
			IsShowInChoice=0,
			IsShowInAttribute=0,
			AttrDisplayType=0,
			AttrValuesDivider=N'',
			IsOrdering=0,
			IsAPrimaryKey=1,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=0,
			SortOrder=10000,
			[DateFormat]=NULL

INSERT @Tmp SELECT 
			ID=33056, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_CS_Company'),
			InternalAttrName=N'Attr_CompanyNameEng',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL

INSERT @Tmp SELECT 
			ID=33057, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_CS_Company'),
			InternalAttrName=N'Attr_CompanyNameRus',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL
			
-- KPO_Marketing_SI_Company
INSERT @Tmp SELECT 
			ID=33058, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_SI_Company'),
			InternalAttrName=N'Attr_RecordID',
			InternalDataType=N'Integer', 
			DisplayOrder=0,
			IsRequired=0,
			IsFiltering=0,
			IsShowInTable=0,
			IsShowInChoice=0,
			IsShowInAttribute=0,
			AttrDisplayType=0,
			AttrValuesDivider=N'',
			IsOrdering=0,
			IsAPrimaryKey=1,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=0,
			SortOrder=10000,
			[DateFormat]=NULL

INSERT @Tmp SELECT 
			ID=33059, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_SI_Company'),
			InternalAttrName=N'Attr_CompanyNameEng',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL
			
INSERT @Tmp SELECT 
			ID=33065, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_SI_Company'),
			InternalAttrName=N'Attr_ContractNameEng',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL

INSERT @Tmp SELECT 
			ID=33066, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_SI_Company'),
			InternalAttrName=N'Attr_Direction',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL

-- KPO_Marketing_MFP_Copy
INSERT @Tmp SELECT 
			ID=33060, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_MFP_Copy'),
			InternalAttrName=N'Attr_RecordID',
			InternalDataType=N'Integer', 
			DisplayOrder=0,
			IsRequired=0,
			IsFiltering=0,
			IsShowInTable=0,
			IsShowInChoice=0,
			IsShowInAttribute=0,
			AttrDisplayType=0,
			AttrValuesDivider=N'',
			IsOrdering=0,
			IsAPrimaryKey=1,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=0,
			SortOrder=10000,
			[DateFormat]=NULL

INSERT @Tmp SELECT 
			ID=33061, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_MFP_Copy'),
			InternalAttrName=N'Attr_NameEng',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL

			
INSERT @Tmp SELECT 
			ID=33062, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_MFP_Copy'),
			InternalAttrName=N'Attr_NameRus',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL

			
INSERT @Tmp SELECT 
			ID=33063, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_MFP_Copy'),
			InternalAttrName=N'Attr_PositionEng',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL
			
INSERT @Tmp SELECT 
			ID=33064, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_MFP_Copy'),
			InternalAttrName=N'Attr_PositionRus',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL

-- KPO_Marketing_SI_Direction
INSERT @Tmp SELECT 
			ID=33067, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_SI_Direction'),
			InternalAttrName=N'Attr_RecordID',
			InternalDataType=N'Integer', 
			DisplayOrder=0,
			IsRequired=0,
			IsFiltering=0,
			IsShowInTable=0,
			IsShowInChoice=0,
			IsShowInAttribute=0,
			AttrDisplayType=0,
			AttrValuesDivider=N'',
			IsOrdering=0,
			IsAPrimaryKey=1,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=0,
			SortOrder=10000,
			[DateFormat]=NULL

INSERT @Tmp SELECT 
			ID=33068, 
			DictId=(SELECT t.ID FROM dbo.PMEDocs_DictionariesList t WHERE t.TableName = N'KPO_Marketing_SI_Direction'),
			InternalAttrName=N'Attr_DirectionName',
			InternalDataType=N'String', 
			DisplayOrder=1,
			IsRequired=1,
			IsFiltering=1,
			IsShowInTable=1,
			IsShowInChoice=1,
			IsShowInAttribute=1,
			AttrDisplayType=1,
			AttrValuesDivider=N'',
			IsOrdering=1,
			IsAPrimaryKey=0,
			refDictId=NULL,
			refSubtypeId=NULL,
			IsShowInFacet=1,
			SortOrder=10001,
			[DateFormat]=NULL

SET IDENTITY_INSERT [PMEDocs_DictionariesAttrs] ON
MERGE INTO dbo.[PMEDocs_DictionariesAttrs] wt
	USING @Tmp t
	ON wt.DictId = t.DictId and wt.ID = t.ID
	WHEN MATCHED THEN
	UPDATE SET wt.[InternalAttrName] = t.[InternalAttrName],
				wt.[InternalDataType] = t.[InternalDataType],
				wt.[DisplayOrder] = t.[DisplayOrder],
				wt.[IsFiltering] = t.[IsFiltering],
				wt.[IsShowInTable] = t.[IsShowInTable],
				wt.[IsShowInChoice] = t.[IsShowInChoice],
				wt.[IsShowInAttribute] = t.[IsShowInAttribute],
				wt.[AttrDisplayType] = t.[AttrDisplayType],
				wt.[AttrValuesDivider] = t.[AttrValuesDivider],
				wt.[IsOrdering] = t.[IsOrdering],
				wt.[IsAPrimaryKey] = t.[IsAPrimaryKey],
				wt.[refDictId] = t.[refDictId],
				wt.[refSubtypeId] = t.[refSubtypeId],
				wt.[IsRequired] = t.[IsRequired],
				wt.[IsShowInFacet] = t.[IsShowInFacet],
				wt.[SortOrder] = t.[SortOrder],
				wt.[DateFormat] = t.[DateFormat]
	WHEN NOT MATCHED THEN
		INSERT
			([ID],[DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
			,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired],[IsShowInFacet],[SortOrder],[DateFormat])
		VALUES
			(t.[ID],t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
			,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired],t.[IsShowInFacet],t.[SortOrder],t.[DateFormat]);
SET IDENTITY_INSERT [PMEDocs_DictionariesAttrs] OFF	

