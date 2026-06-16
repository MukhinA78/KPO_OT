package KPODDM::RestAPI::Reports

public Object GetAuditList inherits KPODDM::RestAPI::RestAPIBase
	override String fAction = 'GetAuditList'
	override Boolean fEnabled = true
	
	override function Assoc _Execute()
		return $KPODDM.AuditUtils.GetAuditList(.fPrgCtx, .params.pagination, .params.filters, .params.order)
	end
	
	override function Assoc _validateParams()
		if $KPODDM.isNotEmpty(.params.filters) && !$KPODDM.isAssoc(.params.filters)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonObjectInvalidFormat], {"filters"})
		end
		if $KPODDM.isNotEmpty(.params.pagination) && !$KPODDM.isAssoc(.params.pagination)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonObjectInvalidFormat], {"pagination"})
		end
		if $KPODDM.isNotEmpty(.params.order) && !$KPODDM.isList(.params.order)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonArrayInvalidFormat], {"order"})
		end
		return $KPODDM.ok()
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'filters', Assoc.AssocType, false})		// JSON object with filters params
		recArray.addRecord(.paramsDef, {'pagination', Assoc.AssocType, false})	// JSON object with pagination params
		recArray.addRecord(.paramsDef, {'order', ListType, false})				// JSON list with order params
	end
end
