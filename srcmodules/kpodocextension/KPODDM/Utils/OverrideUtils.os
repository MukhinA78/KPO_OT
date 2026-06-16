package KPODDM::Utils

public Object OverrideUtils inherits KPODDM::KPODDMRoot
	
	// Note: To optimize the process, it can be performed to make asynchronous processing via an event worker subsystem
	public function assoc DdmWfDelegatePostProcess(object prgCtx, Record r, dynamic taskInfo)
		Assoc logContext = $KPODDM.Utils.BuildLogContext("DdmWfDelegatePostProcess", r.WorkID, r.SubWorkID, r.TaskID)
		
		// Check if it is DDM workflow
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, "select top 1 DDMID from KPO_DDM_WFData where WFID = :WFID order by DateStart desc", false, {r.WorkID})
		if !res.ok
			$KPODDM.Logger.logError(
				"[%SOURCE%] Check if it is DDM workflow, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok()
		end
		integer DDMID = res.value[1].DDMID
		
		// Prepare and write delegate data
		res = $KPODDM.WorkUtils.getPerformerId(taskInfo)
		if !res.ok
			$KPODDM.Logger.logError(
				"[%SOURCE%] getPerformerId, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
			return res
		end
		Integer fromAssigneeKuafId = res.value
		Integer toAssigneeKuafId = r.UserID
		
		res = $KPODDM.WFRoleTaskAssignmentUtils.ReassignRoleTaskAssignments(
				prgCtx,
				DDMID,
				r.WorkID,
				$KPODDM.DDMWorkUtils.SelectingRolesOfDDMEngineersStepTypeName,
				fromAssigneeKuafId,
				toAssigneeKuafId,
				prgCtx.fUserId // EventUserID
			)
		if res.ok
			$KPODDM.Logger.logInfo("[%SOURCE%] ReassignRoleTaskAssignments OK, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%'", logContext)			
		else
			$KPODDM.Logger.logError(
				"[%SOURCE%] ReassignRoleTaskAssignments, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
		end
		
		// Get DDM attrs
		res = $KPODDM.DDMWorkUtils.GetPreparedDDMAttrsFromWF(prgCtx, r.WorkID, r.SubWorkID)
		if !res.ok
			$KPODDM.Logger.logError(
				"[%SOURCE%] GetPreparedDDMAttrsFromWF, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
			return res
		end
		Assoc attrsValues = res.value
		
		// Prepare and send notify
		boolean logSendMessageData = $KPODDM.Utils.getKIniSettings(prgCtx, "KPODDM", "DDMTaskReassigned_logSendMessageData", /*force*/false).value
		string notificationTemplateId = $KPODDM.Utils.getKIniSettings(prgCtx, "KPODDM", "DDMTaskReassigned_notificationTemplateId", /*force*/false).value
		assoc additionalParams = assoc{
			"logSendMessageData": $KPODDM.ifNULL(logSendMessageData, true),
			"notificationTemplateId": $KPODDM.ifNULL(notificationTemplateId, "DDMTaskReassigned")
		}
		
		res = $KPODDM.NotificationUtils.SendDDMNotifyToTaskAssignee(
			prgCtx,
			r.WorkID,
			r.SubWorkID,
			r.TaskID,
			attrsValues,
			undefined,
			additionalParams,
			assoc{}, // advancedTagData
			logContext
		)
		if !res.ok
			$KPODDM.Logger.logError(
				"[%SOURCE%] SendDDMNotifyToTaskAssignee, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
		end
		return res
	end
	
end
