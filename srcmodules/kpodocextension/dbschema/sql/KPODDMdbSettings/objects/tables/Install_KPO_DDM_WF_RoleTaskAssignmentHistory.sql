if object_id(N'[%SCHEMA%].[KPO_DDM_WF_RoleTaskAssignmentHistory]', N'U') is null
begin
	create table [%SCHEMA%].[KPO_DDM_WF_RoleTaskAssignmentHistory] (
		[ID] int identity(1,1) not null,
		[AssignmentID] int null,

		[DDMID] int not null,
		[WFID] int not null,
		[StepTypeName] nvarchar(100) collate SQL_Latin1_General_CP1_CS_AS not null,

		[SourceDisciplineID] int null,
		[TargetDisciplineID] int null,

		[FromPerformerID] int null,
		[ToPerformerID] int null,

		[EventType] nvarchar(50) collate SQL_Latin1_General_CP1_CS_AS not null,
		[EventDate] datetime not null,
		[EventUserID] int null,
		[EventComment] nvarchar(255) collate SQL_Latin1_General_CP1_CS_AS null,

		constraint [PK_KPO_DDM_WF_RoleTaskAssignmentHistory] primary key ([ID])
	);
end;

if not exists (
	select 1
	from sys.indexes i
	where i.object_id = object_id(N'[%SCHEMA%].[KPO_DDM_WF_RoleTaskAssignmentHistory]')
	  and i.name = N'IX_KPO_DDM_WF_RoleTaskAssignmentHistory_Assignment'
)
begin
	create index [IX_KPO_DDM_WF_RoleTaskAssignmentHistory_Assignment]
		on [%SCHEMA%].[KPO_DDM_WF_RoleTaskAssignmentHistory] ([AssignmentID], [EventDate]);
end;

if not exists (
	select 1
	from sys.indexes i
	where i.object_id = object_id(N'[%SCHEMA%].[KPO_DDM_WF_RoleTaskAssignmentHistory]')
	  and i.name = N'IX_KPO_DDM_WF_RoleTaskAssignmentHistory_Step'
)
begin
	create index [IX_KPO_DDM_WF_RoleTaskAssignmentHistory_Step]
		on [%SCHEMA%].[KPO_DDM_WF_RoleTaskAssignmentHistory] ([DDMID], [WFID], [StepTypeName], [EventDate]);
end;