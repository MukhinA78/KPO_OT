
DECLARE @Tmp TABLE(ID numeric(10,0), DictName NVARCHAR(256), DictDescr NVARCHAR(1028), languageCode nvarchar(11))

-- KPO_EDPM_DocumentClasses
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_DocumentClasses'), 
		N'EDPM Document classes', 
		N'EDPM Document classes', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_DocumentClasses'), 
		N'EDPM Document classes', 
		N'EDPM Document classes', 
		N'_ru_RU'

-- KPO_EDPM_EcmStatuses
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_EcmStatuses'), 
		N'EDPM ECM Statuses', 
		N'EDPM ECM Statuses', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_EcmStatuses'), 
		N'EDPM ECM Statuses', 
		N'EDPM ECM Statuses', 
		N'_ru_RU'
		
-- KPO_EDPM_RevisionNumbers
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_RevisionNumbers'), 
		N'EDPM Revision numbers', 
		N'EDPM Revision numbers', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_RevisionNumbers'), 
		N'EDPM Revision numbers', 
		N'EDPM Revision numbers', 
		N'_ru_RU'
		
-- KPO_EDPM_IssueReasons
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_IssueReasons'), 
		N'EDPM Issue reasons', 
		N'EDPM Issue reasons', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_IssueReasons'), 
		N'EDPM Issue reasons', 
		N'EDPM Issue reasons', 
		N'_ru_RU'

-- KPO_EDPM_PurchaseOrders
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_PurchaseOrders'), 
		N'EDPM Purchase orders', 
		N'EDPM Purchase orders', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_PurchaseOrders'), 
		N'EDPM Purchase orders', 
		N'EDPM Purchase orders', 
		N'_ru_RU'
		
-- KPO_EDPM_ReturnCodes
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_ReturnCodes'), 
		N'EDPM Return codes', 
		N'EDPM Return codes', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_EDPM_ReturnCodes'), 
		N'EDPM Return codes', 
		N'EDPM Return codes', 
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
