ALTER TABLE dbo.KPO_FIN_CategoriesOfMemo
  ADD  Attr_IsMemo int NOT NULL DEFAULT 1
GO

DECLARE @Tmp TABLE(DictId numeric(10,0), InternalAttrName nvarchar(32),InternalDataType nvarchar(64)
		,DisplayOrder int,IsFiltering bit,IsShowInTable bit,IsShowInChoice bit,IsShowInAttribute bit,AttrDisplayType int
		,AttrValuesDivider nvarchar(16),IsOrdering bit,IsAPrimaryKey bit,refDictId numeric(10,0),refSubtypeId numeric(10,0),IsRequired bit,IsShowInFacet bit)

-- KPO_FIN_CategoriesOfMemo

INSERT @Tmp SELECT DictId=(SELECT t.ID
		FROM dbo.PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_FIN_CategoriesOfMemo'),
		InternalAttrName=N'Attr_IsMemo', InternalDataType=N'Integer',
		DisplayOrder=1,IsFiltering=1,IsShowInTable=1,IsShowInChoice=0,IsShowInAttribute=0,AttrDisplayType=1,
		AttrValuesDivider=N'',IsOrdering=1,IsAPrimaryKey=0,refDictId=NULL,refSubtypeId=NULL,IsRequired=1,IsShowInFacet=1


INSERT INTO [PMEDocs_DictionariesAttrs]
	([DictId],[InternalAttrName],[InternalDataType],[DisplayOrder],[IsFiltering],[IsShowInTable],[IsShowInChoice],[IsShowInAttribute]
	,[AttrDisplayType],[AttrValuesDivider],[IsOrdering],[IsAPrimaryKey],[refDictId],[refSubtypeId],[IsRequired],[IsShowInFacet])
select
	t.[DictId],t.[InternalAttrName],t.[InternalDataType],t.[DisplayOrder],t.[IsFiltering],t.[IsShowInTable],t.[IsShowInChoice],t.[IsShowInAttribute]
	,t.[AttrDisplayType],t.[AttrValuesDivider],t.[IsOrdering],t.[IsAPrimaryKey],t.[refDictId],t.[refSubtypeId],t.[IsRequired],t.[IsShowInFacet] from @Tmp t

	
DECLARE @Tmp1 TABLE(ID numeric(10,0),AttrName nvarchar(256),languageCode nvarchar(11))


-- KPO_FIN_CategoriesOfMemo
INSERT @Tmp1 SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_IsMemo'
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_FIN_CategoriesOfMemo')),
		N'Is Memo',N'_en_US'
INSERT @Tmp1 SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_IsMemo' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_FIN_CategoriesOfMemo')),
		N'Is Memo',N'_ru_RU'

--SET IDENTITY_INSERT [PMEDocs_AttrNames] ON
MERGE INTO [PMEDocs_AttrNames] wt
	USING @Tmp1 t
	ON wt.ID = t.ID and wt.languageCode = t.languageCode
	WHEN MATCHED THEN
	UPDATE SET wt.[AttrName] = t.[AttrName]
	WHEN NOT MATCHED THEN
		INSERT
			([ID]
			,[AttrName]
			,[languageCode])
		VALUES
			(t.[ID]
			,t.[AttrName]
			,t.[languageCode]);
--SET IDENTITY_INSERT [PMEDocs_AttrNames] OFF
			
Update [KPO_FIN_CategoriesOfMemo]
	SET [Attr_IsMemo] = 0
where Attr_MemoCategory = N'Invoices' or Attr_MemoCategory = N'Customs declarations'