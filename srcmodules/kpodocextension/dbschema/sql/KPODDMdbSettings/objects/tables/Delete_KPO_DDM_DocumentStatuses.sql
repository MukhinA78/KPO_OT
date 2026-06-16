if object_id(N'[%SCHEMA%].[KPO_DDM_DocumentStatuses]', N'U') is not null
begin
	drop table [%SCHEMA%].[KPO_DDM_DocumentStatuses];
end;