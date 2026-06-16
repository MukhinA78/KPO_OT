package KPOINTEGRATIONS::AdminLLRequestHandler::JOC

public object JOCMultiReportSetupUpdate inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )

		Object		prgCtx		 = .PrgSession()
		Dynamic configData = Str.StringToValue(request.configData)
		
		if Type(configData) != Assoc.AssocType
			.fError = "Cannot parse input data"
		end
		
		Dynamic res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'JOCMultiReport', configData)
		
		if IsError(res)
			.fError = Str.String(res)
		end
		
		.fLocation = request.nextURL
		return Undefined

	end


end

