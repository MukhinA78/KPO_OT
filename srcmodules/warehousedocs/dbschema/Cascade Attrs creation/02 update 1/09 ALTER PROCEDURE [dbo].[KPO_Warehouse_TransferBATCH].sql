

/****** Object:  StoredProcedure [dbo].[KPO_Warehouse_TransferBATCH]    Script Date: 20/01/2023 17:18:14 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[KPO_Warehouse_TransferBATCH]
AS
BEGIN

-- Region Transfer KPO_V_Warehouse_BATCH_RAW > KPO_Warehouse_BATCH_RAW
begin
	SET IDENTITY_INSERT KPO_Warehouse_BATCH_RAW ON;
	
		MERGE INTO dbo.KPO_Warehouse_BATCH_RAW T
		USING 
			(	SELECT *
				FROM dbo.KPO_V_Warehouse_BATCH_RAW
			) AS V
		ON V.Attr_RecordID = T.Attr_RecordID
		WHEN MATCHED 
		AND NOT			(T.[Attr_COCNum] collate Cyrillic_General_CI_AI = V.[Attr_COCNum] collate Cyrillic_General_CI_AI ) AND
						T.[Attr_PONum] collate Cyrillic_General_CI_AI = V.[Attr_PONum] collate Cyrillic_General_CI_AI AND
						T.[Attr_Batch] collate Cyrillic_General_CI_AI = V.[Attr_Batch] collate Cyrillic_General_CI_AI AND
						T.[Attr_POLineNum] = V.[Attr_POLineNum] AND
						T.[Attr_HeatNum] collate Cyrillic_General_CI_AI = V.[Attr_HeatNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_SerialNum] collate Cyrillic_General_CI_AI = V.[Attr_SerialNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_MatDocNum] collate Cyrillic_General_CI_AI = V.[Attr_MatDocNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_DeliveryNote] collate Cyrillic_General_CI_AI = V.[Attr_DeliveryNote] collate Cyrillic_General_CI_AI AND
						T.[Attr_ShipInvoice] collate Cyrillic_General_CI_AI = V.[Attr_ShipInvoice] collate Cyrillic_General_CI_AI AND
						T.[Attr_CertAvail] collate Cyrillic_General_CI_AI = V.[Attr_CertAvail] collate Cyrillic_General_CI_AI AND
						T.[Attr_OrderNum] collate Cyrillic_General_CI_AI = V.[Attr_OrderNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_ItemNum] collate Cyrillic_General_CI_AI = V.[Attr_ItemNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_StorageLocation] collate Cyrillic_General_CI_AI = V.[Attr_StorageLocation] collate Cyrillic_General_CI_AI
		THEN
			UPDATE SET	T.[Attr_COCNum] = V.[Attr_COCNum],
						T.[Attr_PONum] = V.[Attr_PONum],
						T.[Attr_Batch] = V.[Attr_Batch],
						T.[Attr_POLineNum] = V.[Attr_POLineNum],
						T.[Attr_HeatNum] = V.[Attr_HeatNum],
						T.[Attr_SerialNum] = V.[Attr_SerialNum],
						T.[Attr_MatDocNum] = V.[Attr_MatDocNum],
						T.[Attr_DeliveryNote] = V.[Attr_DeliveryNote],
						T.[Attr_ShipInvoice] = V.[Attr_ShipInvoice],
						T.[Attr_CertAvail] = V.[Attr_CertAvail],
						T.[Attr_OrderNum] = V.[Attr_OrderNum],
						T.[Attr_ItemNum] = V.[Attr_ItemNum],
						T.[Attr_StorageLocation] = V.[Attr_StorageLocation]
		WHEN NOT MATCHED THEN
			INSERT
				( Attr_RecordID, [Attr_COCNum],     [Attr_PONum],   [Attr_Batch],   [Attr_POLineNum],   [Attr_HeatNum],   [Attr_SerialNum], [Attr_MatDocNum],  [Attr_DeliveryNote],   [Attr_ShipInvoice],   [Attr_CertAvail],   [Attr_OrderNum],   [Attr_ItemNum], [Attr_StorageLocation], showInAttr, showInSearch )
			VALUES
				( V.Attr_RecordID, V.[Attr_COCNum], V.[Attr_PONum], V.[Attr_Batch], V.[Attr_POLineNum], V.[Attr_HeatNum], V.[Attr_SerialNum], V.[Attr_MatDocNum], V.[Attr_DeliveryNote], V.[Attr_ShipInvoice], V.[Attr_CertAvail], V.[Attr_OrderNum], V.[Attr_ItemNum], V.[Attr_StorageLocation], 1, 1 );		

		SET IDENTITY_INSERT KPO_Warehouse_BATCH_RAW OFF;
end

-- Region Transfer KPO_V_Warehouse_BATCH > KPO_Warehouse_BATCH
begin

SET IDENTITY_INSERT KPO_Warehouse_BATCH ON;
	
		MERGE INTO dbo.KPO_Warehouse_BATCH T
		USING 
			(	SELECT *
				FROM dbo.KPO_V_Warehouse_BATCH
			) AS V
		ON V.Attr_RecordID = T.Attr_RecordID
		WHEN MATCHED 
		AND NOT			(T.[Attr_COCNum] collate Cyrillic_General_CI_AI = V.[Attr_COCNum] collate Cyrillic_General_CI_AI ) AND
						T.[Attr_PONum] collate Cyrillic_General_CI_AI = V.[Attr_PONum] collate Cyrillic_General_CI_AI AND
						T.[Attr_Batch] collate Cyrillic_General_CI_AI = V.[Attr_Batch] collate Cyrillic_General_CI_AI AND
						T.[Attr_POLineNum] = V.[Attr_POLineNum] AND
						T.[Attr_HeatNum] collate Cyrillic_General_CI_AI = V.[Attr_HeatNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_SerialNum] collate Cyrillic_General_CI_AI = V.[Attr_SerialNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_MatDocNum] collate Cyrillic_General_CI_AI = V.[Attr_MatDocNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_DeliveryNote] collate Cyrillic_General_CI_AI = V.[Attr_DeliveryNote] collate Cyrillic_General_CI_AI AND
						T.[Attr_ShipInvoice] collate Cyrillic_General_CI_AI = V.[Attr_ShipInvoice] collate Cyrillic_General_CI_AI AND
						T.[Attr_CertAvail] collate Cyrillic_General_CI_AI = V.[Attr_CertAvail] collate Cyrillic_General_CI_AI AND
						T.[Attr_OrderNum] collate Cyrillic_General_CI_AI = V.[Attr_OrderNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_ItemNum] collate Cyrillic_General_CI_AI = V.[Attr_ItemNum] collate Cyrillic_General_CI_AI AND
						T.[Attr_StorageLocation] collate Cyrillic_General_CI_AI = V.[Attr_StorageLocation] collate Cyrillic_General_CI_AI
		THEN
			UPDATE SET	T.[Attr_COCNum] = V.[Attr_COCNum],
						T.[Attr_PONum] = V.[Attr_PONum],
						T.[Attr_Batch] = V.[Attr_Batch],
						T.[Attr_POLineNum] = V.[Attr_POLineNum],
						T.[Attr_HeatNum] = V.[Attr_HeatNum],
						T.[Attr_SerialNum] = V.[Attr_SerialNum],
						T.[Attr_MatDocNum] = V.[Attr_MatDocNum],
						T.[Attr_DeliveryNote] = V.[Attr_DeliveryNote],
						T.[Attr_ShipInvoice] = V.[Attr_ShipInvoice],
						T.[Attr_CertAvail] = V.[Attr_CertAvail],
						T.[Attr_OrderNum] = V.[Attr_OrderNum],
						T.[Attr_ItemNum] = V.[Attr_ItemNum],
						T.[Attr_StorageLocation] = V.[Attr_StorageLocation]
		WHEN NOT MATCHED THEN
			INSERT
				( Attr_RecordID, [Attr_COCNum],     [Attr_PONum],   [Attr_Batch],   [Attr_POLineNum],   [Attr_HeatNum],   [Attr_SerialNum], [Attr_MatDocNum],  [Attr_DeliveryNote],   [Attr_ShipInvoice],   [Attr_CertAvail],   [Attr_OrderNum],   [Attr_ItemNum], [Attr_StorageLocation], showInAttr, showInSearch )
			VALUES
				( V.Attr_RecordID, V.[Attr_COCNum], V.[Attr_PONum], V.[Attr_Batch], V.[Attr_POLineNum], V.[Attr_HeatNum], V.[Attr_SerialNum], V.[Attr_MatDocNum], V.[Attr_DeliveryNote], V.[Attr_ShipInvoice], V.[Attr_CertAvail], V.[Attr_OrderNum], V.[Attr_ItemNum], V.[Attr_StorageLocation], 1, 1 );		

		SET IDENTITY_INSERT KPO_Warehouse_BATCH OFF;
end
END
	
GO


