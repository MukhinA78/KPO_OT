
DECLARE @Tmp TABLE(ID numeric(10,0), DictName NVARCHAR(256), DictDescr NVARCHAR(1028), languageCode nvarchar(11))

---- KPO_Marketing_AOA_PowerOfAttorney
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_AOA_PowerOfAttorney'), 
		N'Marketing AOA Power Of Attorney', 
		N'Marketing AOA Power Of Attorney', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_AOA_PowerOfAttorney'), 
		N'Marketing AOA Power Of Attorney', 
		N'Marketing AOA Power Of Attorney', 
		N'_ru_RU'

---- KPO_Marketing_AOA_Contractor
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_AOA_Contractor'), 
		N'Marketing AOA Contractor', 
		N'Marketing AOA Contractor', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_AOA_Contractor'), 
		N'Marketing AOA Contractor', 
		N'Marketing AOA Contractor', 
		N'_ru_RU'

---- KPO_Marketing_AOA_ContractNumber
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_AOA_ContractNumber'), 
		N'Marketing AOA Contract Number', 
		N'Marketing AOA Contract Number', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_AOA_ContractNumber'), 
		N'Marketing AOA Contract Number', 
		N'Marketing AOA Contract Number', 
		N'_ru_RU'

---- KPO_Marketing_ActsPeriod
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_ActsPeriod'), 
		N'Marketing Acts Period', 
		N'Marketing Acts Period', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_ActsPeriod'), 
		N'Marketing Acts Period', 
		N'Marketing Acts Period', 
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


