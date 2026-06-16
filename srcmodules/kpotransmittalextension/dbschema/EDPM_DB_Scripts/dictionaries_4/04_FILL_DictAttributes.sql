DECLARE @Tmp TABLE(ID numeric(10,0), DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
		,DisplayOrder int,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
		,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsRequired bit)
		
-- KPO_EDPM_ProjectNames
INSERT @Tmp SELECT 50035, (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_ProjectNames'),
		N'Attr_RecordID', N'Integer', 0,0,1,1,0,0,N'',1,1,NULL,NULL,0
INSERT @Tmp SELECT 50036, (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_ProjectNames'),
		N'Attr_Code', N'String', 1,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 50037, (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_ProjectNames'),
		N'Attr_Description', N'String', 2,1,1,1,1,1,N'-',1,0,NULL,NULL,1
		
-- KPO_EDPM_SupplierNames
INSERT @Tmp SELECT 50038, (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_SupplierNames'),
		N'Attr_RecordID', N'Integer', 0,0,1,1,0,0,N'',1,1,NULL,NULL,0
INSERT @Tmp SELECT 50039, (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_SupplierNames'),
		N'Attr_Code', N'String', 1,1,1,1,1,1,N'',1,0,NULL,NULL,1
INSERT @Tmp SELECT 50040, (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_SupplierNames'),
		N'Attr_Description', N'String', 2,1,1,1,1,1,N'-',1,0,NULL,NULL,1
		
SET IDENTITY_INSERT [PMEDocs_DictionariesAttrs] ON
MERGE INTO [PMEDocs_DictionariesAttrs] wt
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
				wt.[IsRequired] = t.[IsRequired]
	WHEN NOT MATCHED THEN
		INSERT
			([ID],[DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
			,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired])
		VALUES
			(t.[ID],t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
			,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired]);
SET IDENTITY_INSERT [PMEDocs_DictionariesAttrs] OFF 
