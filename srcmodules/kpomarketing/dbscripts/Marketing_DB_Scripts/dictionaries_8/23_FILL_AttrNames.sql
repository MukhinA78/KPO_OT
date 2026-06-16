DECLARE @Tmp TABLE(ID numeric(10,0),AttrName nvarchar(256),languageCode nvarchar(11))

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'ID','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'ID','_ru_RU'	
		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_RecordName' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Record Name','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_RecordName' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Record Name','_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_ContractorID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Contractor ID','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_ContractorID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Contractor ID','_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_ContractorRepresenterEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Contractor Representer Eng','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_ContractorRepresenterEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Contractor Representer Eng','_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_ContractorRepresenterRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Contractor Representer Rus','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_ContractorRepresenterRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Contractor Representer Rus','_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_PositionContrRepresenterEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Position Contractor Representer Eng','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_PositionContrRepresenterEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Position Contractor Representer Eng','_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_PositionContrRepresenterRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Position Contractor Representer Rus','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_PositionContrRepresenterRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Position Contractor Representer Rus','_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_BuyerNameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Buyer Name Rus','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_BuyerNameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Buyer Name Rus','_ru_RU'
		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_DocumentEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Document Eng','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_DocumentEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Document Eng','_ru_RU'

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_DocumentRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Document Rus','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_DocumentRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Document Rus','_ru_RU'

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_Default' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Default','_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = 'Attr_Default' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = 'KPO_Marketing_AOA_ContractorSigner')), 
		'Default','_ru_RU'		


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