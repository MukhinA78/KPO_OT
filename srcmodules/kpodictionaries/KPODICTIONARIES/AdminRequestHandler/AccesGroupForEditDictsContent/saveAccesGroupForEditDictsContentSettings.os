package KPODICTIONARIES::AdminRequestHandler::AccesGroupForEditDictsContent

public object saveAccesGroupForEditDictsContentSettings inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(Dynamic	ctxIn, Dynamic	ctxOut, Record	r)
		
		Object	prgCtx	= .PrgSession()
		Dynamic	data
		Assoc	ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
		
		if (isFeature(r, 'data'))
			
			data = Web.FromJSON(r.data)
			if (IsDefined(data) && IsNotError(data))
				
				CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'PMEDOCSDICTIONARYS', 'AccesGroupForEditDictsContentSettings', data)
				ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
			else
				
				ret = Assoc{'ok':false, 'data':'', 'errMsg':"Incorrect saved data"}
			end
		else
			
			ret = Assoc{'ok':false, 'data':'', 'errMsg':"Request not containing parameter data"}
		end
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end