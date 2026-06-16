package KPODDM::NotificationsServicesSubsystem

public Object GetTaskEISEmails inherits KPODDM::NotificationsServicesSubsystem::KPODDMNotificationServiceBase
	override Boolean fEnabled = true
	override Boolean isExtraExecute = true
	override String MethodName = "KPODDM_GetTaskEISEmails"
	override integer methodID = 92
	
	override function Assoc ExtraExecute(Object prgCtx, Integer nodeID, Integer RuleID, assoc extraData = assoc{})
		Assoc res = .GetTaskInfoByExtraData(prgCtx, extraData)
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return .EmptyResult()
		end
		Record taskInfo = res.value
		
		res = .GetDDMDataByTaskInfo(prgCtx, taskInfo, extraData)
		if !res.ok
			return res
		end
		Assoc DDMData = res.value
		Integer eisUserID = DDMData.AuthorID

		if $KPODDM.isEmpty(eisUserID)
			$KPODDM.Logger.logWarning("[%SOURCE%] EIS user not found for current DDM task", assoc{
				"SOURCE": .MethodName
			})
			return .EmptyResult()
		end
		
		res = .BuildEmailsDataByKuafIDs(prgCtx, {eisUserID})
		if !res.ok
			return res
		end
		
		return .DataResult(res.value)
	end
end