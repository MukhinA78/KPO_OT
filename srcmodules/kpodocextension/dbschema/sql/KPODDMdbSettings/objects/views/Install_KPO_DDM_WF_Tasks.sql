if object_id(N'[%SCHEMA%].[KPO_DDM_WF_Tasks]', N'V') is not null
begin
	drop view [%SCHEMA%].[KPO_DDM_WF_Tasks];
end;

exec(N'
create view [%SCHEMA%].[KPO_DDM_WF_Tasks] as
select 
	wfDLE.WorkID,
	swt.SubWorkTask_TaskID as TaskID, 
	ddm.ID as DDMID, 
	wfDLE.DisciplineID as DisciplineID, 
	case
		when swt.SubWorkTask_DateDue_Min < SYSDATETIME() then N''overdue''
		when swt.SubWorkTask_Status = -1 then N''completed''
		when swt.SubWorkTask_Status in (2, 3, 5) then N''assigned''
		when swt.SubWorkTask_Status = 1 then N''not_assigned''
	end as TaskStatus,
	swt.SubWorkTask_DateDue_Min as DueDate,  
	swt.SubWorkTask_DateDone as DateDone,
	CONCAT(
		''/otcs/cs.exe/app/processes/'',
		swt.SubWorkTask_WorkID,
		''/'',
		swt.SubWorkTask_SubWorkID,
		''/'',
		swt.SubWorkTask_TaskID
	) as TaskLink
from [%SCHEMA%].[KPO_DDM_WFData] as ddmwf
join [%SCHEMA%].[KPO_DDM_Matrix] as ddm
	on ddm.ID = ddmwf.DDMID
join dbo.WSubWorkTask swt
	on swt.SubWorkTask_WorkID = ddmwf.WFID
	and swt.SubWorkTask_PerformerID is not null
	and swt.SubWorkTask_Status in (-1, 1, 2, 3, 5)
join (
	select 
		RE.WorkID,
		RE.DDMID,
		case when RE.UserID is null then K.ChildID else RE.UserID end as UserID,
		RE.GroupID,
		RE.DisciplineID,
		RE.DLE
	from (
		select distinct 
			WFD.WFID as WorkID,
			DM.ID as DDMID,
			DPU.UserID,
			DP.DisciplineID as DisciplineID, 
			case when DE.Attr_LeadID is null then 1 else 0 end as DLE,
			DE.Attr_GroupID as GroupID
		from [%SCHEMA%].[KPO_DDM_DisciplineProjects] as DP 
		join [%SCHEMA%].[KPO_DDM_Matrix] as DM
			on DM.ProjectID = DP.ProjectID
		join dbo.KPO_EDPM_DisciplineEngineers as DE
			on DE.Attr_RecordID = DP.DisciplineID 
		join [%SCHEMA%].[KPO_DDM_WFData] as WFD
			on WFD.DDMID = DM.ID
		left join [%SCHEMA%].[KPO_DDM_DisciplineProjectUsers] as DPU
			on DP.ID = DPU.DisciplineProject 
		where DPU.UserID is not null
		   or DE.Attr_GroupID is not null
	) RE 
	left join dbo.KUAFChildren K
		on K.ID = RE.GroupID
		and RE.UserID is null
) wfDLE
	on wfDLE.WorkID = ddmwf.WFID
	and (
		wfDLE.UserID = swt.SubWorkTask_PerformerID
		or wfDLE.GroupID = swt.SubWorkTask_PerformerID
	);
');