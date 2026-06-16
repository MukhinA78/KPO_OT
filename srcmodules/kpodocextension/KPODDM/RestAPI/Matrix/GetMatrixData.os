package KPODDM::RestAPI::Matrix

public Object GetMatrixData inherits KPODDM::RestAPI::RestAPIBase
	override String fAction = 'GetMatrixData'
	override Boolean fEnabled = true
	
	override function Assoc _execute()
		return $KPODDM.DDMUtils.GetDDMData(.fPrgCtx, .params.ID, /*needDocs*/true, .params.data, /*getHasRunningWf*/true)
	end
	
	override function Assoc _validateParams()
		if $KPODDM.isEmpty(.params.ID) && $KPODDM.isEmpty(.params.data)
			return $KPODDM.err([KPODDM_ERROR.RequiredOneOfFields], {{"ID", "data"}})
		end
		if $KPODDM.isNotEmpty(.params.data) && !$KPODDM.isAssoc(.params.data)
			return $KPODDM.err([KPODDM_ERROR.ArgumentJsonObjectInvalidFormat], {"data"})
		end
		return $KPODDM.ok()
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'ID', IntegerType, false})			// ID of DDM Matrix
		recArray.addRecord(.paramsDef, {'data', Assoc.AssocType, false})	// JSON object with filters for DDM Matrix
	end
end