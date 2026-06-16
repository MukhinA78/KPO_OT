
DECLARE @Tmp TABLE(ID numeric(10,0), DictName NVARCHAR(256), DictDescr NVARCHAR(1028), languageCode nvarchar(11))

---- KPO_CG_PoA_Years
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_PoA_Years'),
		N'CG PoA Years',
		N'CG PoA Years',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_PoA_Years'),
		N'CG PoA Years',
		N'CG PoA Years',
		N'_ru_RU'
		
---- KPO_CG_DoA_Years
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_DoA_Years'),
		N'CG DoA Years',
		N'CG DoA Years',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_DoA_Years'),
		N'CG DoA Years',
		N'CG DoA Years',
		N'_ru_RU'

-- KPO_CG_PoA_Types
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_DoA_Types'),
		N'CG DoA Types',
		N'CG DoA Types',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_DoA_Types'),
		N'CG DoA Types',
		N'CG DoA Types',
		N'_ru_RU'

-- KPO_CG_PoA_Types
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_PoA_Types'),
		N'CG PoA Types',
		N'CG PoA Types',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_PoA_Types'),
		N'CG PoA Types',
		N'CG PoA Types',
		N'_ru_RU'

--KPO_CG_PoA_ApprovedBy
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_PoA_ApprovedBy'), 
		N'CG PoA Approved By',
		N'CG PoA Approved By',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_PoA_ApprovedBy'),
		N'CG PoA Approved By',
		N'CG PoA Approved By',
		N'_ru_RU'
	
--KPO_CG_DoA_ApprovedBy
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_DoA_ApprovedBy'), 
		N'CG DoA Approved By',
		N'CG DoA Approved By',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_DoA_ApprovedBy'),
		N'CG DoA Approved By',
		N'CG DoA Approved By',
		N'_ru_RU'

--KPO_CG_DoA_DirCom_Members
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_DoA_DirCom_Members'), 
		N'CG DoA DirCom Members',
		N'CG DoA DirCom Members',
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_CG_DoA_DirCom_Members'), 
		N'CG DoA DirCom Members',
		N'CG DoA DirCom Members',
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