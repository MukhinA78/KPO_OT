if object_id(N'[%SCHEMA%].[KPO_DDM_DisciplineProjectUsers]', N'U') is not null
begin
	drop table [%SCHEMA%].[KPO_DDM_DisciplineProjectUsers];
end;