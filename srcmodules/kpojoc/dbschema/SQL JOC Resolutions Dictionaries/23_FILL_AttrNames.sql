DECLARE @Tmp TABLE(ID numeric(10,0),AttrName nvarchar(256),languageCode nvarchar(11))

-- KPO_JOC_Resolution_Document_Types
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Document_Types')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Document_Types')), 
		N'ID',N'_ru_RU'		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_DocumentType' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Document_Types')), 
		N'Type',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_DocumentType' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Document_Types')), 
		N'Тип',N'_ru_RU'		

-- KPO_JOC_Resolution_Subjects
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Subjects')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Subjects')), 
		N'ID',N'_ru_RU'		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Subject' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Subjects')), 
		N'Subject',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Subject' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Subjects')), 
		N'Subject',N'_ru_RU'	

-- KPO_JOC_Resolution_Statuses
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Statuses')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Statuses')), 
		N'ID',N'_ru_RU'		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Status' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Statuses')), 
		N'Status',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Status' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Statuses')), 
		N'Статус',N'_ru_RU'	

-- KPO_JOC_Resolution_Years
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Years')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Years')), 
		N'ID',N'_ru_RU'		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Year' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Years')), 
		N'Year',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_Year' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_Years')), 
		N'Год',N'_ru_RU'	

-- KPO_JOC_Resolution_EMail_Templates
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Templates')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Templates')), 
		N'ID',N'_ru_RU'		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_TemplateName' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Templates')), 
		N'Name',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_TemplateName' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Templates')), 
		N'Name',N'_ru_RU'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_TemplatePath' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Templates')), 
		N'Path',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_TemplatePath' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Templates')), 
		N'Path',N'_ru_RU'
		
-- KPO_JOC_Resolution_EMail_Subjects
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Subjects')), 
		N'ID',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_RecordID' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Subjects')), 
		N'ID',N'_ru_RU'		
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_TemplatePrefix' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Subjects')), 
		N'Name',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_TemplatePrefix' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_JOC_Resolution_EMail_Subjects')), 
		N'Name',N'_ru_RU'
		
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