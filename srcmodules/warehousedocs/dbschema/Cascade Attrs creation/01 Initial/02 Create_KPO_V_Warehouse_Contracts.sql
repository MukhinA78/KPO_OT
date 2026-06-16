IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_V_Warehouse_Contracts') AND type = 'V' )
BEGIN
	EXEC('
	CREATE VIEW [KPO_V_Warehouse_Contracts] AS
	with poMin as 
	(	select min(SYS_ID) SYS_ID, POPREF, PONUM 
		from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO] 
		where isnull(PO_TYPE,N'''') = N''ORIG'' AND isnull(CATEGORY, N'') = N''F'' /* K- COC, F-PO,CON */ 
		group by POPREF, PONUM),
	coc as
	(	select PONUM, min(COCNUM) COCNUM 
		from  [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO_LINES] 
		where isnull(COCNUM, N'''') <> N'''' 
		group by PONUM)

	select 
		po.SYS_ID [Attr_RecordID],
		po.DESCRIPTION [Attr_Description],
		po.POPREF [Attr_Prefix],
		po.PONUM [Attr_PONum],
		coc.COCNUM as Attr_COCNum,
		po.CUSTOMERNUM [Attr_VendorNum],
		vend.VENDOR_NAME [Attr_VendorName],
		po.DEPARTMENT [Attr_Department]
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO] po
	inner join poMin on poMin.POPREF = po.POPREF and poMin.PONUM = po.PONUM and poMin.SYS_ID = po.SYS_ID
	left join [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_VENDORS] vend on po.CUSTOMERNUM = vend.VENDOR
	left join coc on coc.PONUM  = po.PONUM
	')
END

GO