package REPORTS::ReportsLLRequstHandlers

public object getReportsList inherits WEBLL::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'reports'
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Assoc		response = Assoc.CreateAssoc();
		Assoc		status, report
		Record 		r
		List		reportsList
		RecArray	reports
		
		response.ok = True
		status = $REPORTS.ReportsUtils.getReports(prgCtx, request.groupOfReports )
		
		if status.ok
		
			reports = status.data
			
			reportsList = {}
			
			for r in reports
				report = Assoc.CreateAssoc()
				report.Id = r.Id
				report.Title = r.Title
				if r.AccessAll == 1 
					reportsList = List.SetAdd(reportsList, report)
				else
					status = $REPORTS.ReportsUtils.reportIsAvailable(prgCtx, r.Id)
					if status.ok
						if status.available
							reportsList = List.SetAdd(reportsList, report)
						end
					else
						response = status
					end 
				end	
			end
			
		else
			
			response = status
		
		end
		
		if response.ok
			response.reportsList = reportsList
		end
			
		Dynamic js = Web.ToJSON(response)
		Web.Write(ctxOut, $WebLL.JSONUtils.GetJSONHeader(.fExtraHeaders))
		Web.Write(ctxOut, js)
		
		if (Type(ctxOut) == Socket.SocketType)
		
			Socket.Close(ctxOut)
			.fSocketClosed = true
		end
		return response
	end
end