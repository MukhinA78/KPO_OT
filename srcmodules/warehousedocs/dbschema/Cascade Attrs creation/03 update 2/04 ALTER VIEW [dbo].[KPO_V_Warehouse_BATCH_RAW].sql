
/****** Object:  View [dbo].[KPO_V_Warehouse_BATCH_RAW]    Script Date: 24/03/2023 17:38:21 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



ALTER VIEW [dbo].[KPO_V_Warehouse_BATCH_RAW] AS
	with batMin as 
	(	select min(b.SYSTEM_ID) SYSTEM_ID, b.MATNR, b.BATCH, b.LGORT
		from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_BATCH] b
		inner join [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO] po on po.PONUM = b.PONUM
		where (isnull(po.PO_TYPE,N'') = N'ORIG' AND isnull(po.CATEGORY, N'') = N'F' and b.POITEM > 0)
		group by b.MATNR, b.BATCH, b.LGORT)

	select 
		bat.[SYSTEM_ID] [Attr_RecordID],
		bat.[COCNUM] [Attr_COCNum],
		bat.[PONUM] [Attr_PONum],
		bat.[BATCH] [Attr_Batch],
		bat.[POITEM] [Attr_POLineNum],
		bat.[HEATNUM] [Attr_HeatNum],
		bat.[SERIALNUM] [Attr_SerialNum],
		bat.[MATDOCNUM] [Attr_MatDocNum],
		CASE WHEN trim( bat.[DELIVERY_NOTE] ) = N'N/A' or trim( bat.[DELIVERY_NOTE] ) = N'' THEN NULL ELSE bat.[DELIVERY_NOTE] END [Attr_DeliveryNote],
		CASE WHEN trim( bat.[SHIP_INVOICE] ) = N'N/A' or trim( bat.[SHIP_INVOICE] ) = N'' THEN NULL ELSE bat.[SHIP_INVOICE] END [Attr_ShipInvoice],
		bat.[CERT_AVAIL] [Attr_CertAvail],
		bat.[ORDERNUM] [Attr_OrderNum],
		bat.[MATNR] [Attr_ItemNum],
		bat.[LGORT] [Attr_StorageLocation]
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_BATCH] bat
	inner join batMin on batMin.SYSTEM_ID = bat.SYSTEM_ID and batMin.MATNR = bat.MATNR and batMin.BATCH = bat.BATCH and batMin.LGORT = bat.LGORT
GO


