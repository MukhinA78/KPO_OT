CREATE VIEW [dbo].[SAP_EDMS_PO_LINES_MOD] AS

	with poLinesMax as 
	(	select po.PONUM, pol.POLINENUM, max(pol.SYS_ID) as SYS_ID 
	from [dbo].[SAP_EDMS_PO] po
	inner join [dbo].[SAP_EDMS_PO] pox on pox.FIN_PO_NUM = po.FIN_PO_NUM and isnull(pox.PONUM, '') <> ''
	inner join [dbo].[SAP_EDMS_PO_LINES] pol on pox.PONUM = pol.PONUM 
	where (isnull(po.PO_TYPE,N'') = N'ORIG' AND isnull(po.CATEGORY, N'') = N'F') and isnull(po.PONUM, '') <> ''
	group by po.PONUM, pol.POLINENUM ),

	poLinesServ as
	(	select poLinesMax.PONUM, min(polines.POLINENUM) POLINENUM
	from [dbo].[SAP_EDMS_PO_LINES] polines
	inner join poLinesMax on poLinesMax.SYS_ID = polines.SYS_ID
	where (trim(isnull(polines.[ITEMNUM], N'')) = N'' or polines.[ITEMNUM] = 'Z999' or polines.[ITEMNUM] = 'Z1000' or left(polines.[ITEMNUM],2) = 'AC')
	group by poLinesMax.PONUM),

	materials as
	(select SAP.ITEMNUM collate SQL_Latin1_General_CP1_CS_AS AS ITEMNUM, SAP.[DESCRIPTION] collate SQL_Latin1_General_CP1_CS_AS AS [DESCRIPTION]
	from 
	(select MAX(SYS_ID) SYS_ID
	from dbo.SAP_EDMS_MATERIALS
	where isnull(ITEMNUM, '') <>''
	group by ITEMNUM) GRP
	inner join dbo.SAP_EDMS_MATERIALS SAP ON SAP.SYS_ID = GRP.SYS_ID)

	select 
		polines.SYS_ID [Attr_RecordID],
		poLinesMax.PONUM [Attr_PONum],
		polines.POLINENUM [Attr_POLineNum],
		polines.ITEMNUM [Attr_ItemNum],
		case when isnull(materials.DESCRIPTION,'') = '' then polines.ITEMDESC else materials.[DESCRIPTION] end [Attr_ItemDescription],
		polines.ORDERUNIT [Attr_OrdUnit],
		polines.ORDERQTY [Attr_OrdQty],
		polines.COCNUM [Attr_COCNum]
	from [dbo].[SAP_EDMS_PO_LINES] polines
	inner join poLinesMax on poLinesMax.SYS_ID = polines.SYS_ID
	left join materials on materials.ITEMNUM = isnull(polines.ITEMNUM,'')
	where trim(isnull(polines.[ITEMNUM], N'')) <> N'' and polines.ITEMNUM <> 'Z999' and polines.ITEMNUM <> 'Z1000' and left(polines.ITEMNUM,2) <> 'AC'
	
	union 

	select 
		polines.SYS_ID [Attr_RecordID],
		poLinesMax.PONUM [Attr_PONum],
		polines.POLINENUM [Attr_POLineNum],
		'' [Attr_ItemNum],
		'Services' [Attr_ItemDescription],
		'' [Attr_OrdUnit],
		'' [Attr_OrdQty],
		polines.COCNUM [Attr_COCNum]
	from [dbo].[SAP_EDMS_PO_LINES] polines
	inner join poLinesMax on poLinesMax.SYS_ID = polines.SYS_ID
	inner join poLinesServ on poLinesServ.PONUM = polines.PONUM and poLinesServ.POLINENUM = polines.POLINENUM 
	where trim(isnull(polines.[ITEMNUM], N'')) = N'' or polines.[ITEMNUM] = 'Z999' or polines.[ITEMNUM] = 'Z1000' or left(polines.[ITEMNUM],2) = 'AC'
GO


