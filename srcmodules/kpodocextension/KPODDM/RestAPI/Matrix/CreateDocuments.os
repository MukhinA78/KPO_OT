package KPODDM::RestAPI::Matrix

public Object CreateDocuments inherits KPODDM::RestAPI::RestAPIBase
	override string fAction = 'CreateDocuments'
	override boolean fEnabled = true
	
	override function assoc _execute()
		return $KPODDM.DDMUtils.CreateDDMDocuments(.fPrgCtx, .params.ID, .params.data)
	end
	
	override function assoc _validateParams()
		if !$KPODDM.isList(.params.data)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonArrayInvalidFormat], {"data"})
		end
		
		dynamic item
		for item in .params.data
			if !$KPODDM.isAssoc(item)
				return $KPODDM.err([KPODDM_ERROR.ArgumentArrayItemJsonObjectInvalidFormat], {"data"})
			end
		end
		
		return $KPODDM.ok()
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'ID', IntegerType, true})	// ID of DDM Matrix
		recArray.addRecord(.paramsDef, {'data', ListType, true})	// JSON data for list of document objects
	end
end
