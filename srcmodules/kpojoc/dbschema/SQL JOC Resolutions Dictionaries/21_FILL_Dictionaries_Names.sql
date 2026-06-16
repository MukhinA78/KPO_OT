
DECLARE @Tmp TABLE(ID numeric(10,0), DictName NVARCHAR(256), DictDescr NVARCHAR(1028), languageCode nvarchar(11))

---- KPO_JOC_Resolution_Document_Types
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_Document_Types'), 
		N'JOC Resolution Types', 
		N'JOC Resolution Types', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_Document_Types'), 
		N'JOC Resolution Types', 
		N'JOC Resolution Types', 
		N'_ru_RU'

-- KPO_JOC_Resolution_Subjects
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_Subjects'), 
		N'JOC Resolution Subjects', 
		N'JOC Resolution Subjects', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_Subjects'), 
		N'JOC Resolution Subjects', 
		N'JOC Resolution Subjects', 
		N'_ru_RU'

--KPO_JOC_Resolution_Statuses
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_Statuses'), 
		N'JOC Resolution Statuses', 
		N'JOC Resolution Statuses', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_Statuses'), 
		N'JOC Resolution Statuses', 
		N'JOC Resolution Statuses', 
		N'_ru_RU'
	
--KPO_JOC_Resolution_Years
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_Years'), 
		N'JOC Resolution Years', 
		N'JOC Resolution Years', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_Years'), 
		N'JOC Resolution Years', 
		N'JOC Resolution Years', 
		N'_ru_RU'		

--KPO_JOC_Resolution_EMail_Templates
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_EMail_Templates'), 
		N'JOC Resolution eMail templates', 
		N'JOC Resolution eMail templates', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_EMail_Templates'), 
		N'JOC Resolution eMail templates', 
		N'JOC Resolution eMail templates', 
		N'_ru_RU'
		
--KPO_JOC_Resolution_EMail_Subjects
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_EMail_Subjects'), 
		N'JOC Resolution eMail subjects', 
		N'JOC Resolution eMail subjects', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_JOC_Resolution_EMail_Subjects'), 
		N'JOC Resolution eMail subjects', 
		N'JOC Resolution eMail subjects', 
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


