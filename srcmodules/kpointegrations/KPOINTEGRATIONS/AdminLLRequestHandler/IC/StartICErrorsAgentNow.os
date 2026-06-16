package KPOINTEGRATIONS::AdminLLRequestHandler::IC

public object StartICErrorsAgentNow inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret
		Assoc settings = $KPOINTEGRATIONS.ICUtils.getICSettings( prgCtx )
		if !settings.ok || !settings.main.IsActive
			return $SSCOMMON.Utils.sendJSON(
				ctxOut, this,
				Web.ToJSON( assoc{ "ok" : false, "errMsg" : "Functionality is disabled." } ) 
			)
		end
		ret = $KPOINTEGRATIONS.ICUtils.runICErrorsAgentNow( prgCtx )
		String		resultStr = $SSCOMMON.Utils.toJSON( ret )
		return		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
