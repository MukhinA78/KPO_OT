package KPODDM::RestAPI::DisciplinesExtended

public Object GetEngineerEditableDisciplinesByProject inherits KPODDM::RestAPI::RestAPIBase
	override String fAction = 'GetEngineerEditableDisciplinesByProject'
	override Boolean fEnabled = true
	
	override function Assoc _Execute()
		integer userID = $KPODDM.ifNULL(.params.UserID, .fPrgCtx.fUserId)
		return $KPODDM.DisciplinesExtendedUtils.GetEngineerEditableDisciplinesByProject(.fPrgCtx, .params.ProjectID, UserID)
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'ProjectID', IntegerType, true})	// ProjectID
		recArray.addRecord(.paramsDef, {'UserID', IntegerType, false})		// UserID of responsible engineer/DLE
	end
end