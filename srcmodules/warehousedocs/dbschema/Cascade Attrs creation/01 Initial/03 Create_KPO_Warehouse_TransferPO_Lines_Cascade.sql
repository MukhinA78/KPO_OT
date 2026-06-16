SET ANSI_NULLS ON

GO

CREATE PROCEDURE [dbo].[KPO_Warehouse_TransferPO_Lines_Cascade]
AS
BEGIN
	SET IDENTITY_INSERT dbo.KPO_Warehouse_PO_LINES_Cascade ON;

		MERGE INTO dbo.KPO_Warehouse_PO_LINES_Cascade T
		USING 
			(	SELECT Attr_RecordID, [Attr_PONum], [Attr_POLineNum], [Attr_ItemNum], [Attr_ItemDescription], [Attr_OrdUnit], [Attr_OrdQty], [Attr_COCNum]
				FROM dbo.KPO_V_Warehouse_PO_LINES_Cascade
			) AS V
		ON V.Attr_RecordID = T.Attr_RecordID
		WHEN MATCHED AND NOT (
						T.[Attr_PONum] collate Cyrillic_General_CI_AI = V.[Attr_PONum] collate Cyrillic_General_CI_AI AND
						T.[Attr_POLineNum] = V.[Attr_POLineNum] AND
						T.[Attr_ItemNum] collate Cyrillic_General_CI_AI = V.[Attr_ItemNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_ItemDescription] collate Cyrillic_General_CI_AI = V.[Attr_ItemDescription] collate Cyrillic_General_CI_AI AND
						T.[Attr_OrdUnit] collate Cyrillic_General_CI_AI = V.[Attr_OrdUnit] collate Cyrillic_General_CI_AI AND
						T.[Attr_OrdQty] = V.[Attr_OrdQty] AND
						T.[Attr_COCNum] collate Cyrillic_General_CI_AI = V.[Attr_COCNum] collate Cyrillic_General_CI_AI 
		)
		THEN
			UPDATE SET	T.[Attr_PONum] = V.[Attr_PONum],
						T.[Attr_POLineNum] = V.[Attr_POLineNum],
						T.[Attr_ItemNum] = V.[Attr_ItemNum],
						T.[Attr_ItemDescription] = V.[Attr_ItemDescription],
						T.[Attr_OrdUnit] = V.[Attr_OrdUnit],
						T.[Attr_OrdQty] = V.[Attr_OrdQty],
						T.[Attr_COCNum] = V.[Attr_COCNum]
		WHEN NOT MATCHED THEN
			INSERT
				(Attr_RecordID, Attr_PONum, Attr_POLineNum, Attr_ItemNum, Attr_ItemDescription, Attr_OrdUnit, Attr_OrdQty, Attr_COCNum, showInAttr, showInSearch )
			VALUES
				(V.Attr_RecordID, V.Attr_PONum, V.Attr_POLineNum, V.Attr_ItemNum, V.Attr_ItemDescription, V.Attr_OrdUnit, V.Attr_OrdQty, V.Attr_COCNum, 1, 1 );

		SET IDENTITY_INSERT dbo.KPO_Warehouse_PO_LINES_Cascade OFF;
END	
GO