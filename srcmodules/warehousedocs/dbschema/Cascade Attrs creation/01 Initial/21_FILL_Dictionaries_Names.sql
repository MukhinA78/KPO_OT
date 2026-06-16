
DECLARE @Tmp TABLE(ID numeric(10,0), DictName NVARCHAR(256), DictDescr NVARCHAR(1028), languageCode nvarchar(11))

---- KPO_Warehouse_Contracts
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'), 
		N'Warehouse Contracts', 
		N'Warehouse Contracts', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Contracts'), 
		N'Warehouse Contracts', 
		N'Warehouse Contracts', 
		N'_ru_RU'

---- KPO_Warehouse_COCs
/*
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_COCs'), 
		N'Warehouse Call-Off Contracts', 
		N'Warehouse Call-Off Contracts', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_COCs'), 
		N'Warehouse Call-Off Contracts', 
		N'Warehouse Call-Off Contracts', 
		N'_ru_RU'
*/
---- KPO_Warehouse_PO_LINES_Cascade
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'), 
		N'Warehouse PO Lines Cascade', 
		N'Warehouse PO Lines Cascade', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_PO_LINES_Cascade'), 
		N'Warehouse PO Lines Cascade', 
		N'Warehouse PO Lines Cascade', 
		N'_ru_RU'

---- KPO_Warehouse_Materials_Cascade
/*
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Materials_Cascade'), 
		N'Warehouse Materials Cascade', 
		N'Warehouse Materials Cascade', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_Materials_Cascade'), 
		N'Warehouse Materials Cascade', 
		N'Warehouse Materials Cascade', 
		N'_ru_RU'
*/
---- KPO_Warehouse_BATCH
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'), 
		N'Warehouse BATCH', 
		N'Warehouse BATCH', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_Warehouse_BATCH'), 
		N'Warehouse BATCH', 
		N'Warehouse BATCH', 
		N'_ru_RU'
---- KPO_Warehouse_DELIVERY_NODE
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_DELIVERY_NOTE'), 
		N'Warehouse DELIVERY NOTE', 
		N'Warehouse DELIVERY NOTE', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_DELIVERY_NOTE'), 
		N'Warehouse DELIVERY NOTE', 
		N'Warehouse DELIVERY NOTE', 
		N'_ru_RU'
---- KPO_Warehouse_SHIP_INVOICE
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_SHIP_INVOICE'), 
		N'Warehouse SHIPPING INVOICE', 
		N'Warehouse SHIPPING INVOICE', 
		N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesList t
		WHERE t.TableName = N'KPO_V_Warehouse_SHIP_INVOICE'), 
		N'Warehouse SHIPPING INVOICE', 
		N'Warehouse SHIPPING INVOICE', 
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