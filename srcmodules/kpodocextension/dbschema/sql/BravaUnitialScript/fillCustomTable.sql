insert into KPO_BravaExt_UseHistory
select br.RightID as UserID, 0 NoDeleted, 
 case	when ( max(dc.AuditDate) >= max(dc1.AuditDate) ) then  max(dc.AuditDate) 
		when ( max(dc.AuditDate) < max(dc1.AuditDate) ) then max(dc1.AuditDate) 
 end LastDate
from BravaUsers br
left join DAuditNewCore dc on dc.PerformerID = br.RightID and dc.AuditStr = 'Login'
left join DAuditNewCore dc1 on dc1.PerformerID = br.RightID and dc1.AuditStr = 'View'
left join KUAF k on k.ID = br.RightID
group by br.RightID, k.Name, k.FirstName, k.LastName