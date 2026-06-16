if object_id(N'[%SCHEMA%].[KPO_DDM_MatrixStatuses]', N'U') is null
begin
	raiserror(N'Table [%SCHEMA%].[KPO_DDM_MatrixStatuses] does not exist. Install table before running seed data.', 16, 1);
	return;
end;

set identity_insert [%SCHEMA%].[KPO_DDM_MatrixStatuses] on;

merge into [%SCHEMA%].[KPO_DDM_MatrixStatuses] as target
using (
	select
		cast(1 as numeric(10, 0)) as [Attr_RecordID],
		N'Draft' as [Attr_Code],
		N'The DDM matrix has been created but has not yet been launched into the process or the filling step without engineers has not been completed. Editing is available.' as [Attr_Description],
		1 as [showInAttr],
		1 as [showInSearch]
	union all
	select
		cast(2 as numeric(10, 0)),
		N'In Progress',
		N'The DDM matrix has been sent to the disciplines, roles are being collected.',
		1,
		1
	union all
	select
		cast(3 as numeric(10, 0)),
		N'Awaiting Approval',
		N'All disciplines have completed entering roles. Awaiting final EIS approval.',
		1,
		1
	union all
	select
		cast(4 as numeric(10, 0)),
		N'Approved',
		N'The DDM matrix has been approved and can be used in EDPM processes. Editing is blocked.',
		1,
		1
	union all
	select
		cast(5 as numeric(10, 0)),
		N'Cancelled',
		N'The process for this DDM matrix has been interrupted. Can be deleted if necessary.',
		1,
		1
	union all
	select
		cast(6 as numeric(10, 0)),
		N'Archived',
		N'The DDM matrix is in the archive, work on the project it has been completed. For viewing only. Only admin or EIS must manually send it to the Archived status.',
		1,
		1
) as source
on target.[Attr_RecordID] = source.[Attr_RecordID]
when matched then
	update set
		target.[Attr_Code] = source.[Attr_Code],
		target.[Attr_Description] = source.[Attr_Description],
		target.[showInAttr] = source.[showInAttr],
		target.[showInSearch] = source.[showInSearch]
when not matched by target then
	insert (
		[Attr_RecordID],
		[Attr_Code],
		[Attr_Description],
		[showInAttr],
		[showInSearch]
	)
	values (
		source.[Attr_RecordID],
		source.[Attr_Code],
		source.[Attr_Description],
		source.[showInAttr],
		source.[showInSearch]
	);

set identity_insert [%SCHEMA%].[KPO_DDM_MatrixStatuses] off;


if object_id(N'[%SCHEMA%].[KPO_DDM_Roles]', N'U') is null
begin
	raiserror(N'Table [%SCHEMA%].[KPO_DDM_Roles] does not exist. Install table before running seed data.', 16, 1);
	return;
end;

set identity_insert [%SCHEMA%].[KPO_DDM_Roles] on;

merge into [%SCHEMA%].[KPO_DDM_Roles] as target
using (
	select
		cast(1 as numeric(10, 0)) as [Attr_RecordID],
		N'A' as [Attr_Code],
		N'Approver' as [Attr_Description],
		1 as [showInAttr],
		1 as [showInSearch]
	union all
	select
		cast(2 as numeric(10, 0)),
		N'R',
		N'Reviewer',
		1,
		1
	union all
	select
		cast(3 as numeric(10, 0)),
		N'I',
		N'For Information',
		1,
		1
) as source
on target.[Attr_RecordID] = source.[Attr_RecordID]
when matched then
	update set
		target.[Attr_Code] = source.[Attr_Code],
		target.[Attr_Description] = source.[Attr_Description],
		target.[showInAttr] = source.[showInAttr],
		target.[showInSearch] = source.[showInSearch]
when not matched by target then
	insert (
		[Attr_RecordID],
		[Attr_Code],
		[Attr_Description],
		[showInAttr],
		[showInSearch]
	)
	values (
		source.[Attr_RecordID],
		source.[Attr_Code],
		source.[Attr_Description],
		source.[showInAttr],
		source.[showInSearch]
	);

set identity_insert [%SCHEMA%].[KPO_DDM_Roles] off;


if object_id(N'[%SCHEMA%].[KPO_DDM_DocumentStatuses]', N'U') is null
begin
	raiserror(N'Table [%SCHEMA%].[KPO_DDM_DocumentStatuses] does not exist. Install table before running seed data.', 16, 1);
	return;
end;

set identity_insert [%SCHEMA%].[KPO_DDM_DocumentStatuses] on;

merge into [%SCHEMA%].[KPO_DDM_DocumentStatuses] as target
using (
	select
		cast(1 as numeric(10, 0)) as [Attr_RecordID],
		N'Active' as [Attr_Code],
		N'The document is current, included in the DDM matrix and Roles are assigned.' as [Attr_Description],
		1 as [showInAttr],
		1 as [showInSearch]
	union all
	select
		cast(2 as numeric(10, 0)),
		N'Pending Review',
		N'The document has been added, but the role assignment procedure has not yet been completed.',
		1,
		1
	union all
	select
		cast(3 as numeric(10, 0)),
		N'Deleted',
		N'Excluded from the current DDM matrix, but stored as an archive record. Does not participate in work processes.',
		1,
		1
) as source
on target.[Attr_RecordID] = source.[Attr_RecordID]
when matched then
	update set
		target.[Attr_Code] = source.[Attr_Code],
		target.[Attr_Description] = source.[Attr_Description],
		target.[showInAttr] = source.[showInAttr],
		target.[showInSearch] = source.[showInSearch]
when not matched by target then
	insert (
		[Attr_RecordID],
		[Attr_Code],
		[Attr_Description],
		[showInAttr],
		[showInSearch]
	)
	values (
		source.[Attr_RecordID],
		source.[Attr_Code],
		source.[Attr_Description],
		source.[showInAttr],
		source.[showInSearch]
	);

set identity_insert [%SCHEMA%].[KPO_DDM_DocumentStatuses] off;