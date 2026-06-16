package KPODICTIONARIES::AdminRequestHandler::DictSetup

public Object UpdateIntegrationSettings inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object	prgCtx	 = .PrgSession()
		String	resultStr
		Dynamic	dataForSave	=	Web.FromJSON(r.data)
		Assoc	result = Assoc{"ok": true, "errMsg":""}
		
		if (dataForSave)
			
			CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'KPODICTIONARIES', 'IntegrationSettings', dataForSave)
			result = Assoc{'ok':true, 'errMsg' : ''}
		else
			
			result = Assoc{'ok' : false, 'errMsg' : 'Incorrect data saving.'}
		end
		
		resultStr = $SSCOMMON.Utils.toJSON(result)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, resultStr)
	end
end
