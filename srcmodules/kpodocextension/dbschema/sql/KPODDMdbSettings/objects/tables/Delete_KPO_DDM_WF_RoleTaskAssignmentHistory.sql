if object_id(N'[%SCHEMA%].[KPO_DDM_WF_RoleTaskAssignmentHistory]', N'U') is not null
begin
	drop table [%SCHEMA%].[KPO_DDM_WF_RoleTaskAssignmentHistory];
end;