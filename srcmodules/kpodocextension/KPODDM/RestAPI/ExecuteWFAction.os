package KPODDM::RestAPI

public Object ExecuteWFAction inherits KPODDM::RestAPI::RestAPIBase
	override string fAction = 'ExecuteWFAction'
	override boolean fEnabled = true
	
	override function assoc _execute()
		return $KPODDM.WorkUtils.ExecuteWFAction(.fPrgCtx, .params)
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'WorkID', IntegerType, true})
		
		// stop | archive | delete | stopAndArchive | stopAndDelete | stopWithCompletionAction
		recArray.addRecord(.paramsDef, {'Action', StringType, true})
		
		recArray.addRecord(.paramsDef, {'Comment', StringType, false})
		
		// Optional. Used only for stop scenarios
		recArray.addRecord(.paramsDef, {'MarkTasksAsUnready', BooleanType, false})
	end
end