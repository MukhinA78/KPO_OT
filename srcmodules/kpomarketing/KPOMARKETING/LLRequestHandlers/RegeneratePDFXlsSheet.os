package KPOMARKETING::LLRequestHandlers

public Object RegeneratePDFXlsSheet inherits WEBLL::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'kpomarketing'
	
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Object		wSession = prgCtx.WSession()
		Assoc 		retVal
		
		Integer 	workId = Str.StringToInteger(request.workID)
		Integer 	subWorkID = Str.StringToInteger(request.subWorkID)
		Integer 	taskID = Str.StringToInteger(request.taskID)
		WAPIWORK 	work = wSession.AllocWork()
		
		if !IsDefined(work)
			retVal.ok = False
			retVal.errMsg = Str.Format([KPOMARKETING.CantLoadWAPIWORK], workID)
	 	end	 
		WAPI.AccessWork(work, workID, workID)
		
		retVal = $KPOMARKETING.WorkUtils.TagServiceGeneratePDFXlsSheetBySpire( prgCtx, workID, subWorkID, taskID, work )
		//$KPOMARKETING.WorkUtils.TagServiceGeneratePDFXlsAttachBySpire( prgCtx, workID, subWorkID, taskID, work )
		
		if ( retVal.ok )
			retVal.message = [KPOMARKETING.PDFRegenerateSuccess]
		end
		
		WAPI.FreeWork( work )
		
		Dynamic		js = Web.ToJSON(retVal)
		Web.Write(ctxOut, $WebLL.JSONUtils.GetJSONHeader(.fExtraHeaders));
		Web.Write(ctxOut, js);
		
		if (Type(ctxOut) == Socket.SocketType)
			
			Socket.Close(ctxOut)
			.fSocketClosed = true
		end
		
		return retVal
	end
end