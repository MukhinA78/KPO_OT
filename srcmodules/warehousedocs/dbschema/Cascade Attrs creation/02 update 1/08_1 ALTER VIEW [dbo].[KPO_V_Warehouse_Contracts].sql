

/****** Object:  View [dbo].[KPO_V_Warehouse_Contracts]    Script Date: 14/03/2023 10:59:07 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

ALTER VIEW [dbo].[KPO_V_Warehouse_Contracts] AS
with poMin as 
	(	select min(SYS_ID) SYS_ID, POPREF, PONUM 
		from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO] 
		where isnull(PO_TYPE,N'') = N'ORIG' AND isnull(CATEGORY, N'') = N'F' /* K- COC, F-PO,CON */ 
		group by POPREF, PONUM),
	cocMin as 
	(	select min(SYS_ID) SYS_ID, POPREF, PONUM 
		from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO] 
		where isnull(PO_TYPE,N'') = N'ORIG' AND isnull(CATEGORY, N'') = N'K' /* K- COC, F-PO,CON */ 
		group by POPREF, PONUM),
	cocRelation as
	(	select PONUM, min(COCNUM) COCNUM 
		from  [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO_LINES] 
		where isnull(COCNUM, N'') <> N'' 
		group by PONUM)

	select 
		po.SYS_ID [Attr_RecordID],
		po.DESCRIPTION [Attr_Description],
		po.POPREF [Attr_Prefix],
		po.PONUM [Attr_PONum],
		cocMin.POPREF [Attr_COCPrefix],
		cocRelation.COCNUM as Attr_COCNum,
		po.CUSTOMERNUM [Attr_VendorNum],
		vend.VENDOR_NAME [Attr_VendorName],
		po.DEPARTMENT [Attr_Department]
	from [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_PO] po
	inner join poMin on poMin.POPREF = po.POPREF and poMin.PONUM = po.PONUM and poMin.SYS_ID = po.SYS_ID
	left join [XECM_SAP].[SAP_IDS].[dbo].[SAP_EDMS_VENDORS] vend on po.CUSTOMERNUM = vend.VENDOR
	left join cocRelation on cocRelation.PONUM  = po.PONUM
	left join cocMin on cocMin.PONUM  = cocRelation.COCNUM
GO


