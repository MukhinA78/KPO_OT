package KPODDM::RequestHandlers

public object RunNotificationsAgents inherits KPODDM::RequestHandlers::RequestHandlerJSONBase
	override boolean fEnabled = true
	override boolean serviceRH = true
	override string fDescription = "Runs notifications agents 'writeToQueue' and 'sendFromQueue'"
	
	override function assoc _Execute()
		integer selectedRuleID = .params.selectedRuleID
		
		if $KPODDM.isNotEmpty(.params, "KPONOTIFICATIONSloging")
			$KPONOTIFICATIONS.loging = !!.params.KPONOTIFICATIONSloging
		end
		
		assoc res = .getQueueMaxID(.fPrgCtx)
		if !res.ok
			return res
		end
		integer beforeMaxID = res.value
		
		res = .runAgent("writeToQueue", selectedRuleID)
		if !res.ok
			return res
		end
		assoc writeToQueueRes = res
		
		res = .getNewQueueIDs(.fPrgCtx, beforeMaxID, selectedRuleID)
		if !res.ok
			return res
		end
		list newQueueIDs = res.value
		
		res = .prepareQueueRecordsToSend(.fPrgCtx, newQueueIDs)
		if !res.ok
			return res
		end
		
		res = .runAgent("sendFromQueue", selectedRuleID)
		if !res.ok
			return res
		end
		assoc sendFromQueueRes = res
		
		return $KPODDM.ok(assoc{
			"selectedRuleID": selectedRuleID,
			"beforeMaxID": beforeMaxID,
			"newQueueIDs": newQueueIDs,
			"writeToQueueResult": writeToQueueRes,
			"sendFromQueueResult": sendFromQueueRes
		})
	end
	
	override function void _defineParams()
		.addParam('selectedRuleID', IntegerType, true)
		.addParam('KPONOTIFICATIONSloging', BooleanType, false)
	end
	
	private function assoc runAgent(string agentName, integer selectedRuleID)
		assoc res = .getAllAgents()
		if !res.ok
			return res
		end
		
		res = .findAgent(agentName)
		if !res.ok
			return res
		end
		
		object agent = res.value
		
		if $KPODDM.isEmpty(agent, "Execute")
			return $KPODDM.err("Incorrect agent object struct: %1", {agentName})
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
	
	private function assoc getQueueMaxID(object prgCtx)
		string query = 	'select isnull(max(ID), 0) as MaxID ' +
						'from KPONotificationsQueue '
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false)
		if !res.ok
			return $KPODDM.err("Failed to get max ID from KPONotificationsQueue. " + res.errMsg)
		end
		
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok(0)
		end
		
		return $KPODDM.ok(res.value[1].MaxID)
	end
	
	private function assoc getNewQueueIDs(object prgCtx, integer beforeMaxID, integer selectedRuleID)
		string query = 	'select ID ' +
						'from KPONotificationsQueue ' +
						'where ID > :A1 ' +
							'and RuleID = :A2 ' +
						'order by ID '
		
		list params = {beforeMaxID, selectedRuleID}
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err("Failed to get new records from KPONotificationsQueue. " + res.errMsg)
		end
		
		list ids
		
		dynamic row
		for row in res.value
			if $KPODDM.isNotEmpty(row, "ID")
				ids = {@ids, row.ID}
			end
		end
		
		ids = $KPODDM.cleanList(ids, IntegerType, true, true)
		
		return $KPODDM.ok(ids)
	end
	
	private function assoc prepareQueueRecordsToSend(object prgCtx, list queueIDs)
		queueIDs = $KPODDM.cleanList(queueIDs, IntegerType, true, true)
		
		if $KPODDM.isEmpty(queueIDs)
			return $KPODDM.ok(assoc{
				"updated": false,
				"reason": "No new queue records found"
			})
		end
		
		string query = 	'update KPONotificationsQueue ' +
						'set NextTime = SYSDATETIME() ' +
						'where ID in %1 '
		
		query = Str.Format(query, Str.SQLString(queueIDs))
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false)
		if !res.ok
			return $KPODDM.err("Failed to prepare KPONotificationsQueue records to send. " + res.errMsg)
		end
		
		return $KPODDM.ok(assoc{
			"updated": true,
			"queueIDs": queueIDs
		})
	end
	
	private function void _test(dynamic res = undefined, object prgCtx = $SSCommon.Utils.getAdminPrgCtx())
		.fPrgCtx = prgCtx
		.params = assoc{
			'selectedRuleID': 37,
			'KPONOTIFICATIONSloging': false
		}
		
		res = ._Execute()
		echo(res)
	end
end