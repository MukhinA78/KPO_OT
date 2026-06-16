-- 1. Task Assigned: Populate DDM Roles
merge SSEmailTemplates as target
using (
    select
        'TaskAssignedFillDDMRoles' as TemplateID,
        N'DDM: "Task Assigned: Populate DDM Roles"' as Name,
        N'Task Assigned: Populate DDM Roles - %KPODDM_ProjectName%' as Subject,
        N'<font face="tahoma, arial, verdana, sans-serif">You have been assigned the task of populating the DDM matrix for %KPODDM_ProjectName%, %KPODDM_DDMId%. Follow the link: <a title="%KPODDM_TaskTitle%" href="%KPODDM_OtcsUrl%%KPODDM_TaskLink%">%KPODDM_TaskTitle%</a><br><br>Due Date: %KPODDM_DueDate%</font>' as Message
) as source
on target.TemplateID = source.TemplateID
when matched then
    update set
        Name = source.Name,
        Subject = source.Subject,
        Message = source.Message
when not matched then
    insert (
        TemplateID,
        Name,
        Subject,
        Message
    )
    values (
        source.TemplateID,
        source.Name,
        source.Subject,
        source.Message
    );

-- 2. DDM is complete and requires approval
merge SSEmailTemplates as target
using (
    select
        'DDMCompleteRequireApprov' as TemplateID,
        N'DDM: "DDM is complete and requires approval"' as Name,
        N'DDM is complete and requires approval: %KPODDM_ProjectName%' as Subject,
        N'<font face="tahoma, arial, verdana, sans-serif">The DDM matrix for project %KPODDM_ProjectName%, %KPODDM_DDMId% is complete. Please review and approve the data. <a title="%KPODDM_DDMId%" href="%KPODDM_OtcsUrl%%KPODDM_MatrixLink%">%KPODDM_DDMId%</a></font>' as Message
) as source
on target.TemplateID = source.TemplateID
when matched then
    update set
        Name = source.Name,
        Subject = source.Subject,
        Message = source.Message
when not matched then
    insert (
        TemplateID,
        Name,
        Subject,
        Message
    )
    values (
        source.TemplateID,
        source.Name,
        source.Subject,
        source.Message
    );

-- 3. DDM Matrix Approved
merge SSEmailTemplates as target
using (
    select
        'DDMMatrixApproved' as TemplateID,
        N'DDM: "DDM Matrix Approved"' as Name,
        N'DDM Matrix Approved: %KPODDM_ProjectName%' as Subject,
        N'<font face="tahoma, arial, verdana, sans-serif">The DDM Matrix for %KPODDM_ProjectName%, %KPODDM_DDMId% has been approved and is available for use. View the contents at this link: <a title="%KPODDM_DDMId%" href="%KPODDM_OtcsUrl%%KPODDM_MatrixLink%">%KPODDM_DDMId%</a></font>' as Message
) as source
on target.TemplateID = source.TemplateID
when matched then
    update set
        Name = source.Name,
        Subject = source.Subject,
        Message = source.Message
when not matched then
    insert (
        TemplateID,
        Name,
        Subject,
        Message
    )
    values (
        source.TemplateID,
        source.Name,
        source.Subject,
        source.Message
    );

-- 4. Task Reassigned
merge SSEmailTemplates as target
using (
    select
        'DDMTaskReassigned' as TemplateID,
        N'DDM: "DDM Task Reassigned"' as Name,
        N'Task Reassigned: %KPODDM_ProjectName%' as Subject,
        N'<font face="tahoma, arial, verdana, sans-serif">Task for project %KPODDM_ProjectName%, %KPODDM_DDMId% has been reassigned. New assignee is: %KPODDM_AssigneeNameFormatted%.</font>' as Message
) as source
on target.TemplateID = source.TemplateID
when matched then
    update set
        Name = source.Name,
        Subject = source.Subject,
        Message = source.Message
when not matched then
    insert (
        TemplateID,
        Name,
        Subject,
        Message
    )
    values (
        source.TemplateID,
        source.Name,
        source.Subject,
        source.Message
    );

-- 5. DDM Task Due Date
merge SSEmailTemplates as target
using (
    select
        'DDMTaskDueDate' as TemplateID,
        N'DDM: "DDM Task Due Date Reminder"' as Name,
        N'For DDM %KPODDM_DDMId% Task Due Date %KPODDM_DueDate%' as Subject,
        N'<font face="tahoma, arial, verdana, sans-serif">This serves as a reminder that you have been assigned the task of completing the DDM matrix for the project %KPODDM_ProjectName%, %KPODDM_DDMId%.<br><br>The due date of the assigned task is %KPODDM_DueDate%.<br><br>Please follow the link to complete the task: <a title="%KPODDM_TaskTitle%" href="%KPODDM_OtcsUrl%%KPODDM_TaskLink%">%KPODDM_TaskTitle%</a><br><br>Please contact your Discipline Lead Engineer or EIS if you need to reassign this task or require clarification of the role.</font>' as Message
) as source
on target.TemplateID = source.TemplateID
when matched then
    update set
        Name = source.Name,
        Subject = source.Subject,
        Message = source.Message
when not matched then
    insert (
        TemplateID,
        Name,
        Subject,
        Message
    )
    values (
        source.TemplateID,
        source.Name,
        source.Subject,
        source.Message
    );

-- 6. DDM Task Due Date Approaching
merge SSEmailTemplates as target
using (
    select
        'DDMTaskDueDateApproachin' as TemplateID,
        N'DDM: "DDM Task Due Date Approaching"' as Name,
        N'DDM %KPODDM_DDMId% Task Due Date Approaching for %KPODDM_AssigneeNameFormatted%' as Subject,
        N'<font face="tahoma, arial, verdana, sans-serif">We would like to inform you that your responsible engineer %KPODDM_AssigneeNameFormatted% has not completed the task of filling out the DDM matrix for the project %KPODDM_ProjectName%.<br><br>The task is due on %KPODDM_DueDate%.<br><br>We recommend that you remind the performer to complete the task on time.<br><br>A copy of this email has also been sent to the responsible project engineer.</font>' as Message
) as source
on target.TemplateID = source.TemplateID
when matched then
    update set
        Name = source.Name,
        Subject = source.Subject,
        Message = source.Message
when not matched then
    insert (
        TemplateID,
        Name,
        Subject,
        Message
    )
    values (
        source.TemplateID,
        source.Name,
        source.Subject,
        source.Message
    );

-- 7. DDM Task Due Today
merge SSEmailTemplates as target
using (
    select
        'DDMTaskDueToday' as TemplateID,
        N'DDM: "DDM Task Due Today"' as Name,
        N'DDM %KPODDM_DDMId% Task Due Today – %KPODDM_ProjectName%' as Subject,
        N'<font face="tahoma, arial, verdana, sans-serif">We remind you that the task to complete the DDM matrix %KPODDM_DDMId% for the %KPODDM_ProjectName% project assigned to %KPODDM_AssigneeNameFormatted% has a due date of today, %KPODDM_DueDate%.<br><br>In this regard, notification is being sent to:<br>
<ul>
	<li>The Responsible Engineer for the project: %KPODDM_AssigneeNameFormatted%;</li>
	<li>Their immediate supervisor: %KPODDM_DLENameFormatted%;</li>
	<li>The EIS specialist overseeing this project: %KPODDM_EISNameFormatted%.</li>
</ul>
<br><br>Please ensure that the task is completed within the specified time frame expiring today, or if necessary, take steps to reassign responsibility.</font>' as Message
) as source
on target.TemplateID = source.TemplateID
when matched then
    update set
        Name = source.Name,
        Subject = source.Subject,
        Message = source.Message
when not matched then
    insert (
        TemplateID,
        Name,
        Subject,
        Message
    )
    values (
        source.TemplateID,
        source.Name,
        source.Subject,
        source.Message
    );

-- 8. Overdue DDM Task
merge SSEmailTemplates as target
using (
    select
        'OverdueDDMTask' as TemplateID,
        N'DDM: "Overdue DDM Task"' as Name,
        N'Overdue DDM Task: %KPODDM_AssigneeNameFormatted%, Project %KPODDM_ProjectName%' as Subject,
        N'<font face="tahoma, arial, verdana, sans-serif">We would like to inform you that the task of filling out the DDM matrix %KPODDM_DDMId% assigned to %KPODDM_AssigneeNameFormatted% on the %KPODDM_ProjectName% project was not completed by the due date - %KPODDM_DueDate%.<br><br>Please initiate action to clarify reasons for the delay, reassign the task or escalate the issue to the responsible manager, if necessary.<br>Task Link: <a title="%KPODDM_TaskTitle%" href="%KPODDM_OtcsUrl%%KPODDM_TaskLink%">%KPODDM_TaskTitle%</a></font>' as Message
) as source
on target.TemplateID = source.TemplateID
when matched then
    update set
        Name = source.Name,
        Subject = source.Subject,
        Message = source.Message
when not matched then
    insert (
        TemplateID,
        Name,
        Subject,
        Message
    )
    values (
        source.TemplateID,
        source.Name,
        source.Subject,
        source.Message
    );