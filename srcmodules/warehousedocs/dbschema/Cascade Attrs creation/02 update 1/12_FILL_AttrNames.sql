DECLARE @Tmp TABLE(ID numeric(10,0),AttrName nvarchar(256),languageCode nvarchar(11))

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_MatDocNum' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Warehouse_BATCH')), 
		N'Material Docnum',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_MatDocNum' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Warehouse_BATCH')), 
		N'Material Docnum',N'_ru_RU'

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_COCPrefix' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Warehouse_Contracts')), 
		N'COC Prefix',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_COCPrefix' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Warehouse_Contracts')), 
		N'COC Prefix',N'_ru_RU'

INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_FinNum' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Warehouse_Contracts')), 
		N'Fin PO Num',N'_en_US'
INSERT @Tmp SELECT (SELECT t.ID
		FROM PMEDocs_DictionariesAttrs t
		WHERE t.InternalAttrName = N'Attr_FinNum' 
		and t.DictId=(SELECT dl.ID FROM PMEDocs_DictionariesList dl
		WHERE dl.TableName = N'KPO_Warehouse_Contracts')), 
		N'Fin PO Num',N'_ru_RU'
		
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
--SET IDENTITY_INSERT [PMEDocs_AttrNames] OFFEDocs_AttrNames] OFF