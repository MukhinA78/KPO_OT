DECLARE @Tmp TABLE(ID numeric(10,0),AttrName nvarchar(256),languageCode nvarchar(11))
		
-- KPO_EDPM_ProjectNames
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_ProjectNames')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_ProjectNames')), 
		N'ID',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Code' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_ProjectNames')), 
		N'Attr_Code',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Code' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_ProjectNames')), 
		N'Attr_Code',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Description' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_ProjectNames')), 
		N'Attr_Description',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Description' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_ProjectNames')), 
		N'Attr_Description',N'_ru_RU'
		
-- KPO_EDPM_SupplierNames
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_SupplierNames')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_SupplierNames')), 
		N'ID',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Code' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_SupplierNames')), 
		N'Attr_Code',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Code' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_SupplierNames')), 
		N'Attr_Code',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Description' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_SupplierNames')), 
		N'Attr_Description',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Description' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_EDPM_SupplierNames')), 
		N'Attr_Description',N'_ru_RU'
		
delete from [PMEDocs_AttrNames] where ID in (
select ID from [PMEDocs_AttrNames] u where (select COUNT(1) cnt from [PMEDocs_AttrNames] t where u.ID=t.ID and u.[languageCode]=t.[languageCode]) > 1);
		
--SET IDENTITY_INSERT [PMEDocs_AttrNames] ON
MERGE INTO [PMEDocs_AttrNames] wt
	USING @Tmp t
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