USE [cstst210]
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_V_Warehouse_BATCH') AND type = 'V' )
BEGIN
	EXEC('
	CREATE VIEW [KPO_V_Warehouse_BATCH] AS
	with batMin as 
	(	select min(SYSTEM_ID) SYSTEM_ID, MATNR, BATCH, LGORT
		from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_BATCH]
		where POITEM > 0
		group by MATNR, BATCH, LGORT)

	select 
		bat.[SYSTEM_ID] [Attr_RecordID],
		bat.[COCNUM] [Attr_COCNum],
		bat.[PONUM] [Attr_PONum],
		bat.[BATCH] [Attr_Batch],
		bat.[POITEM] [Attr_POLineNum],
		bat.[HEATNUM] [Attr_HeatNum],
		bat.[SERIALNUM] [Attr_SerialNum],
		CASE WHEN RTRIM(LTRIM( bat.[DELIVERY_NOTE] )) = N''N/A'' or RTRIM(LTRIM( bat.[DELIVERY_NOTE] )) = N'''' THEN NULL ELSE bat.[DELIVERY_NOTE] END [Attr_DeliveryNote],
		CASE WHEN RTRIM(LTRIM( bat.[SHIP_INVOICE] )) = N''N/A'' or RTRIM(LTRIM( bat.[SHIP_INVOICE] )) = N'''' THEN NULL ELSE bat.[SHIP_INVOICE] END [Attr_ShipInvoice],
		bat.[CERT_AVAIL] [Attr_CertAvail],
		bat.[ORDERNUM] [Attr_OrderNum],
		bat.[MATNR] [Attr_ItemNum],
		bat.[LGORT] [Attr_StorageLocation]
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_BATCH] bat
	inner join batMin on batMin.SYSTEM_ID = bat.SYSTEM_ID and batMin.MATNR = bat.MATNR and batMin.BATCH = bat.BATCH and batMin.LGORT = bat.LGORT
	')
END

GO