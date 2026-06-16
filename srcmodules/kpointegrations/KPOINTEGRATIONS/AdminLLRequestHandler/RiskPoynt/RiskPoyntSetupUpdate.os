package KPOINTEGRATIONS::AdminLLRequestHandler::RiskPoynt

public object RiskPoyntSetupUpdate inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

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
				settings.facilityAttrID 		= Str.StringToInteger(request.facilityAttrID)
				settings.titleAttrID 			= Str.StringToInteger(request.titleAttrID)
				settings.requestAttrID 			= Str.StringToInteger(request.requestAttrID)
				settings.rootfolder_ID 			= Str.StringToInteger(request.rootfolder_ID)
				settings.rootfolder_Path 		= request.rootfolder_Path				

				res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'RiskPoyntSettings', settings )
			
				if IsUndefined( res ) or IsError( res )
					retVal.ok = false
					retVal.errMsg = "Settings  not saved"
				end
								
				.fLocation = request.nextURL
				
				return Undefined
	end	
end
