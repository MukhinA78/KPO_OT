if object_id('dbo.KPO_DDM_WF_RoleTaskAssignments', 'U') is null
begin
	create table dbo.KPO_DDM_WF_RoleTaskAssignments (
		ID int identity(1,1) not null,
		DDMID int not null,
		WFID int not null,
		StepTypeName nvarchar(100) collate SQL_Latin1_General_CP1_CS_AS not null,

		SourceDisciplineID int not null,
		SourceDisciplineName nvarchar(100) collate SQL_Latin1_General_CP1_CS_AS null,
		SourceLeadDisciplineID int null,

		TargetDisciplineID int not null,
		TargetDisciplineName nvarchar(100) collate SQL_Latin1_General_CP1_CS_AS null,
		TargetGroupID int null,

		IsLeadDisciplineUsed int not null,
		AssignmentSource nvarchar(50) collate SQL_Latin1_General_CP1_CS_AS not null,

		OriginalPerformerID int not null,
		CurrentPerformerID int not null,

		Status nvarchar(50) collate SQL_Latin1_General_CP1_CS_AS not null,
		IsActive int not null,

		CreatedAt datetime not null,
		UpdatedAt datetime null,
		CompletedAt datetime null,
		CompletedBy int null,
		CompletedReason nvarchar(255) collate SQL_Latin1_General_CP1_CS_AS null,

		constraint PK_KPO_DDM_WF_RoleTaskAssignments primary key (ID)
	);
end;

if not exists (
	select 1
	from sys.indexes
	where name = 'IX_KPO_DDM_WF_RoleTaskAssignments_Step'
	  and object_id = object_id('dbo.KPO_DDM_WF_RoleTaskAssignments')
)
begin
	create index IX_KPO_DDM_WF_RoleTaskAssignments_Step
	on dbo.KPO_DDM_WF_RoleTaskAssignments (DDMID, WFID, StepTypeName, IsActive);
end;

if not exists (
	select 1
	from sys.indexes
	where name = 'IX_KPO_DDM_WF_RoleTaskAssignments_Performer'
	  and object_id = object_id('dbo.KPO_DDM_WF_RoleTaskAssignments')
)
begin
	create index IX_KPO_DDM_WF_RoleTaskAssignments_Performer
	on dbo.KPO_DDM_WF_RoleTaskAssignments (DDMID, WFID, StepTypeName, CurrentPerformerID, IsActive);
end;

if not exists (
	select 1
	from sys.indexes
	where name = 'IX_KPO_DDM_WF_RoleTaskAssignments_SourceDiscipline'
	  and object_id = object_id('dbo.KPO_DDM_WF_RoleTaskAssignments')
)
begin
	create index IX_KPO_DDM_WF_RoleTaskAssignments_SourceDiscipline
	on dbo.KPO_DDM_WF_RoleTaskAssignments (DDMID, WFID, StepTypeName, SourceDisciplineID, IsActive);
end;