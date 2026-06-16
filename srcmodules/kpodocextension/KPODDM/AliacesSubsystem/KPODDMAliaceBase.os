package KPODDM::AliacesSubsystem

public Object KPODDMAliaceBase inherits KPONOTIFICATIONS::AliacesSubsystem::KPONotificationsAliacesSubsystem
	override Boolean fEnabled = false
	
	override function Assoc Execute(Object prgCtx, Integer nodeID, Integer RuleID, Assoc extraData)
		extraData = $KPODDM.ifNULL(extraData, assoc{})
		
		Assoc res = .GetDDMTagData(prgCtx, extraData)
		if !res.ok
			return res
		end
		Assoc tagData = res.value
		
		String tagValue = $KPODDM.ifNULL(tagData.(.methodName), "")
		return assoc{"ok": true, "data": tagValue}
	end
	
	private function Assoc GetDDMTagData(Object prgCtx, Assoc extraData)
		if $KPODDM.isNotEmpty(extraData, "DDMtagData")
			return $KPODDM.ok(extraData.DDMtagData)
		end
		
		Assoc res = $KPODDM.NotificationUtils.BuildTagDataForDDMNotifyByTaskInfo(prgCtx, extraData.taskInfo)
		if !res.ok
			$KPODDM.Logger.logError("[%SOURCE%] BuildTagDataForDDMNotifyByTaskInfo, error: %MSG%", assoc{"SOURCE": .methodName, "MSG": res.errMsg})
			return res
		end
		extraData.DDMtagData = res.value
		
		return $KPODDM.ok(extraData.DDMtagData)
	end
end