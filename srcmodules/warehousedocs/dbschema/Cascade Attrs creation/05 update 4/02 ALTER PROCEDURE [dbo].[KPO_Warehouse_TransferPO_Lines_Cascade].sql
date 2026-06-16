ALTER PROCEDURE [dbo].[KPO_Warehouse_TransferPO_Lines_Cascade]
AS
BEGIN

		MERGE INTO dbo.KPO_Warehouse_PO_LINES_Cascade T
		USING 
			(	SELECT Attr_RecordID, [Attr_PONum], [Attr_POLineNum], [Attr_ItemNum], [Attr_ItemDescription], [Attr_OrdUnit], [Attr_OrdQty], [Attr_COCNum]
				FROM [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO_LINES_MOD]
			) AS V
		ON	isnull(V.[Attr_PONum],'') collate Cyrillic_General_CI_AI = isnull(T.[Attr_PONum],'') collate Cyrillic_General_CI_AI 
			and isnull(V.[Attr_POLineNum], 0) = isnull(T.[Attr_POLineNum], 0) 
		WHEN MATCHED AND NOT (
						isnull(T.[Attr_ItemNum],'') collate Cyrillic_General_CI_AI = isnull(V.[Attr_ItemNum],'') collate Cyrillic_General_CI_AI AND
						isnull(T.[Attr_ItemDescription],'') collate Cyrillic_General_CI_AI = isnull(V.[Attr_ItemDescription],'') collate Cyrillic_General_CI_AI AND
						isnull(T.[Attr_OrdUnit],'') collate Cyrillic_General_CI_AI = isnull(V.[Attr_OrdUnit],'') collate Cyrillic_General_CI_AI AND
						isnull(T.[Attr_OrdQty], 0) = isnull(V.[Attr_OrdQty], 0) AND
						isnull(T.[Attr_COCNum],'') collate Cyrillic_General_CI_AI = isnull(V.[Attr_COCNum],'') collate Cyrillic_General_CI_AI 
		)
		THEN
			UPDATE SET	T.[Attr_ItemNum] = V.[Attr_ItemNum],
						T.[Attr_ItemDescription] = V.[Attr_ItemDescription],
						T.[Attr_OrdUnit] = V.[Attr_OrdUnit],
						T.[Attr_OrdQty] = V.[Attr_OrdQty],
						T.[Attr_COCNum] = V.[Attr_COCNum]
		WHEN NOT MATCHED THEN
			INSERT
				(Attr_PONum, Attr_POLineNum, Attr_ItemNum, Attr_ItemDescription, Attr_OrdUnit, Attr_OrdQty, Attr_COCNum, showInAttr, showInSearch )
			VALUES
				(V.Attr_PONum, V.Attr_POLineNum, V.Attr_ItemNum, V.Attr_ItemDescription, V.Attr_OrdUnit, V.Attr_OrdQty, V.Attr_COCNum, 1, 1 );

END
GO


