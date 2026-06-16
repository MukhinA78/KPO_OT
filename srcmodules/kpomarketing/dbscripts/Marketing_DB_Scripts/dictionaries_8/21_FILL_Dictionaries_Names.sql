
DECLARE @Tmp TABLE(ID numeric(10,0), DictName NVARCHAR(256), DictDescr NVARCHAR(1028), languageCode nvarchar(11))

---- KPO_Marketing_AOA_ContractorSigner
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_AOA_ContractorSigner'), 
		N'Marketing AOA Contractor Signer', 
		N'Marketing AOA Contractor Signer', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Marketing_AOA_ContractorSigner'), 
		N'Marketing AOA Contractor Signer', 
		N'Marketing AOA Contractor Signer', 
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


