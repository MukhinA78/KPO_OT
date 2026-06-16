IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_V_Warehouse_PO_LINES_Cascade') AND type = 'V' )
BEGIN
	EXEC('
	CREATE VIEW [KPO_V_Warehouse_PO_LINES_Cascade] AS

	with poLinesMin as 
	(	select PONUM, POLINENUM, min(SYS_ID) as SYS_ID 
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO_LINES] 
	group by PONUM, POLINENUM )

	select 
		polines.SYS_ID [Attr_RecordID],
		polines.PONUM [Attr_PONum],
		polines.POLINENUM [Attr_POLineNum],
		polines.ITEMNUM [Attr_ItemNum],
		polines.ITEMDESC [Attr_ItemDescription],
		polines.ORDERUNIT [Attr_OrdUnit],
		polines.ORDERQTY [Attr_OrdQty],
		polines.COCNUM [Attr_COCNum]
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO_LINES] polines
	inner join poLinesMin on poLinesMin.PONUM = polines.PONUM and poLinesMin.POLINENUM = polines.POLINENUM and poLinesMin.SYS_ID = polines.SYS_ID
	where trim(isnull(polines.[ITEMNUM], N'''')) <> N''''
')
END

GO