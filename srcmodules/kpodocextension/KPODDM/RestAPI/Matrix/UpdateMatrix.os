package KPODDM::RestAPI::Matrix

public Object UpdateMatrix inherits KPODDM::RestAPI::RestAPIBase
	override string fAction = 'UpdateMatrix'
	override boolean fEnabled = true
	
	override function assoc _execute()
		return $KPODDM.DDMUtils.UpdateDDM(.fPrgCtx, .params.ID, .params.data)
	end

	override function assoc _validateParams()
		if !$KPODDM.isAssoc(.params.data)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonObjectInvalidFormat], {"data"})
		end
		
		if $KPODDM.isEmpty(.params.data, 'ProjectID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'ProjectID'})
		end
		if $KPODDM.isEmpty(.params.data, 'ContractorID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'ContractorID'})
		end
		if $KPODDM.isEmpty(.params.data, 'ContractID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'ContractID'})
		end
		
		return $KPODDM.ok()
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'ID', integerType, true})		// ID of DDM Matrix
		recArray.addRecord(.paramsDef, {'data', Assoc.AssocType, true})	// JSON data for matrix
	end
end
