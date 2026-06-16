package KPODDM::RestAPI::Test

public Object RunAgent inherits KPODDM::RestAPI::Test::RestAPIBaseTest
	override String fAction = 'RunAgent'
	override Boolean fEnabled = true
	
	override function Assoc _Execute()
		return .run(.params)
	end
	
	override function _defineParams()
		recArray.addRecord(.paramsDef, {'agentName', StringType, true})
		recArray.addRecord(.paramsDef, {'agentData', Assoc.AssocType, false}) // 'selectedRuleID' IntegerType
	end
	
	private function assoc run(assoc params)
		assoc res = .getAllAgents()
		if !res.ok
			return res
		end
		
		// Notify agents logic
		if !(params.agentName in {"writeToQueue", "sendFromQueue"})
			return $KPODDM.err("Incorrect agentName: %1", {params.agentName})
		end
		
		res = .findAgent(params.agentName)
		if !res.ok
			return res
		end
		object agent = res.value
		
		if $KPODDM.isEmpty(agent, "Execute")
			return $KPODDM.err("Incorrect agent object struct: %1", {params.agentName})
		end
		
		// Notify agents logic
		integer selectedRuleID = undefined
		if $KPODDM.isNotEmpty(params, "agentData") && $KPODDM.isAssoc(params.agentData)
			if $KPODDM.isNotEmpty(params.agentData, "selectedRuleID") && $KPODDM.isInteger(params.agentData.selectedRuleID)
				selectedRuleID = params.agentData.selectedRuleID
			end
			
			if $KPODDM.isNotEmpty(params.agentData, "KPONOTIFICATIONSloging")
				$KPONOTIFICATIONS.loging = !!params.agentData.KPONOTIFICATIONSloging
			end
		end

		return agent.Execute(selectedRuleID)
	end
	
	private function assoc getAllAgents()
		if $KPODDM.isNotEmpty($KPODDM.agents)
			return $KPODDM.ok($KPODDM.agents) 
		end
		
		list agents = $LLAGENT.AgentSubsystem.GetItems()
		if $KPODDM.isEmpty(agents)
			return $KPODDM.err("Agents list is empty, please contact Admin")
		end
		
		$KPODDM.agents = agents
		return $KPODDM.ok($KPODDM.agents)
	end
	
	private function assoc findAgent(string agentName)
		if $KPODDM.isEmpty($KPODDM.agents)
			return $KPODDM.err("Agents list is empty, please contact Admin")
		end
		
		object item
		for item in $KPODDM.agents
			if item.OSName == agentName
				return $KPODDM.ok(item)
			end
		end
		return $KPODDM.err("Can't find agent by name %1", {agentName})
	end
end