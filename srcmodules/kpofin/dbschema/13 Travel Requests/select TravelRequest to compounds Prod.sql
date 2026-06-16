select ll.ID, dt.Name, lldoctype.ValStr as doctype,
CASE
    WHEN lldoctype.ValStr = N'Travel Cance' THEN 2
    WHEN lldoctype.ValStr = N'Travel Expen' THEN 3
    ELSE 1 /* Travel Order */
END AS doctype2,
right(ll.ValStr, 10) as reference, CAST(vend2.Attr_RecordID as BIGINT) as VendorID, vend2.VendorID as vendorCode, vend2.VendorName,
 dt.ParentID, ll.ValStr as pk, compounds.DataID as compoundDataID, compounds.Name as compoundName, compounds.StatusID,  compounds.Status 
 from DTreeCore dt
inner join LLAttrData ll on ll.ID = dt.DataID
inner join KPO_FIN_InvoiceBinVendors vend2 on vend2.VendorID = ('00' + left(ll.ValStr, 8))

inner join LLAttrData lldoctype on lldoctype.ID = dt.DataID and lldoctype.DefID = 35365781 and lldoctype.AttrID = 4

INNER JOIN (SELECT llmax.ID, llmax.DefID, MAX(llmax.VerNum) AS v
    FROM LLAttrData llmax
    GROUP BY llmax.ID, llmax.DefID) mrev
  ON ll.ID = mrev.ID AND ll.VerNum = mrev.v and ll.DefID = mrev.DefID
  and lldoctype.ID = mrev.ID AND lldoctype.VerNum = mrev.v and lldoctype.DefID = mrev.DefID

left join (select dt.DataID, dt.Name, RIGHT(vend.VendorID + llref.ValStr, 18) as pk, llstat.ValInt as StatusID, stat.Attr_Status as Status 
from DTreeCore dt
inner join LLAttrData llref on llref.ID = dt.DataID
inner join LLAttrData llvend on llvend.ID = dt.DataID
inner join KPO_FIN_InvoiceBinVendors vend on llvend.ValInt = vend.Attr_RecordID and TRY_CAST(vend.VendorID AS INT) < 1000000

inner join LLAttrData llstat on llstat.ID = dt.DataID
left join KPO_FIN_InvoiceStatuses stat on llstat.ValInt = stat.Attr_RecordID /* WHY LEFT JOIN ??? - inner join is very slowly - i dont know why */

INNER JOIN (SELECT llmax.ID, llmax.DefID, MAX(llmax.VerNum) AS v
    FROM LLAttrData llmax
    GROUP BY llmax.ID, llmax.DefID) mrev
  ON llref.ID = mrev.ID AND llref.VerNum = mrev.v and llref.DefID = mrev.DefID
  and llvend.ID = mrev.ID AND llvend.VerNum = mrev.v and llvend.DefID = mrev.DefID
  and llstat.ID = mrev.ID AND llstat.VerNum = mrev.v and llstat.DefID = mrev.DefID

where llref.DefID = 29513705 and llref.AttrID = 20 
  and llvend.DefID = 29513705 and llvend.AttrID = 17
  and llstat.DefID = 29513705 and llstat.AttrID = 10
  and dt.DataID not in (35804293,35801389,35812419)
and dt.Deleted = 0 and dt.SubType = 136) compounds on compounds.pk = ll.ValStr

where ll.DefID = 35365781 and ll.AttrID = 2 and ll.VerNum > 0
and dt.Deleted = 0 and dt.SubType = 144
order by dt.ParentID, dt.DataID