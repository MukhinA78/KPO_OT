package KPODDM::RestAPI::DisciplinesExtended

// #175 Реализовать механизм замены или удаления юзера в дисциплине для всех Проектов. API.
public Object ReplaceEngineerInProjects inherits KPODDM::RestAPI::RestAPIBase
	override String fAction = 'ReplaceEngineerInProjects'
	override Boolean fEnabled = true
	
	override function Assoc _Execute()
		return $KPODDM.DisciplinesExtendedUtils.ReplaceResponsibleEngineers(.fPrgCtx, .params.items)
	end
	
	override function Assoc _validateParams()
		if !$KPODDM.isList(.params.items)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonArrayInvalidFormat], {"items"})
		end
		
		Dynamic rec
		for rec in .params.items
			if !$KPODDM.isAssoc(rec)
				return $KPODDM.err([KPODDM_ERROR.ArgumentArrayItemJsonObjectInvalidFormat], {"items"})
			end
		end
		
		return $KPODDM.ok()
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'items', ListType, true})		// JSON array with project/discipline/user replacement items
	end
end