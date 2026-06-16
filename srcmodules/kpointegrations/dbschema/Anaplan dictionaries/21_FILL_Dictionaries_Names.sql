
DECLARE @Tmp TABLE(ID numeric(10,0), DictName NVARCHAR(256), DictDescr NVARCHAR(1028), languageCode nvarchar(11))

-- KPO_Anaplan_Package_Types
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Package_Types'),
		N'Anaplan Package Types',
		N'Anaplan Package Types',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Package_Types'),
		N'Anaplan Package Types',
		N'Anaplan Package Types',
		N'_ru_RU'

--KPO_Anaplan_Departments
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Departments'),
		N'Anaplan Departments',
		N'Anaplan Departments',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Departments'),
		N'Anaplan Departments',
		N'Anaplan Departments',
		N'_ru_RU'
	
--KPO_Anaplan_Budget_Revisions
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Budget_Revisions'),
		N'Anaplan Budget Revisions',
		N'ConCom Years',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Budget_Revisions'),
		N'Anaplan Budget Revisions',
		N'Anaplan Budget Revisions',
		N'_ru_RU'
		
--KPO_Anaplan_Years
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Years'), 
		N'Anaplan Years', 
		N'Anaplan Years', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Years'), 
		N'Anaplan Years', 
		N'Anaplan Years', 
		N'_ru_RU'
		
--KPO_Anaplan_Budget_Categories
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Budget_Categories'), 
		N'Anaplan Budget Categories', 
		N'Anaplan Budget Categories', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Anaplan_Budget_Categories'), 
		N'Anaplan Budget Categories', 
		N'Anaplan Budget Categories', 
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

