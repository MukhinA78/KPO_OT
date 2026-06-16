package KPOEDPM::AdminRequestHandlers::SQSettings

public object SaveCommonSettings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler
	
	override	Boolean		fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		String		resultStr
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		Assoc		result = Assoc{"ok": true, "errMsg":""}
		
		if(	dataForSave )
			dynamic data = Web.FromJSON( r.data )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpoedpm', 'SQClassifications', data )
			result = Assoc{ 'ok':true, 'errMsg' : '' }
		else
			result = Assoc{ 'ok' : false, 'errMsg' : 'Incorrect data saving.' }
		end
		resultStr = $SSCOMMON.Utils.toJSON( result )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
