package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object setConsolidateMark inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Assoc ret
		
		ret.ok = true 
		
		if !IsFeature(request, 'taskId') || !IsFeature(request, 'docName')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end
		
		if ret.ok
			ret = $KPOTRANSMITTALEXTENSION.Utils.setConsolidateMark(Str.StringToInteger(request.taskId), request.docName, request.prgCtx.fUserID)
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end