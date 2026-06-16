DECLARE @Tmp TABLE(ID numeric(10,0),AttrName nvarchar(256),languageCode nvarchar(11))

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_EDPM_SupplierDocType')), 
		'ID','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_EDPM_SupplierDocType')), 
		'ID','_ru_RU'	
		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_NameENG' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_EDPM_SupplierDocType')), 
		'Name ENG','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_NameENG' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_EDPM_SupplierDocType')), 
		'Name ENG','_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_NameRU' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_EDPM_SupplierDocType')), 
		'Name RU','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_NameRU' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_EDPM_SupplierDocType')), 
		'Name RU','_ru_RU'	


delete from [PMEDocs_AttrNames] where ID in (
select ID from [PMEDocs_AttrNames] u where (select COUNT(1) cnt from [PMEDocs_AttrNames] t where u.ID=t.ID and u.[languageCode]=t.[languageCode]) > 1);
		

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