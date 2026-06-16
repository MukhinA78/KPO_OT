DECLARE @Tmp TABLE(ID numeric(10, 0), TableName NVARCHAR(256), DictType bit)

INSERT @Tmp SELECT 23020, N'KPO_Warehouse_Contracts', 0
--INSERT @Tmp SELECT 23021, N'KPO_Warehouse_COCs', 0
INSERT @Tmp SELECT 23022, N'KPO_Warehouse_PO_LINES_Cascade', 0
--INSERT @Tmp SELECT 23023, N'KPO_Warehouse_Materials_Cascade', 0
INSERT @Tmp SELECT 23024, N'KPO_Warehouse_BATCH', 0
INSERT @Tmp SELECT 23025, N'KPO_V_Warehouse_DELIVERY_NOTE', 0
INSERT @Tmp SELECT 23026, N'KPO_V_Warehouse_SHIP_INVOICE', 0

SET IDENTITY_INSERT [PMEDocs_DictionariesList] ON

MERGE INTO [PMEDocs_DictionariesList] wt
	USING @Tmp t
	ON wt.TableName = t.TableName
	WHEN MATCHED THEN 
		UPDATE SET wt.DictType = t.DictType
	WHEN NOT MATCHED THEN
		INSERT
			([ID], [TableName], [DictType])
		VALUES
			(t.[ID], t.[TableName], t.[DictType]);

SET IDENTITY_INSERT [PMEDocs_DictionariesList] OFF