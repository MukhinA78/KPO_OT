package KPODDM::RestAPI::Reports

public Object GetDisciplineCompletionChart inherits KPODDM::RestAPI::Reports::RestAPIBaseReports
	override string fAction = 'GetDisciplineCompletionChart'
	
	override function assoc _execute()
		return $KPODDM.ReportUtils.GetDisciplineCompletionChart(.fPrgCtx, .params.pagination, .params.filters)
	end
end
