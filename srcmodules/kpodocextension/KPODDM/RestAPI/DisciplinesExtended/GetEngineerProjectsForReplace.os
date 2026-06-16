package KPODDM::RestAPI::DisciplinesExtended

public Object GetEngineerProjectsForReplace inherits KPODDM::RestAPI::RestAPIBase
	override String fAction = 'GetEngineerProjectsForReplace'
	override Boolean fEnabled = true
	
	override function Assoc _Execute()
		return $KPODDM.DisciplinesExtendedUtils.GetResponsibleEngineerProjects(.fPrgCtx, .params.userID)
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'userID', IntegerType, true})		// UserID of responsible engineer
	end
end