package KPOCORRESPONDENCE::AdminRequestHandlers

public object CorrSetupUpdate inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE AdminRequestHandler'#

override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Assoc		retVal
		Dynamic		res
		Assoc		settings
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()	
		retVal.ok = true
		retVal.errMsg = undefined
		
		.fPrgCtx = prgCtx
		
		settings.categoryID				= Str.StringToInteger(request.categoryID)
		settings.profileTypeAttrID		= Str.StringToInteger(request.profileTypeAttrID)
		settings.ATSProcessAttrID		= Str.StringToInteger(request.ATSProcessAttrID)
		settings.attNumID				= Str.StringToInteger(request.attNumID)
		settings.ATSHost				= request.ATSHost
		settings.AttrsForCopy 			= Str.StringToValue(request.AttrsForCopy)
		settings.ATSDocumentChanged		= request.ATSDocumentChanged
		settings.ATSServiceUserLogin	= request.ATSServiceUserLogin
		settings.ATSServiceUserPass		= request.ATSServiceUserPass
		settings.ATSExtendedLogging		= Str.StringToValue(request.ATSExtendedLogging)
		settings.rootfolder_ID 			= Str.StringToInteger(request.rootfolder_ID)
		settings.rootfolder_Path 		= request.rootfolder_Path
		
		res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings', settings )
		
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Settings not saved"
		end
		
		.fLocation = request.nextURL
		
		return Undefined
	end
end
