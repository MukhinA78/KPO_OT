package KPODDM::NotificationsServicesSubsystem

public Object KPODDMNotificationServiceBase inherits KPONOTIFICATIONS::ServiceSubsystem::KPONotificationsServicesSubsystem
	override 	Boolean	fEnabled = false
	
	function Assoc EmptyResult()
		return assoc{"ok": true, "errMsg": "", "data": {}}
	end
	
	function Assoc DataResult(List data)
		return assoc{"ok": true, "errMsg": "", "data": $KPODDM.ifNULL(data, {})}
	end
	
	function Assoc GetDataForRule(Assoc extraData = assoc{})
		if $KPODDM.isEmpty(extraData, "dataForRule") || (!$KPODDM.isRecArray(extraData.dataForRule) && !$KPODDM.isRecord(extraData.dataForRule))
			return $KPODDM.ok()
		end
		
		Record dataForRule = $KPODDM.isRecArray(extraData.dataForRule) ? extraData.dataForRule[1] : extraData.dataForRule
		return $KPODDM.ok(dataForRule)
	end
	
	function Assoc GetTaskInfoByExtraData(Object prgCtx, Assoc extraData = assoc{})
		if $KPODDM.isNotEmpty(extraData, "taskInfo") && ($KPODDM.isRecord(extraData.taskInfo) || $KPODDM.isRecArray(extraData.taskInfo))
			return $KPODDM.ok($KPODDM.isRecArray(extraData.taskInfo) ? extraData.taskInfo[1] : extraData.taskInfo)
		end
		
		Assoc res = .GetDataForRule(extraData)
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return .EmptyResult()
		end
		Record dataForRule = res.value
		
		res = $KPODDM.WorkUtils.getTaskInfo(prgCtx, dataForRule.WorkID, dataForRule.SubWorkID, dataForRule.TaskID)
		if !res.ok
			$KPODDM.Logger.logError("[%SOURCE%] getTaskInfo, error: %MSG%", assoc{
				"SOURCE": .MethodName,
				"MSG": res.errMsg
			})
			return res
		end
		
		extraData.taskInfo = res.value[1]
		return $KPODDM.ok(extraData.taskInfo)
	end
	
	function Assoc GetDDMDataByTaskInfo(Object prgCtx, Record taskInfo, Assoc extraData = assoc{})
		if $KPODDM.isNotEmpty(extraData, "DDMData")
			return $KPODDM.ok(extraData.DDMData)
		end
		
		Assoc res
		Assoc attrsValues
		if $KPODDM.isNotEmpty(extraData, "DDMAttrsValues")
			attrsValues = extraData.DDMAttrsValues
		else
			res = $KPODDM.DDMWorkUtils.GetPreparedDDMAttrsFromWF(
				prgCtx,
				taskInfo.SubWorkTask_WorkID,
				taskInfo.SubWorkTask_SubWorkID
			)
			if !res.ok
				$KPODDM.Logger.logError("[%SOURCE%] GetPreparedDDMAttrsFromWF, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%", assoc{
					"SOURCE": .MethodName,
					"WFID": taskInfo.SubWorkTask_WorkID,
					"SUBWFID": taskInfo.SubWorkTask_SubWorkID,
					"TASKID": taskInfo.SubWorkTask_TaskID,
					"MSG": res.errMsg
				})
				return res
			end
			attrsValues = res.value
			extraData.DDMAttrsValues = attrsValues
		end
		
		Assoc DDMUniqueKeys = assoc{
			"ProjectID": attrsValues.ProjectID,
			"ContractorID": attrsValues.ContractorID,
			"ContractID": attrsValues.ContractID
		}
		$KPODDM.UnexpandAssocValues(DDMUniqueKeys, IntegerType, /*makeCopy*/false)
		
		if $KPODDM.isEmpty(DDMUniqueKeys.ProjectID) || $KPODDM.isEmpty(DDMUniqueKeys.ContractorID) || $KPODDM.isEmpty(DDMUniqueKeys.ContractID)
			return $KPODDM.err("DDM unique keys are incomplete")
		end
		
		res = $KPODDM.DDMUtils.GetDDMData(
			prgCtx,
			/*DDMID*/undefined,
			/*needDocs*/false,
			DDMUniqueKeys
		)
		if !res.ok
			$KPODDM.Logger.logError("[%SOURCE%] GetDDMData, error: %MSG%", assoc{
				"SOURCE": .MethodName,
				"MSG": res.errMsg
			})
			return res
		end
		
		extraData.DDMData = res.value
		return $KPODDM.ok(extraData.DDMData)
	end
	
	function Assoc GetTaskPerformerIDs(Object prgCtx, Record taskInfo, Assoc extraData = assoc{})
		if $KPODDM.isNotEmpty(extraData, "taskPerformerIDs")
			return $KPODDM.ok(extraData.taskPerformerIDs)
		end
		
		Assoc res
		
		if !$KPODDM.WorkUtils.isOrchestraStep(taskInfo)
			res = $KPODDM.WorkUtils.getPerformerId(taskInfo)
			if !res.ok
				$KPODDM.Logger.logError("[%SOURCE%] getPerformerId, error: %MSG%", assoc{
					"SOURCE": .MethodName,
					"MSG": res.errMsg
				})
				return res
			end
			
			if $KPODDM.isEmpty(res.value)
				extraData.taskPerformerIDs = {}
				return $KPODDM.ok(extraData.taskPerformerIDs)
			end
			
			extraData.taskPerformerIDs = {res.value}
			return $KPODDM.ok(extraData.taskPerformerIDs)
		end
		
		res = $KPODDM.WorkUtils.getOrchestraStepPerformersByTaskInfo(prgCtx, taskInfo)
		if !res.ok
			$KPODDM.Logger.logError("[%SOURCE%] getOrchestraStepPerformersByTaskInfo, error: %MSG%", assoc{
				"SOURCE": .MethodName,
				"MSG": res.errMsg
			})
			return res
		end
		
		List performers = res.value
		performers = $KPODDM.cleanList(performers, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		extraData.taskPerformerIDs = performers
		return $KPODDM.ok(extraData.taskPerformerIDs)
	end
	
	function Assoc BuildEmailsDataByKuafIDs(Object prgCtx, List userIDs)
		List emailsData = {}
		
		if $KPODDM.isEmpty(userIDs)
			return $KPODDM.ok(emailsData)
		end
		
		userIDs = $KPODDM.cleanList(userIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		Assoc res
		Integer userID
		
		for userID in userIDs
			res = $KPODDM.Utils.getKuafEmail(prgCtx, userID)
			if !res.ok
				$KPODDM.Logger.logError("[%SOURCE%] getKuafEmail, userID '%USERID%', error: %MSG%", assoc{
					"SOURCE": .MethodName,
					"USERID": userID,
					"MSG": res.errMsg
				})
				return res
			end
			
			List normalizedEmails = $KPODDM.NotificationUtils.NormalizeEmails(res.value)
			continueif $KPODDM.isEmpty(normalizedEmails)
			
			String email
			for email in normalizedEmails
				continueif .EmailDataContainsEmail(emailsData, email)
				
				emailsData = {@emailsData, assoc{
					"email": email,
					"recipientName": email,
					"userID": userID
				}}
			end
		end
		
		return $KPODDM.ok(emailsData)
	end
	
	function Boolean EmailDataContainsEmail(List emailsData, String email)
		if $KPODDM.isEmpty(emailsData) || $KPODDM.isEmpty(email)
			return false
		end
		
		String normalizedEmail = Str.Upper(Str.String(email))
		
		Dynamic rec
		for rec in emailsData
			if $KPODDM.isNotEmpty(rec, "email") && Str.Upper(Str.String(rec.email)) == normalizedEmail
				return true
			end
		end
		
		return false
	end

	override function Assoc Execute(Object prgCtx, Integer nodeID, Integer ruleID)
		return .EmptyResult()
	end
end
