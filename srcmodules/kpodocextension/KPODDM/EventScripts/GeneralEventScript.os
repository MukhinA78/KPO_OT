package KPODDM::EventScripts

public Object GeneralEventScript inherits KPODDM::EventScripts::GeneralEventScriptBase
	override boolean fEnabled = true
	public String fUpdateDDMStatus = 'KPO DDM: Update DDM status.'
	public String fSendNotifyTaskAssignedPopulateDDMRoles = 'KPO DDM: Send notify Task Assigned: Populate DDM Roles.'
	public String fSendNotifyDDMCompletedAndRequiresApproval = 'KPO DDM: DDM Completed and Requires Approval.'
	public String fSendNotifyDDMApproveEIS = 'KPO DDM: Send notify DDM approve EIS.'
	public String fCompleteRelatedTasksBySourceDiscipline = 'KPO DDM: Complete related tasks by source discipline.'
	public String fSetTaskDueDateFromWFAttr = 'KPO DDM: Set task due date from workflow attribute.'
	public String fFillDLEdata = 'KPO DDM: Fill DLE data.'
	
	public function assoc UpdateDDMStatus(object prgCtx, WAPIWork work, integer workID, integer subWorkID, integer taskID, integer returnSubWorkID, integer returnTaskID, integer performerID = undefined)
		String eventScriptName = .fUpdateDDMStatus
		Assoc logContext = $KPODDM.Utils.BuildLogContext(eventScriptName, workID, subWorkID, taskID)
		String DDMWfAttrStatusName = 'DDM Matrix status'
		
		// Get DDM attrs and status
		Assoc res = $KPODDM.DDMWorkUtils.GetPreparedDDMAttrsFromWF(prgCtx, workID, subWorkID, {DDMWfAttrStatusName})
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetPreparedDDMAttrsFromWF", res, logContext)
		end
		Assoc attrsValues = res.value
		$KPODDM.UnexpandAssocValues(attrsValues, IntegerType, /*makeCopy*/false)
		
		// Keep only DDM lookup attrs
		Integer DDMStatusFromWF = attrsValues.(DDMWfAttrStatusName)
		Assoc.Delete(attrsValues, DDMWfAttrStatusName)
		
		// Resolve DDM
		res = $KPODDM.DDMUtils.GetDDMRawData(prgCtx, /*ddmID*/undefined, attrsValues)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetDDMRawData", res, logContext)
		end
		Integer DDMID = res.value.ID
		
		// Update matrix status
		res = $KPODDM.DDMUtils.UpdateMatrixStatus(prgCtx, DDMID, DDMStatusFromWF)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "UpdateMatrixStatus", res, logContext)
		end
		
		return res
	end
	
	public function assoc SendNotifyTaskAssignedPopulateDDMRoles(object prgCtx, WAPIWork work, integer workID, integer subWorkID, integer taskID, integer returnSubWorkID, integer returnTaskID, integer performerID = undefined)
		String eventScriptName = .fSendNotifyTaskAssignedPopulateDDMRoles
		Assoc logContext = $KPODDM.Utils.BuildLogContext(eventScriptName, workID, subWorkID, taskID)
		
		Assoc additionalParams = .GetAdditionalParams(
			assoc{
				"forceSend": false,
				"logSendMessageData": true,
				"notificationTemplateId": "TaskAssignedFillDDMRoles"
			}
		)
		
		Assoc res = $KPODDM.DDMWorkUtils.GetPreparedDDMAttrsFromWF(prgCtx, workID, subWorkID)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetPreparedDDMAttrsFromWF", res, logContext)
		end
		Assoc attrsValues = res.value
		
		res = $KPODDM.NotificationUtils.SendDDMNotifyToTaskAssignee(
			prgCtx,
			workID,
			subWorkID,
			taskID,
			attrsValues,
			undefined, // taskInfo
			additionalParams,
			assoc{}, // advancedTagData
			logContext
		)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "SendDDMNotifyToTaskAssignee", res, logContext)
		end
		
		return res
	end
	
	public function assoc SendNotifyDDMCompletedAndRequiresApproval(object prgCtx, WAPIWork work, integer workID, integer subWorkID, integer taskID, integer returnSubWorkID, integer returnTaskID, integer performerID = undefined)
		String eventScriptName = .fSendNotifyDDMCompletedAndRequiresApproval
		Assoc logContext = $KPODDM.Utils.BuildLogContext(eventScriptName, workID, subWorkID, taskID)
		
		Assoc additionalParams = .GetAdditionalParams(
			assoc{
				"forceSend": false,
				"logSendMessageData": true,
				"notificationTemplateId": "DDMCompleteRequireApprov"
			}
		)
		
		Assoc res = $KPODDM.DDMWorkUtils.GetPreparedDDMAttrsFromWF(prgCtx, workID, subWorkID)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetPreparedDDMAttrsFromWF", res, logContext)
		end
		Assoc attrsValues = res.value
		
		res = $KPODDM.NotificationUtils.SendDDMNotifyToTaskAssignee(
			prgCtx,
			workID,
			subWorkID,
			taskID,
			attrsValues,
			undefined, // taskInfo
			additionalParams,
			assoc{}, // advancedTagData
			logContext
		)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "SendDDMNotifyToTaskAssignee", res, logContext)
		end
		
		return res
	end
	
	public function assoc SendNotifyDDMApproveEIS(object prgCtx, WAPIWork work, integer workID, integer subWorkID, integer taskID, integer returnSubWorkID, integer returnTaskID, integer performerID = undefined)
		String eventScriptName = .fSendNotifyDDMApproveEIS
		Assoc logContext = $KPODDM.Utils.BuildLogContext(eventScriptName, workID, subWorkID, taskID)
		
		Assoc additionalParams = .GetAdditionalParams(
			assoc{
				"forceSend": false,
				"logSendMessageData": true,
				"notificationTemplateId": "DDMMatrixApproved",
				"recipientsAttrs": {
					assoc{"name": "Notification recipients emails",	"type": "email"},
					assoc{"name": "For Information",				"type": "email"},
					assoc{"name": "DLE user",						"type": "kuaf"}
				}
			}
		)
			
		dynamic recipientsAttrs = additionalParams.recipientsAttrs
		if !$KPODDM.isEmpty(recipientsAttrs) && !$KPODDM.isList(recipientsAttrs)
			$KPODDM.Logger.logError("[%SOURCE%] Incorrect type of argument recipientsAttrs, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%'", logContext)
			return $KPODDM.err([KPODDM_ERROR.ArgumentInvalidType], {"recipientsAttrs", "List"})
		end
		List wfAttrsNames = .GetRecipientAttrNames(recipientsAttrs)
	
		assoc res = $KPODDM.DDMWorkUtils.GetPreparedDDMAttrsFromWF(prgCtx, workID, subWorkID, wfAttrsNames)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetPreparedDDMAttrsFromWF", res, logContext)
		end
		Assoc attrsValues = res.value
	
		res = .BuildRecipientsEmailsFromAttrs(prgCtx, attrsValues, recipientsAttrs)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "BuildRecipientsEmailsFromAttrs", res, logContext)
		end
		List recipientsEmails = res.value
	
		res = $KPODDM.NotificationUtils.SendDDMNotification(
			prgCtx,
			attrsValues,
			recipientsEmails,
			additionalParams,
			undefined, // taskInfo
			assoc{}, // advancedTagData
			logContext
		)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "SendDDMNotification", res, logContext)
		end
		
		return res
	end
	
	public function assoc fillDLEdata(object prgCtx, WAPIWork work, integer workID, integer subWorkID, integer taskID, integer returnSubWorkID, integer returnTaskID, integer performerID = undefined)
		String eventScriptName = .fFillDLEdata
		Assoc logContext = $KPODDM.Utils.BuildLogContext(eventScriptName, workID, subWorkID, taskID)
		
		// Get DDM attrs
		Assoc res = $KPODDM.DDMWorkUtils.GetPreparedDDMAttrsFromWF(prgCtx, workID, subWorkID, {"IsWithoutResponseEngineers"})
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetPreparedDDMAttrsFromWF", res, logContext)
		end
		Assoc attrsValues = res.value
		$KPODDM.UnexpandAssocValues(attrsValues, IntegerType, /*makeCopy*/false)
		boolean IsWithoutResponseEngineers = !!attrsValues.('IsWithoutResponseEngineers')
		
		// Resolve DDM
		res = $KPODDM.DDMUtils.GetDDMRawData(prgCtx, /*ddmID*/undefined, attrsValues)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetDDMRawData", res, logContext)
		end
		assoc DDMData = res.value
		
		res = $KPODDM.WFRoleTaskAssignmentUtils.ResolveDDMRoleFillingTaskPerformersByDDMID(prgCtx, DDMData.ID, DDMData.ProjectID)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "ResolveDDMRoleFillingTaskPerformersByDDMID", res, logContext)
		end
		list AllPersonalTaskPerformers = res.value.AllPersonalTaskPerformers
		list PerformerAssignments = res.value.PerformerAssignments
		
		// Fill DLE user
		assoc attrsValuesToBeSet
		attrsValuesToBeSet.('DLE user') = AllPersonalTaskPerformers
		// Wf keeps attrs names with underscores like 'DLE_user' instead 'DLE user', so do replace
		$KPODDM.ReplaceSubstringInAssocKeys(attrsValuesToBeSet, ' ', '_', /*makeCopy*/false)
		
		res = $KPODDM.WorkUtils.setWorkAttrValues(prgCtx, /*work*/undefined, workID, subWorkID, attrsValuesToBeSet)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "setWorkAttrValues", res, logContext)
		end
		
		if IsWithoutResponseEngineers
			return $KPODDM.ok()
		end
		
		// Save DLE data
		res = $KPODDM.WFRoleTaskAssignmentUtils.SaveRoleTaskAssignments(
			prgCtx,
			DDMData.ID,
			workId,
			$KPODDM.DDMWorkUtils.SelectingRolesOfDDMEngineersStepTypeName,
			PerformerAssignments,
			prgCtx.fUserId
		)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "SaveRoleTaskAssignments", res, logContext)
		end
		
		return $KPODDM.ok()
	end

	public function assoc CompleteRelatedTasksBySourceDiscipline(object prgCtx, WAPIWork work, integer workID, integer subWorkID, integer taskID, integer returnSubWorkID, integer returnTaskID, integer performerID = undefined)
		String eventScriptName = .fCompleteRelatedTasksBySourceDiscipline
		Assoc logContext = $KPODDM.Utils.BuildLogContext(eventScriptName, workID, subWorkID, taskID)
		
		$KPODDM.Logger.logInfo("[%SOURCE%] Started, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', prgCtxUserID '%PRGCTXUSERID%'",
			$KPODDM.Utils.ExtendLogContext(logContext, assoc{"PRGCTXUSERID": prgCtx.fUserID}))
		
		if !!prgCtx.GetProperty("isAutoCompleteRoleFillingTaskActive")
			$KPODDM.Logger.logInfo("[%SOURCE%] Already in process, skip current instance, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%'", logContext)
			return $KPODDM.ok()
		end
		
		// Get task info
		Assoc res = $KPODDM.WorkUtils.getTaskInfo(prgCtx, workID, subWorkID, taskID)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "getTaskInfo", res, logContext)
		end
		recarray taskInfo = res.value
		
		if $KPODDM.WorkUtils.isOrchestraStep(taskInfo)
			$KPODDM.Logger.logInfo("[%SOURCE%] It's Orchestra Step, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%'", logContext)
			return $KPODDM.ok()
		end
		
		// Get additional params
		Assoc additionalParams = .GetAdditionalParams()
		if $KPODDM.isEmpty(additionalParams, "StepTypeName")
			$KPODDM.Logger.logError("[%SOURCE%] StepTypeName from additionalParams is empty, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%'", logContext)
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {"additionalParams.StepTypeName"})
		end
		String StepTypeName = $KPODDM.toString(additionalParams.StepTypeName)
		
		String AutoCompleteDisposition = undefined
		String taskDispo = $KPODDM.WorkUtils.getTaskDisposition(prgCtx, subWorkId, taskId)
		if $KPODDM.isNotEmpty(taskDispo)
			AutoCompleteDisposition = taskDispo
		elseif $KPODDM.isNotEmpty(additionalParams, "AutoCompleteDisposition")
			AutoCompleteDisposition = $KPODDM.toString(additionalParams.AutoCompleteDisposition)
		end
		
		// Get task info assignee Kuaf Id
		res = $KPODDM.WorkUtils.getPerformerId(taskInfo)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "getPerformerId", res, logContext)
		end
		integer assigneeKuafId = res.value
		
		// Get DDM attrs
		res = $KPODDM.DDMWorkUtils.GetPreparedDDMAttrsFromWF(prgCtx, workID, subWorkID)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetPreparedDDMAttrsFromWF", res, logContext)
		end
		Assoc attrsValues = res.value
		$KPODDM.UnexpandAssocValues(attrsValues, IntegerType, /*makeCopy*/false)
		
		// Resolve DDM
		res = $KPODDM.DDMUtils.GetDDMRawData(prgCtx, /*ddmID*/undefined, attrsValues)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetDDMRawData", res, logContext)
		end
		Integer DDMID = res.value.ID
		
		// Check if this task is part of orchestra step
		res = $KPODDM.WorkUtils.getParentTaskInfoForSubWorkTask(prgCtx, taskInfo)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "getParentTaskInfoForSubWorkTask", res, logContext)
		end
		dynamic parentTaskInfo = res.value
		
		boolean isTaskPartOfOrchestraStep
		if $KPODDM.isNotEmpty(parentTaskInfo)
			isTaskPartOfOrchestraStep = $KPODDM.WorkUtils.isOrchestraStep(parentTaskInfo)
		end
		
		if isTaskPartOfOrchestraStep
			res = $KPODDM.WFRoleTaskAssignmentUtils.AutoCompleteRelatedRoleFillingTasksBySourceDiscipline(
				prgCtx,
				DDMID,
				workID,
				subWorkID,
				taskID,
				StepTypeName,
				assigneeKuafId, // CompletedPerformerID
				assigneeKuafId, // EventUserID
				AutoCompleteDisposition
			)
			if res.ok
				$KPODDM.Logger.logInfo("[%SOURCE%] AutoCompleteRelatedRoleFillingTasksBySourceDiscipline, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', result: %MSG%",
					$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.value}))
			else
				// There is no need to force push such error for user
				.FailEventScriptOperation(eventScriptName, "AutoCompleteRelatedRoleFillingTasksBySourceDiscipline", res, logContext)
			end
			
			return $KPODDM.ok()
		end
		
		// This task was assigned for one performer only
		res = $KPODDM.WFRoleTaskAssignmentUtils.CompleteRoleTaskAssignmentsForPerformer(
			prgCtx,
			DDMID,
			WorkID,
			StepTypeName,
			assigneeKuafId, // CompletedPerformerID
			'completed',
			assigneeKuafId, // EventUserID
			'Role filling task completed by performer',
			true // useTrans
		)
		if res.ok
			res = $KPODDM.ok(Assoc{
				'CompletedPerformerID' : assigneeKuafId,
				'AutoCompletedPerformers' : {},
				'Message' : 'Completed task was not orchestra step'
			})
			$KPODDM.Logger.logInfo("[%SOURCE%] CompleteRoleTaskAssignmentsForPerformer, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', result: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.value}))
		else
			// There is no need to force push such error for user
			.FailEventScriptOperation(eventScriptName, "CompleteRoleTaskAssignmentsForPerformer", res, logContext)
		end
		
		return $KPODDM.ok()
	end
	
	public function assoc SetTaskDueDateFromWFAttr(object prgCtx, WAPIWork work, integer workID, integer subWorkID, integer taskID, integer returnSubWorkID, integer returnTaskID, integer performerID = undefined)
		String eventScriptName = .fSetTaskDueDateFromWFAttr
		Assoc logContext = $KPODDM.Utils.BuildLogContext(eventScriptName, workID, subWorkID, taskID)
		Assoc additionalParams = .GetAdditionalParams(assoc{"srcAttrName": "Deadline"})
		
		string srcAttrName = additionalParams.srcAttrName
		if !$KPODDM.isString(additionalParams.srcAttrName)
			$KPODDM.Logger.logError("[%SOURCE%] Incorrect argument 'srcAttrName', workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%'", logContext)
			return $KPODDM.err([KPODDM_ERROR.ArgumentInvalidType], {"additionalParams.srcAttrName", "String"})
		end
		
		Assoc res = $KPODDM.WorkUtils.GetPreparedAttrsFromWF(prgCtx, workID, subWorkID, {srcAttrName})
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "GetPreparedAttrsFromWF", res, logContext)
		end
		Assoc attrsValues = res.value
		$KPODDM.UnexpandAssocValues(attrsValues, DateType, /*makeCopy*/false)
		
		dynamic dueDate = attrsValues.(srcAttrName)
		if !$KPODDM.isDate(dueDate)
			$KPODDM.Logger.logError("[%SOURCE%] Incorrect value of srcAttrName '%SRCATTRNAME%': '%SRCATTRVALUE%', workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%'",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"SRCATTRNAME": srcAttrName, "SRCATTRVALUE": dueDate}))
			return $KPODDM.err([KPODDM_ERROR.ArgumentInvalidType], {srcAttrName, "Date"})
		end
		
		res = $KPODDM.WorkUtils.setWFTaskDueDate(prgCtx, workId, subWorkId, taskId, dueDate)
		if !res.ok
			return .FailEventScriptOperation(eventScriptName, "setWFTaskDueDate", res, logContext)
		end
		if res.value == 0
			$KPODDM.Logger.logWarning("[%SOURCE%] Due date was not updated. Task may be inactive or not found. WorkID: %WORKID%, SubWorkID: %SUBWORKID%, TaskID: %TASKID%", logContext)
		end
		
		return $KPODDM.ok()
	end
	
	private function _test(dynamic res = undefined, object prgCtx = $SSCommon.Utils.getAdminPrgCtx())
		integer workID, subWorkID, taskID
		
		workID = 11666595
		subWorkID = workID
		taskID = 1
		res = .UpdateDDMStatus(prgCtx, undefined, workID, subWorkID, taskID, undefined, undefined, undefined)

		// Empty recipients list
		// https://tstdoc26.kio.kz/otcs/cs.exe/app/processes/11682821/11682821/2
//		workID = 11682821
//		subWorkID = workID
//		taskID = 2
//		res = .SendNotifyDDMApproveEIS(prgCtx, undefined, workID, subWorkID, taskID, undefined, undefined, undefined)
		
		// Filled recipients list
		// https://tstdoc26.kio.kz/otcs/cs.exe/app/processes/11682472/11682472/2
//		workID = 11682472
//		subWorkID = workID
//		taskID = 2
//		res = .SendNotifyDDMApproveEIS(prgCtx, undefined, workID, subWorkID, taskID, undefined, undefined, undefined)

		// Check generated URL link in e-mail's body
//		workID = 11695207
//		subWorkID = workID
//		taskID = 1
//		res = .SendNotifyDDMApproveEIS(prgCtx, undefined, workID, subWorkID, taskID, undefined, undefined, undefined)

		// Test sending e-mails for DLE users (users and groups)
//		attrsValues.('DLE user') = {@attrsValues.('DLE user'), @{850318, 5580709}} // just for test
//		workID = 11696951
//		subWorkID = workID
//		taskID = 1
//		res = .SendNotifyDDMApproveEIS(prgCtx, undefined, workID, subWorkID, taskID, undefined, undefined, undefined)

//		workID = 11697757
//		subWorkID = workID
//		taskID = 2
//		Object wSession = prgCtx.WSession()
//		WAPIWORK work = wSession.AllocWork()
//		res = .KPODDMTestGeneralES(prgCtx, work, workID, subWorkID, taskID, 0, 0, undefined)
		
		echo(res)
	end
end