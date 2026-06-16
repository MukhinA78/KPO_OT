DECLARE @Tmp TABLE(ID numeric(10,0),AttrName nvarchar(256),languageCode nvarchar(11))


-- KPO_Marketing_MFP_CompanyCPC
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'ID',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_CompanyNameEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'Company Name Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_CompanyNameEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'Company Name Eng',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_CompanyNameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'Company Name Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_CompanyNameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'Company Name Rus',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_ContractId' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'Contract Id',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_ContractId' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'Contract Id',N'_ru_RU'
		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_ContractDate' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'Contract Date',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_ContractDate' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanyCPC')), 
		N'Contract Date',N'_ru_RU'

-- KPO_Marketing_MFP_CompanySub
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'ID',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_CompanyNameEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'Company Name Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_CompanyNameEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'Company Name Eng',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_CompanyNameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'Company Name Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_CompanyNameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'Company Name Rus',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_ContractId' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'Contract Id',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_ContractId' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'Contract Id',N'_ru_RU'
		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_ContractDate' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'Contract Date',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_ContractDate' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_CompanySub')), 
		N'Contract Date',N'_ru_RU'

-- KPO_Marketing_MFP_Sender
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'ID',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_NameEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'Name Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_NameEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'Name Eng',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_NameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'Name Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_NameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'Name Rus',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_PositionEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'Position Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_PositionEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'Position Eng',N'_ru_RU'
		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_PositionRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'Position Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_PositionRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Sender')), 
		N'Position Rus',N'_ru_RU'	

-- KPO_Marketing_MFP_Receiver
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'ID',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_NameEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'Name Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_NameEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'Name Eng',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_NameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'Name Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_NameRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'Name Rus',N'_ru_RU'	

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_PositionEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'Position Eng',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_PositionEng' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'Position Eng',N'_ru_RU'
		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_PositionRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'Position Rus',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_PositionRus' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Marketing_MFP_Receiver')), 
		N'Position Rus',N'_ru_RU'	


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