package KPODOCEXTENSION::LLRequestHandler

public object BulkUploadSettings inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fHTMLFile = 'BulkUploadSettings.html'
	
	Integer		fSetCount
	String		fTimeFrom
	String		fTimeTo
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Object		fdbConnection = prgCtx.fDBConnect
		CAPILOGIN	login = fdbConnection.fLogin
		
		if isFeature(request, 'action') and (request.action == 'save')
			
			//save params
			CAPI.IniPut(login, 'BulkUpload', 'setCount', request.setCount)
			CAPI.IniPut(login, 'BulkUpload', 'timeFrom', request.timeFrom)
			CAPI.IniPut(login, 'BulkUpload', 'timeTo', request.timeTo)
			
			.fLocation = request.SCRIPT_NAME + '?func=kpodocex.BulkUploadSettings'
			
		end
		
		//load params
		.fSetCount = CAPI.IniGet(login, 'BulkUpload', 'setCount')
		.fTimeFrom = CAPI.IniGet(login, 'BulkUpload', 'timeFrom')
		.fTimeTo = CAPI.IniGet(login, 'BulkUpload', 'timeTo')
		
		return Undefined
	end
	
end
