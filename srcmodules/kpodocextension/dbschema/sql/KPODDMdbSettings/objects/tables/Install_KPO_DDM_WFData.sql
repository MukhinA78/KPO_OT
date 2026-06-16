if object_id(N'[%SCHEMA%].[KPO_DDM_WFData]', N'U') is null
begin
	create table [%SCHEMA%].[KPO_DDM_WFData] (
		[ID] [numeric](10, 0) identity(1, 1) not null,
		[DDMID] [int] not null,
		[WFID] [int] not null,
		[MapID] [int] not null,
		[MapVersion] [int] not null,
		[InitKUAFID] [int] not null,
		[DateStart] [datetime] not null,
		constraint [PK_KPO_DDM_WFData] primary key clustered ([ID])
	);
end;

if not exists (
	select 1
	from sys.key_constraints kc
	join sys.tables t on t.object_id = kc.parent_object_id
	join sys.schemas s on s.schema_id = t.schema_id
	where s.name = N'%SCHEMA%'
	  and t.name = N'KPO_DDM_WFData'
	  and kc.[type] = N'UQ'
	  and kc.name = N'UQ_KPO_DDM_WFData_WFID'
)
and not exists (
	select 1
	from sys.indexes i
	join sys.tables t on t.object_id = i.object_id
	join sys.schemas s on s.schema_id = t.schema_id
	where s.name = N'%SCHEMA%'
	  and t.name = N'KPO_DDM_WFData'
	  and i.name = N'UQ_KPO_DDM_WFData_WFID'
)
begin
	alter table [%SCHEMA%].[KPO_DDM_WFData]
		add constraint [UQ_KPO_DDM_WFData_WFID] unique ([WFID]);
end;

if not exists (
	select 1
	from sys.indexes i
	join sys.tables t on t.object_id = i.object_id
	join sys.schemas s on s.schema_id = t.schema_id
	where s.name = N'%SCHEMA%'
	  and t.name = N'KPO_DDM_WFData'
	  and i.name = N'IX_KPO_DDM_WFData_DDMID'
)
begin
	create index [IX_KPO_DDM_WFData_DDMID]
		on [%SCHEMA%].[KPO_DDM_WFData] ([DDMID]);
end;