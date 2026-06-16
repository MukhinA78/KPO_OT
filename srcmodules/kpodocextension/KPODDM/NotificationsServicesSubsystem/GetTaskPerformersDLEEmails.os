package KPODDM::NotificationsServicesSubsystem

/*
 * Возвращает e-mail'ы DLE-получателей для текущей задачи заполнения ролей DDM.
 *
 * Ключевое:
 * - текущие исполнители задачи получают уведомление через GetTaskPerformersEmails и не включены в этот список;
 * - этот объект возвращает только DLE/lead-level получателей;
 * - дисциплины определяются через сохранённые связи KPO_DDM_WF_RoleTaskAssignments;
 * - при включённой kini-настройке KPODDM.GetDLESharedMails дополнительно добавляются shared mail адреса target-дисциплин текущей задачи.
 */
public Object GetTaskPerformersDLEEmails inherits KPODDM::NotificationsServicesSubsystem::KPODDMNotificationServiceBase
	override Boolean fEnabled = true
	override Boolean isExtraExecute = true
	override String MethodName = "KPODDM_GetTaskPerformersDLEEmails"
	override integer methodID = 91
	
	override function Assoc ExtraExecute(Object prgCtx, Integer nodeID, Integer RuleID, assoc extraData = assoc{})
		boolean getDLESharedMails = $KPODDM.Utils.getKIniSettings(prgCtx, "KPODDM", "GetDLESharedMails", /*force*/false).value
		
		Assoc res = .GetTaskInfoByExtraData(prgCtx, extraData)
		if !res.ok
			$KPODDM.Logger.logError("[%SOURCE%] GetTaskInfoByExtraData, error: %MSG%", assoc{
				"SOURCE": .MethodName,
				"MSG": res.errMsg
			})
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return .EmptyResult()
		end
		Record taskInfo = res.value
		
		res = .GetDDMDataByTaskInfo(prgCtx, taskInfo, extraData)
		if !res.ok
			$KPODDM.Logger.logError("[%SOURCE%] GetDDMDataByTaskInfo, error: %MSG%", assoc{
				"SOURCE": .MethodName,
				"MSG": res.errMsg
			})
			return res
		end
		Assoc DDMData = res.value
		
		res = $KPODDM.WFRoleTaskAssignmentUtils.GetDLEUserIDsByTaskInfo(
			prgCtx,
			DDMData,
			taskInfo,
			$KPODDM.DDMWorkUtils.SelectingRolesOfDDMEngineersStepTypeName
		)
		if !res.ok
			$KPODDM.Logger.logError("[%SOURCE%] GetDLEUserIDsByTaskInfo, error: %MSG%", assoc{
				"SOURCE": .MethodName,
				"MSG": res.errMsg
			})
			return res
		end
		
		List dleUserIDs = res.value
		dleUserIDs = $KPODDM.cleanList(dleUserIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		if $KPODDM.isEmpty(dleUserIDs) && !getDLESharedMails
			$KPODDM.Logger.logWarning("[%SOURCE%] No DLE users found. DDMID '%DDMID%', WFID '%WFID%'", assoc{
				"SOURCE": .MethodName,
				"DDMID": DDMData.DDMID,
				"WFID": taskInfo.SubWorkTask_WorkID
			})
			return .EmptyResult()
		end
		
		res = .BuildEmailsDataByKuafIDs(prgCtx, dleUserIDs)
		if !res.ok
			$KPODDM.Logger.logError("[%SOURCE%] BuildEmailsDataByKuafIDs, error: %MSG%", assoc{
				"SOURCE": .MethodName,
				"MSG": res.errMsg
			})
			return res
		end
		List emailsData = res.value
		
		if getDLESharedMails
			res = .GetDLESharedMailsByTaskInfo(
				prgCtx,
				DDMData,
				taskInfo,
				$KPODDM.DDMWorkUtils.SelectingRolesOfDDMEngineersStepTypeName
			)
			if !res.ok
				$KPODDM.Logger.logError("[%SOURCE%] GetDLESharedMailsByTaskInfo, error: %MSG%", assoc{
					"SOURCE": .MethodName,
					"MSG": res.errMsg
				})
				return res
			end
			List dleSharedMails = res.value
			
			res = .AppendSharedMailsToEmailsData(emailsData, dleSharedMails)
			if !res.ok
				$KPODDM.Logger.logError("[%SOURCE%] AppendSharedMailsToEmailsData, error: %MSG%", assoc{
					"SOURCE": .MethodName,
					"MSG": res.errMsg
				})
				return res
			end
			emailsData = res.value
		end
		
		if $KPODDM.isEmpty(emailsData)
			$KPODDM.Logger.logWarning("[%SOURCE%] No DLE emails found. DDMID '%DDMID%', WFID '%WFID%'", assoc{
				"SOURCE": .MethodName,
				"DDMID": DDMData.DDMID,
				"WFID": taskInfo.SubWorkTask_WorkID
			})
			return .EmptyResult()
		end
		
		return .DataResult(emailsData)
	end
	
	/*
	 * Возвращает shared mail адреса target-дисциплин из справочника для текущей задачи
	 */
	function Assoc GetDLESharedMailsByTaskInfo(Object prgCtx, Assoc DDMData, Record taskInfo, String StepTypeName)
		if $KPODDM.isEmpty(DDMData, "DDMID") || $KPODDM.isEmpty(DDMData, "ProjectID")
			return $KPODDM.ok({})
		end
		
		Assoc res = .GetTaskPerformerIDs(prgCtx, taskInfo, /*extraData*/assoc{})
		if !res.ok
			return res
		end
		
		List performerIDs = res.value
		performerIDs = $KPODDM.cleanList(performerIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		if $KPODDM.isEmpty(performerIDs)
			return $KPODDM.ok({})
		end
		
		Assoc taskInfoData = Assoc.FromRecord(taskInfo)
		
		res = $KPODDM.WFRoleTaskAssignmentUtils.GetActiveRoleTaskAssignmentsForPerformers(
			prgCtx,
			DDMData.DDMID,
			taskInfoData.SubWorkTask_WorkID,
			StepTypeName,
			performerIDs
		)
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok({})
		end
		
		List targetDisciplineIDs = {}
		Dynamic assignment
		for assignment in res.value
			targetDisciplineIDs = List.SetAdd(targetDisciplineIDs, assignment.TargetDisciplineID)
		end
		
		targetDisciplineIDs = $KPODDM.cleanList(targetDisciplineIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		if $KPODDM.isEmpty(targetDisciplineIDs)
			return $KPODDM.ok({})
		end
		
		List sharedMails = {}
		Integer targetDisciplineID
		
		for targetDisciplineID in targetDisciplineIDs
			res = $KPODDM.DisciplinesExtendedUtils.GetDDMDisciplineTaskParticipants(
				prgCtx,
				DDMData.ProjectID,
				targetDisciplineID,
				undefined, // CurrentPerformerID
				DDMData.DDMID,
				false, // includeGroupsInRecipients
				true // includeSharedMail
			)
			if !res.ok
				return res
			end
			Assoc participants = res.value
			
			if $KPODDM.isNotEmpty(participants.SharedMail)
				sharedMails = List.SetAdd(sharedMails, participants.SharedMail)
			end
		end
		
		sharedMails = $KPODDM.cleanList(sharedMails, StringType, /*uniqueOnly*/true, /*removeEmpty*/true)
		return $KPODDM.ok(sharedMails)
	end
	
	function Assoc AppendSharedMailsToEmailsData(List emailsData, List sharedMails)
		emailsData = $KPODDM.ifNULL(emailsData, {})
		
		if $KPODDM.isEmpty(sharedMails)
			return $KPODDM.ok(emailsData)
		end
		
		sharedMails = $KPODDM.cleanList(sharedMails, StringType, /*uniqueOnly*/true, /*removeEmpty*/true)
		sharedMails = $KPODDM.NotificationUtils.NormalizeEmails(sharedMails)
		
		String sharedMail
		for sharedMail in sharedMails
			continueif .EmailDataContainsEmail(emailsData, sharedMail)
			
			emailsData = {@emailsData, assoc{
				"email": sharedMail,
				"recipientName": sharedMail,
				"userID": undefined
			}}
		end
		
		return $KPODDM.ok(emailsData)
	end
end