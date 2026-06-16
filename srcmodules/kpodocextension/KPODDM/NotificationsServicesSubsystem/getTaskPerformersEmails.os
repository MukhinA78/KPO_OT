package KPODDM::NotificationsServicesSubsystem

public Object GetTaskPerformersEmails inherits KPODDM::NotificationsServicesSubsystem::KPODDMNotificationServiceBase
	override Boolean fEnabled = true
	override Boolean isExtraExecute = true
	override String MethodName = "KPODDM_GetTaskPerformersEmails"
	override integer methodID = 90
	
	override function Assoc ExtraExecute(Object prgCtx, Integer nodeID, Integer RuleID, assoc extraData = assoc{})
		Assoc res = .GetTaskInfoByExtraData(prgCtx, extraData)
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return .EmptyResult()
		end
		Record taskInfo = res.value
		
		res = .GetTaskPerformerIDs(prgCtx, taskInfo, extraData)
		if !res.ok
			return res
		end
		List performerIDs = res.value
		
		if $KPODDM.isEmpty(performerIDs)
			return .EmptyResult()
		end
		
		res = .BuildEmailsDataByKuafIDs(prgCtx, performerIDs)
		if !res.ok
			return res
		end
		
		return .DataResult(res.value)
	end
end