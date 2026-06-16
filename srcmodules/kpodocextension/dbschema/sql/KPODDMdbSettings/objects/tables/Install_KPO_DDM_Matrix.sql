if object_id(N'[%SCHEMA%].[KPO_DDM_Matrix]', N'U') is null
begin
	create table [%SCHEMA%].[KPO_DDM_Matrix] (
		[ID] [numeric](10, 0) identity(1, 1) not null,
		[ProjectID] [int] not null,
		[ContractorID] [int] not null,
		[ContractID] [int] not null,
		[Date] [datetime] not null,
		[Status] [int] not null,
		[AuthorID] [int] not null,
		[UpdateDate] [datetime] null,
		constraint [PK_DDM_Matrix] primary key clustered ([ID])
	);
end;