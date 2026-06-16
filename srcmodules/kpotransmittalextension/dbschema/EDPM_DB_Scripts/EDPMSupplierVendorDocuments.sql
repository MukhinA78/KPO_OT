CREATE VIEW [dbo].[EDPMSupplierVendorDocuments]
AS
select
	D.DataID, 
	D.Name, 
	A1.ValStr as Category,
	A2.ValDate as IssueDate,
	A3.ValInt as SupplierName,
	A4.ValInt as ProjectName,
	A5.ValInt as ReturnCode  
from LLClassify C 
	inner join DTreeCore D on D.DataID = C.ID
	inner join LLAttrData A1 on A1.ID = D.DataID and A1.AttrID = 1
	left join LLAttrData A2 on A2.ID = D.DataID and A2.AttrID = 30 
	inner join LLAttrData A3 on A3.ID = D.DataID and A3.AttrID = 13
	inner join LLAttrData A4 on A4.ID = D.DataID and A4.AttrID = 4
	left join LLAttrData A5 on A5.ID = D.DataID and A5.AttrID = 34
where C.CID in (select ID from Nickname N where N.Nickname in ('CON1', 'CON3', 'VEN'))
	and D.Deleted = 0
	and SubType = 136
	and OwnerID = -2000
GO


