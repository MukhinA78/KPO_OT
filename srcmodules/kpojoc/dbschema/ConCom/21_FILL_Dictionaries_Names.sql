
DECLARE @Tmp TABLE(ID numeric(10,0), DictName NVARCHAR(256), DictDescr NVARCHAR(1028), languageCode nvarchar(11))

-- KPO_ConCom_Document_Types
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_ConCom_Document_Types'),
		N'ConCom Document Types',
		N'ConCom Document Types',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_ConCom_Document_Types'),
		N'ConCom Document Types',
		N'ConCom Document Types',
		N'_ru_RU'

--KPO_ConCom_Statuses
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_ConCom_Statuses'),
		N'ConCom Statuses',
		N'ConCom Statuses',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_ConCom_Statuses'),
		N'ConCom Statuses',
		N'ConCom Statuses',
		N'_ru_RU'
	
--KPO_JOC_Resolution_Years
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_ConCom_Years'),
		N'ConCom Years',
		N'ConCom Years',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_ConCom_Years'),
		N'ConCom Years',
		N'ConCom Years',
		N'_ru_RU'
		
--KPO_ConCom_EMail_Subjects
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_ConCom_EMail_Subjects'), 
		N'ConCom eMail subjects', 
		N'ConCom eMail subjects', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_ConCom_EMail_Subjects'), 
		N'ConCom eMail subjects', 
		N'ConCom eMail subjects', 
		N'_ru_RU'

MERGE INTO [PMEDocs_DictNames] wt
	USING @Tmp t
	ON wt.ID = t.ID	and wt.languageCode = t.languageCode
	WHEN MATCHED THEN 
		UPDATE SET wt.DictName = t.DictName, wt.DictDescr = t.DictDescr
	WHEN NOT MATCHED THEN
		INSERT
			([ID], [DictName], [DictDescr], [languageCode])
		VALUES
			(t.[ID], t.[DictName], t.[DictDescr], t.[languageCode]);	

