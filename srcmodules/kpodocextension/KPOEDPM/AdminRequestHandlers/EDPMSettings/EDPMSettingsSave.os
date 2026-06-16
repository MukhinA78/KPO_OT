package KPOEDPM::AdminRequestHandlers::EDPMSettings

public Object EDPMSettingsSave inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler

	override	Boolean	fEnabled = TRUE
				Dynamic	fSettings

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		List	excParams = {"func", "secureRequestToken", "nexturl", "FormSettings_save_btn"}
		Dynamic	param
		Assoc	data = Assoc.CreateAssoc()
		Dynamic	result
		Object	prgCtx	 = .PrgSession()
		
		for param in request.LLPARAMS_LIST
			if !( param[1] in excParams )
				data.(param[1]) = param[2]
			end
		end
		
		.fSettings = data
		result = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'DPGSettings', data )
		
		if isError(result)
			.fError = Error.ErrorToString( result )
		end
		
		.fLocation = request.HTTP_REFERER
		
		return Undefined

	end

end
