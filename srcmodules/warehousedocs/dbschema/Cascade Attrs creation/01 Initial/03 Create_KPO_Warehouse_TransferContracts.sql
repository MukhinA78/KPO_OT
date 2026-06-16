/****** Object:  StoredProcedure [dbo].[KPO_Warehouse_TransferContracts]    Script Date: 22/09/2022 16:56:36 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[KPO_Warehouse_TransferContracts]
AS
BEGIN
	SET IDENTITY_INSERT dbo.KPO_Warehouse_Contracts ON;
	
		MERGE INTO dbo.KPO_Warehouse_Contracts T
		USING 
			(	SELECT Attr_RecordID, Attr_VendorName, Attr_Description, Attr_Prefix, Attr_PONum, Attr_COCNum, Attr_VendorNum, Attr_Department
				FROM dbo.KPO_V_Warehouse_Contracts
			) AS V
		ON V.Attr_RecordID = T.Attr_RecordID
		WHEN MATCHED AND NOT (
						T.Attr_VendorName collate Cyrillic_General_CI_AI = V.Attr_VendorName collate Cyrillic_General_CI_AI AND
						T.Attr_Description collate Cyrillic_General_CI_AI = V.Attr_Description collate Cyrillic_General_CI_AI AND
						T.Attr_Prefix collate Cyrillic_General_CI_AI = V.Attr_Prefix collate Cyrillic_General_CI_AI AND
						T.Attr_PONum collate Cyrillic_General_CI_AI = V.Attr_PONum collate Cyrillic_General_CI_AI AND
						T.Attr_COCNum collate Cyrillic_General_CI_AI = V.Attr_COCNum collate Cyrillic_General_CI_AI AND
						T.Attr_VendorNum collate Cyrillic_General_CI_AI = V.Attr_VendorNum collate Cyrillic_General_CI_AI AND
						T.Attr_Department collate Cyrillic_General_CI_AI = V.Attr_Department collate Cyrillic_General_CI_AI
		)
		THEN
			UPDATE SET	T.Attr_VendorName = V.Attr_VendorName, 
						T.Attr_Description = V.Attr_Description, 
						T.Attr_Prefix = V.Attr_Prefix, 
						T.Attr_PONum = V.Attr_PONum, 
						T.Attr_COCNum = V.Attr_COCNum, 
						T.Attr_VendorNum = V.Attr_VendorNum, 
						T.Attr_Department = V.Attr_Department
		WHEN NOT MATCHED THEN
			INSERT
				(Attr_RecordID, Attr_VendorName, Attr_Description, Attr_Prefix, Attr_PONum, Attr_COCNum, Attr_VendorNum, Attr_Department, showInAttr, showInSearch )
			VALUES
				(V.Attr_RecordID, V.Attr_VendorName, V.Attr_Description, V.Attr_Prefix, V.Attr_PONum, V.Attr_COCNum, V.Attr_VendorNum, V.Attr_Department, 1, 1 );
		
		SET IDENTITY_INSERT dbo.KPO_Warehouse_Contracts OFF;
END	
GO
