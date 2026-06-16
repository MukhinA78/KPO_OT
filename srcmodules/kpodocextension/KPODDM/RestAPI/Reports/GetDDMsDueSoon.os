package KPODDM::RestAPI::Reports

public Object GetDDMsDueSoon inherits KPODDM::RestAPI::Reports::RestAPIBaseReports
	override string fAction = 'GetDDMsDueSoon'
	
	override function assoc _execute()
		return $KPODDM.ReportUtils.GetDDMsDueSoon(.fPrgCtx, .params.filters, .params.pagination)
	end
	
	override function assoc _validateParams()
		if $KPODDM.isEmpty(.params, 'filters')
			.params.filters = assoc{}
		end
		if $KPODDM.isEmpty(.params.filters, 'ndays')
			.params.filters.ndays = 0 // default value
		end
		return $KPODDM.ok()
	end
end
