CREATE VIEW [dbo].[SAP_EDMS_BATCH_RAW_MOD] AS
	with batMax as 
	(	select max(b.SYSTEM_ID) SYSTEM_ID, po.PONUM, b.MATNR, b.BATCH, b.LGORT
		from [dbo].[SAP_EDMS_PO] po
		inner join [dbo].[SAP_EDMS_PO] pox on pox.FIN_PO_NUM = po.FIN_PO_NUM and isnull(pox.PONUM, '') <> ''
		inner join [dbo].[SAP_EDMS_BATCH] b on pox.PONUM = b.PONUM
		where (isnull(po.PO_TYPE,N'') = N'ORIG' AND isnull(po.CATEGORY, N'') = N'F' and b.POITEM > 0) and isnull(po.PONUM, '') <> ''
		group by po.PONUM, b.MATNR, b.BATCH, b.LGORT)

	select 
		bat.[SYSTEM_ID] [Attr_RecordID],
		bat.[COCNUM] [Attr_COCNum],
		batMax.[PONUM] [Attr_PONum],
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
	from [dbo].[SAP_EDMS_BATCH] bat
	inner join batMax on batMax.SYSTEM_ID = bat.SYSTEM_ID 
GO


