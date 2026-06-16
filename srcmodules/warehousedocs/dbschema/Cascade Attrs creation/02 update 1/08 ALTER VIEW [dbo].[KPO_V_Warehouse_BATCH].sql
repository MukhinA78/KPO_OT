

/****** Object:  View [dbo].[KPO_V_Warehouse_BATCH]    Script Date: 20/01/2023 17:16:07 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



ALTER VIEW [dbo].[KPO_V_Warehouse_BATCH] AS

	with batMin as 
	(	select min([Attr_RecordID]) [Attr_RecordID], Attr_ItemNum, Attr_Batch
		from dbo.KPO_Warehouse_BATCH_RAW
		group by Attr_ItemNum, Attr_Batch),
	bat as (
	select 
		bat.[Attr_RecordID],
		bat.[Attr_COCNum],
		bat.[Attr_PONum],
		bat.[Attr_Batch],
		bat.[Attr_POLineNum],
		bat.[Attr_HeatNum],
		bat.[Attr_SerialNum],
		bat.[Attr_MatDocNum],
		bat.[Attr_DeliveryNote],
		bat.[Attr_ShipInvoice],
		bat.[Attr_CertAvail],
		bat.[Attr_OrderNum],
		bat.[Attr_ItemNum],
		batLoc.[Attr_StorageLocation]
	from dbo.KPO_Warehouse_BATCH_RAW bat
	inner join batMin on batMin.[Attr_RecordID] = bat.[Attr_RecordID] and batMin.Attr_ItemNum = bat.Attr_ItemNum and batMin.Attr_Batch = bat.Attr_Batch 
	inner join dbo.KPO_Warehouse_BATCH_RAW batLoc on batLoc.Attr_ItemNum = bat.Attr_ItemNum and batLoc.Attr_Batch = bat.Attr_Batch )
	
	select bat1.[Attr_RecordID], bat1.[Attr_COCNum], bat1.[Attr_PONum], bat1.[Attr_Batch], bat1.[Attr_POLineNum], bat1.[Attr_HeatNum], bat1.[Attr_SerialNum], bat1.[Attr_MatDocNum], bat1.[Attr_DeliveryNote], bat1.[Attr_ShipInvoice], bat1.[Attr_CertAvail], bat1.[Attr_OrderNum], bat1.[Attr_ItemNum],
	 STUFF((SELECT ', ' + CAST(bat2.[Attr_StorageLocation] AS VARCHAR)
              FROM bat bat2
              WHERE bat2.[Attr_RecordID] = bat1.[Attr_RecordID] ORDER BY bat2.[Attr_StorageLocation] FOR XML PATH('')),1,1,'') [Attr_StorageLocation]
	from bat bat1
	group by [Attr_RecordID], [Attr_COCNum], [Attr_PONum], [Attr_Batch], [Attr_POLineNum], [Attr_HeatNum], [Attr_SerialNum], [Attr_MatDocNum], [Attr_DeliveryNote], [Attr_ShipInvoice], [Attr_CertAvail], [Attr_OrderNum], [Attr_ItemNum]

	
GO


