package KPODDM::RestAPI::Matrix

public Object CreateDocument inherits KPODDM::RestAPI::RestAPIBase
	override string fAction = 'CreateDocument'
	override boolean fEnabled = true
	
	override function assoc _execute()
		return $KPODDM.DDMUtils.CreateDDMDocument(.fPrgCtx, .params.ID, .params.data)
	end
	
	override function assoc _validateParams()
		if !$KPODDM.isAssoc(.params.data)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonObjectInvalidFormat], {"data"})
		end
		return $KPODDM.ok()
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'ID', IntegerType, true})		// ID of DDM Matrix
		recArray.addRecord(.paramsDef, {'data', Assoc.AssocType, true})	// JSON object of document's data
	end
end
