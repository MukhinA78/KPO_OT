if object_id(N'[%SCHEMA%].[KPO_DDM_Matrix]', N'U') is not null
begin
	drop table [%SCHEMA%].[KPO_DDM_Matrix];
end;