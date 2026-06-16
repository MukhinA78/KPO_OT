

/****** Object:  View [dbo].[KPO_V_Warehouse_PO_LINES_Cascade]    Script Date: 15/05/2023 17:16:21 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


	ALTER VIEW [dbo].[KPO_V_Warehouse_PO_LINES_Cascade] AS

	with poLinesMin as 
	(	select pol.PONUM, pol.POLINENUM, min(pol.SYS_ID) as SYS_ID 
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO_LINES] pol
	inner join [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO] po on po.PONUM = pol.PONUM
	where (isnull(po.PO_TYPE,N'') = N'ORIG' AND isnull(po.CATEGORY, N'') = N'F')
	group by pol.PONUM, pol.POLINENUM ),
	poLinesServ as
	(	select polines.PONUM, min(polines.POLINENUM) POLINENUM
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO_LINES] polines
	inner join poLinesMin on poLinesMin.PONUM = polines.PONUM and poLinesMin.POLINENUM = polines.POLINENUM and poLinesMin.SYS_ID = polines.SYS_ID
	where trim(isnull(polines.[ITEMNUM], N'')) = N'' or polines.[ITEMNUM] = 'Z999' or polines.[ITEMNUM] = 'Z1000' or left(polines.[ITEMNUM],2) = 'AC'
	group by polines.PONUM),
	materials as
	(select SAP.ITEMNUM collate SQL_Latin1_General_CP1_CS_AS AS ITEMNUM, SAP.[DESCRIPTION] collate SQL_Latin1_General_CP1_CS_AS AS [DESCRIPTION]
	from 
	(select MAX(SYS_ID) SYS_ID
	from XECM_SAP.SAP_IDS.dbo.SAP_EDMS_MATERIALS
	where isnull(ITEMNUM, '') <>''
	group by ITEMNUM) GRP
	inner join XECM_SAP.SAP_IDS.dbo.SAP_EDMS_MATERIALS SAP ON SAP.SYS_ID = GRP.SYS_ID)

	
	
	select 
		polines.SYS_ID [Attr_RecordID],
		polines.PONUM [Attr_PONum],
		polines.POLINENUM [Attr_POLineNum],
		polines.ITEMNUM [Attr_ItemNum],
		case when isnull(materials.DESCRIPTION,'') = '' then polines.ITEMDESC else materials.[DESCRIPTION] end [Attr_ItemDescription],
		polines.ORDERUNIT [Attr_OrdUnit],
		polines.ORDERQTY [Attr_OrdQty],
		polines.COCNUM [Attr_COCNum]
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO_LINES] polines
	inner join poLinesMin on poLinesMin.PONUM = polines.PONUM and poLinesMin.POLINENUM = polines.POLINENUM and poLinesMin.SYS_ID = polines.SYS_ID
	left join materials on materials.ITEMNUM = isnull(polines.ITEMNUM,'')
	where trim(isnull(polines.[ITEMNUM], N'')) <> N'' and polines.ITEMNUM <> 'Z999' and polines.ITEMNUM <> 'Z1000' and left(polines.ITEMNUM,2) <> 'AC'
	
	union 

	select 
		polines.SYS_ID [Attr_RecordID],
		polines.PONUM [Attr_PONum],
		polines.POLINENUM [Attr_POLineNum],
		'' [Attr_ItemNum],
		'Services' [Attr_ItemDescription],
		'' [Attr_OrdUnit],
		'' [Attr_OrdQty],
		polines.COCNUM [Attr_COCNum]
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO_LINES] polines
	inner join poLinesServ on poLinesServ.PONUM = polines.PONUM and poLinesServ.POLINENUM = polines.POLINENUM 
	inner join poLinesMin on poLinesMin.PONUM = polines.PONUM and poLinesMin.POLINENUM = polines.POLINENUM and poLinesMin.SYS_ID = polines.SYS_ID
	where trim(isnull(polines.[ITEMNUM], N'')) = N'' or polines.[ITEMNUM] = 'Z999' or polines.[ITEMNUM] = 'Z1000' or left(polines.[ITEMNUM],2) = 'AC'
GO


