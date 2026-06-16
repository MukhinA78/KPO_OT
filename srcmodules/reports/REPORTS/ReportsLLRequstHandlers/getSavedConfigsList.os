package REPORTS::ReportsLLRequstHandlers

public object getSavedConfigsList inherits WEBLL::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'reports'
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Assoc		response = Assoc.CreateAssoc();
		Assoc		status
		response.ok = True
		status = $REPORTS.ReportsUtils.getUserGonfigs(prgCtx, prgCtx.fUserID)
		
		if response.ok
			response.data = status.data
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