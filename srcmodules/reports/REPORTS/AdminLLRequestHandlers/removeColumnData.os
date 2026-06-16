package REPORTS::AdminLLRequestHandlers

public object removeColumnData inherits WEBLL::LLRequestHandler
	
	override 	Boolean fEnabled = True
	override	String	fFuncPrefix = 'admin'
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Assoc		response = Assoc.CreateAssoc();
		
		if IsFeature(request, "Id")
			response = $REPORTS.ReportsUtils.removeColumnData( prgCtx, Str.StringToInteger( request.Id ) )
		else
			response.ok = False;
			response.errMsg = "There is no parameter 'Id' in Request"
		end
		
		Dynamic js = Web.ToJSON(response)
		Web.Write(ctxOut, $WebLL.JSONUtils.GetJSONHeader(.fExtraHeaders));
		Web.Write(ctxOut, js);
		
		if (Type(ctxOut) == Socket.SocketType)
			
			Socket.Close(ctxOut)
			.fSocketClosed = true;
		end
		return response
	end
end