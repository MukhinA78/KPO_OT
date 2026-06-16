package KPODDM::RestAPI::Matrix

public Object UpdateMatrixStatus inherits KPODDM::RestAPI::RestAPIBase
	override string fAction = 'UpdateMatrixStatus'
	override boolean fEnabled = true
	
	override function assoc _execute()
		return $KPODDM.DDMUtils.UpdateMatrixStatus(.fPrgCtx, .params.ID, .params.StatusID)
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'ID', integerType, true})		// ID of DDM Matrix
		recArray.addRecord(.paramsDef, {'StatusID', integerType, true})	// ID of DDM Matrix status
	end
end
