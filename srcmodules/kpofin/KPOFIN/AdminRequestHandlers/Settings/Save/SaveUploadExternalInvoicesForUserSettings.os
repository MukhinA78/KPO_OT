package KPOFIN::AdminRequestHandlers::Settings::Save

public Object SaveUploadExternalInvoicesForUserSettings inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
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
			Dynamic checkJson = Web.FromJson(dataForSave.DocTypes)
			if isUndefined(checkJson)
				result = Assoc{ 'ok' : false, 'errMsg' : 'Invalid json object.' }
			else
				CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpofin', 'UploadExternalInvoicesForUserSettings', dataForSave )
				result = Assoc{ 'ok':true, 'errMsg' : '' }
			end
		else
			result = Assoc{ 'ok' : false, 'errMsg' : 'Incorrect data saving.' }
		end
		resultStr = $SSCOMMON.Utils.toJSON( result )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
