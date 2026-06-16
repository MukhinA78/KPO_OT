CREATE VIEW [dbo].[EDPMSupplierVendorDocumentsByEngineers]
AS
select
	D.DataID, 
	D.Name, 
	A1.ValStr as Category,
	isnull(A2x1.ValLong, '') + isnull(' / ' + A2x2.ValLong, '') as Title,
	A3D.Attr_Code + ' - ' + A3D.Attr_Description as IssueReason,
	A4.ValInt as ProjectName,
	A5.ValInt as ReturnCode,
	A6.ValStr as Revision   
from LLClassify C 
	inner join DTreeCore D on D.DataID = C.ID
	inner join LLAttrData A1 on A1.ID = D.DataID and A1.AttrID = 1
	left join LLAttrData A2x1 on A2x1.ID = D.DataID and A2x1.AttrID = 47
	left join LLAttrData A2x2 on A2x2.ID = D.DataID and A2x2.AttrID = 46
	left join LLAttrData A3 on A3.ID = D.DataID and A3.AttrID = 25 left join KPO_EDPM_IssueReasons A3D on A3D.Attr_RecordID = A3.ValInt
	left join LLAttrData A4 on A4.ID = D.DataID and A4.AttrID = 4
	left join LLAttrData A5 on A5.ID = D.DataID and A5.AttrID = 34
	left join LLAttrData A6 on A6.ID = D.DataID and A6.AttrID = 53
where C.CID in (select ID from Nickname N where N.Nickname in ('CON1', 'CON3', 'VEN'))
	and D.Deleted = 0
	and SubType = 136
	and OwnerID = -2000


