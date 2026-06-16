package KPODDM::RestAPI::Reports

public Object GetCurrentWorkloadByDiscipline inherits KPODDM::RestAPI::Reports::RestAPIBaseReports
	override string fAction = 'GetCurrentWorkloadByDiscipline'
	
	override function assoc _execute()
		return $KPODDM.ReportUtils.GetCurrentWorkloadByDiscipline(.fPrgCtx, .params.filters, .params.pagination)
	end
end
