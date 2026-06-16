package KPODDM::EventScripts

public Object PerformerEventScript inherits KPODDM::EventScripts::PerformerEventScriptBase
	override boolean fEnabled = true
	public String fSetEISuser = 'KPO DDM: Set EIS performer.'
	public String fAdditionalParams
	
	// TODO - not in use
	public function integer SetEISuser(object prgCtx, WAPIWork work, integer workID, integer subWorkID, integer taskID, integer returnSubWorkID, integer returnTaskID, integer performerID = undefined)
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, "select top 1 InitKUAFID from dbo.KPO_DDM_WFData where WFID = :workID", false, {workID})
		if !res.ok
			$kpoddm.Logger.logError("[%ES%] execSQL workID '%WFID%', error: %MSG%", assoc{"ES": .fSetEISuser, "WFID": workID, "MSG": res.errMsg})
			return undefined
		end
		if $KPODDM.isEmpty(res.value)
			string msg = "InitKUAFID from KPO_DDM_WFData is empty"
			$kpoddm.Logger.logError("[%ES%] execSQL workID '%WFID%', error: %MSG%", assoc{"ES": .fSetEISuser, "WFID": workID, "MSG": msg})
			return undefined			
		end
		
		return res.value[1].InitKUAFID
	end

	
end
