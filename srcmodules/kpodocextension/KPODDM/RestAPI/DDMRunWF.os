package KPODDM::RestAPI

public Object DDMRunWF inherits KPODDM::RestAPI::RestAPIBase
	override string fAction = 'DDMRunWF'
	override boolean fEnabled = true
	
	override function assoc _execute()
		return $KPODDM.DDMWorkUtils.RunDDMWF(.fPrgCtx, .params)
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'DDMID', IntegerType, true})
		recArray.addRecord(.paramsDef, {'WFTitle', StringType, false})						// Workflow instance title
		recArray.addRecord(.paramsDef, {'IsNewDDM', BooleanType, false})					// Workflow attribute
		recArray.addRecord(.paramsDef, {'IsWithoutResponseEngineers', BooleanType, false})	// Workflow attribute
		recArray.addRecord(.paramsDef, {'sharedLink', StringType, false})					// Workflow attribute 
	end
end
