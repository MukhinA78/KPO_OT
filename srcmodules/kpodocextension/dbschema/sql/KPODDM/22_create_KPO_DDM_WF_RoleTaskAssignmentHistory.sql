if object_id('dbo.KPO_DDM_WF_RoleTaskAssignmentHistory', 'U') is null
begin
	create table dbo.KPO_DDM_WF_RoleTaskAssignmentHistory (
		ID int identity(1,1) not null,
		AssignmentID int null,

		DDMID int not null,
		WFID int not null,
		StepTypeName nvarchar(100) collate SQL_Latin1_General_CP1_CS_AS not null,

		SourceDisciplineID int null,
		TargetDisciplineID int null,

		FromPerformerID int null,
		ToPerformerID int null,

		EventType nvarchar(50) collate SQL_Latin1_General_CP1_CS_AS not null,
		EventDate datetime not null,
		EventUserID int null,
		EventComment nvarchar(255) collate SQL_Latin1_General_CP1_CS_AS null,

		constraint PK_KPO_DDM_WF_RoleTaskAssignmentHistory primary key (ID)
	);
end;

if not exists (
	select 1
	from sys.indexes
	where name = 'IX_KPO_DDM_WF_RoleTaskAssignmentHistory_Assignment'
	  and object_id = object_id('dbo.KPO_DDM_WF_RoleTaskAssignmentHistory')
)
begin
	create index IX_KPO_DDM_WF_RoleTaskAssignmentHistory_Assignment
	on dbo.KPO_DDM_WF_RoleTaskAssignmentHistory (AssignmentID, EventDate);
end;

if not exists (
	select 1
	from sys.indexes
	where name = 'IX_KPO_DDM_WF_RoleTaskAssignmentHistory_Step'
	  and object_id = object_id('dbo.KPO_DDM_WF_RoleTaskAssignmentHistory')
)
begin
	create index IX_KPO_DDM_WF_RoleTaskAssignmentHistory_Step
	on dbo.KPO_DDM_WF_RoleTaskAssignmentHistory (DDMID, WFID, StepTypeName, EventDate);
end;