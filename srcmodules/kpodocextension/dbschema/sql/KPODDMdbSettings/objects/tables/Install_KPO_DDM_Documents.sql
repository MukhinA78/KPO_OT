if object_id(N'[%SCHEMA%].[KPO_DDM_Documents]', N'U') is null
begin
	create table [%SCHEMA%].[KPO_DDM_Documents] (
		[ID] [numeric](10, 0) identity(1, 1) not null,
		[DDMID] [int] not null,
		[DocumentNumber] [nvarchar](255) not null,
		[Title] [nvarchar](255) null,
		[KPODocumentNumber] [nvarchar](255) null,
		[Discipline] [nvarchar](255) null,
		[BookSequenceNumber] [int] null,
		[ParentBookDocNum] [nvarchar](255) null,
		[DocumentStatus] [int] null,
		[DocMetaData] [nvarchar](max) null,
		constraint [PK_KPO_DDM_Documents] primary key clustered ([ID])
	);
end;