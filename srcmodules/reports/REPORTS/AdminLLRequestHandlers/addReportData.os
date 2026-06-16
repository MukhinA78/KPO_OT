package REPORTS::AdminLLRequestHandlers

public object addReportData inherits WEBLL::LLRequestHandler
	
	override 	Boolean fEnabled = True
	override	String	fFuncPrefix = 'admin'
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Assoc		response = Assoc.CreateAssoc();
		Assoc		reportData
		
		if (IsFeature(request, "reportData"))
			reportData = Web.FromJSON(request.reportData)
			response = $REPORTS.ReportsUtils.addReports(prgCtx, reportData)
		else
			response.ok = False;
			response.errMsg = "Could not retrieve 'reportData' param in Request"
		end
	
		Dynamic js = Web.ToJSON(response)
		Web.Write(ctxOut, $WebLL.JSONUtils.GetJSONHeader(.fExtraHeaders));
		Web.Write(ctxOut, js);
		
		if (Type(ctxOut) == Socket.SocketType)
			
			Socket.Close(ctxOut)
			.fSocketClosed = true
		end
		return response
	end
end
