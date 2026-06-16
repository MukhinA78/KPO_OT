package KPODDM::RestAPI::Reports

public Object GetCurrentDDMs inherits KPODDM::RestAPI::Reports::RestAPIBaseReports
	override string fAction = 'GetCurrentDDMs'
	
	override function assoc _execute()
		return $KPODDM.ReportUtils.GetCurrentDDMs(.fPrgCtx, .params.pagination)
	end
end
