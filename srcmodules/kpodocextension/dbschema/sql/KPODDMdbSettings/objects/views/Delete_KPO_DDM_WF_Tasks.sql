if object_id(N'[%SCHEMA%].[KPO_DDM_WF_Tasks]', N'V') is not null
begin
	drop view [%SCHEMA%].[KPO_DDM_WF_Tasks];
end;