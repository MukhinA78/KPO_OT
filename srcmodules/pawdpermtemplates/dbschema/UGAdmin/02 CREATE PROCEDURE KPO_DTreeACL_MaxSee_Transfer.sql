USE [OTCS_PROD]
GO


CREATE PROCEDURE KPO_DTreeACL_MaxSee_Transfer
	
AS

BEGIN
	MERGE INTO dbo.KPO_DTreeACL_MaxSee as t
	USING (select k.ID GroupId, MAX(acl.See) MaxSee
		   from dbo.KUAF as k
				join dbo.DTreeACL as acl on acl.RightID = k.ID
		   where isnull(k.Deleted, 0) = 0 and k.Type = 1
		   group by k.ID
		  ) as s ON s.GroupId = t.GroupId
	WHEN MATCHED and isnull(s.MaxSee, 0) <> isnull(t.MaxSee, 0) THEN
		UPDATE SET t.MaxSee = s.MaxSee
	WHEN NOT MATCHED BY TARGET THEN
		INSERT (GroupId, MaxSee) VALUES (s.GroupId, s.MaxSee)
	WHEN NOT MATCHED BY SOURCE THEN
		DELETE;
END
GO