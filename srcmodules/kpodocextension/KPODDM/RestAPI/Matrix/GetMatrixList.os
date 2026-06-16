package KPODDM::RestAPI::Matrix

public Object GetMatrixList inherits KPODDM::RestAPI::RestAPIBase
	override String fAction = 'GetMatrixList'
	override Boolean fEnabled = true
	
	override function Assoc _execute()
		return $KPODDM.DDMUtils.GetDDMList(.fPrgCtx, .params.filters, .params.pagination, /*getHasRunningWf*/true)
	end
	
	override function Assoc _validateParams()
		if $KPODDM.isNotEmpty(.params.filters) && !$KPODDM.isAssoc(.params.filters)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonObjectInvalidFormat], {"filters"})
		end
		if $KPODDM.isNotEmpty(.params.pagination) && !$KPODDM.isAssoc(.params.pagination)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonObjectInvalidFormat], {"pagination"})
		end
		return $KPODDM.ok()
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'filters', Assoc.AssocType, false})		// JSON object with filters params
		recArray.addRecord(.paramsDef, {'pagination', Assoc.AssocType, false})	// JSON object with pagination params
	end
end