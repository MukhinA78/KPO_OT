if object_id(N'[%SCHEMA%].[KPO_DDM_DocumentDisciplines]', N'U') is null
begin
	create table [%SCHEMA%].[KPO_DDM_DocumentDisciplines] (
		[ID] [numeric](10, 0) identity(1, 1) not null,
		[DDMDocumentID] [int] not null,
		[DisciplineID] [int] not null,
		[Role] [nvarchar](2) null,
		constraint [PK_KPO_DDM_DocumentDisciplines] primary key clustered ([ID])
	);
end;