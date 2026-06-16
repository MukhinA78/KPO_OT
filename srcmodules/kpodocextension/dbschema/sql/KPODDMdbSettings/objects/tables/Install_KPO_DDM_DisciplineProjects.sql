if object_id(N'[%SCHEMA%].[KPO_DDM_DisciplineProjects]', N'U') is null
begin
	create table [%SCHEMA%].[KPO_DDM_DisciplineProjects] (
		[ID] [numeric](10, 0) identity(1, 1) not null,
		[DisciplineID] [int] not null,
		[ProjectID] [int] not null,
		constraint [PK_KPO_DDM_DisciplineProjects] primary key clustered ([ID])
	);
end;