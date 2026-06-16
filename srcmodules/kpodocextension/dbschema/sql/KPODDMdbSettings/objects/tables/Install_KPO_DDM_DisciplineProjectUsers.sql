if object_id(N'[%SCHEMA%].[KPO_DDM_DisciplineProjectUsers]', N'U') is null
begin
	create table [%SCHEMA%].[KPO_DDM_DisciplineProjectUsers] (
		[ID] [numeric](10, 0) identity(1, 1) not null,
		[DisciplineProject] [int] not null,
		[UserID] [int] not null,
		constraint [PK_KPO_DDM_DisciplineProjectUsers] primary key clustered ([ID])
	);
end;