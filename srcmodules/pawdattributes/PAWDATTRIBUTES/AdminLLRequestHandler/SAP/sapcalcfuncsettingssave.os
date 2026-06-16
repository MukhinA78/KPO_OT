package PAWDATTRIBUTES::AdminLLRequestHandler::SAP

public object sapcalcfuncsettingssave inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		Integer		resCapi
		Assoc		settings =  Assoc.CreateAssoc()	
		Boolean		ok = TRUE
		
		if IsFeature( request, 'SAPSystemID' )
			
			settings.SAPSystemID = request.SAPSystemID
			
			if !IsDefined( settings.SAPSystemID )
				
				ok = FALSE
				.fError = 'Erorr getting SAPSystem'
			end 
		else
			
			ok = FALSE
			.fError = 'Erorr getting SAPSystem'
		end
		
		if IsFeature( request, 'RFCName' )
			
			settings.RFCName = request.RFCName
			
			if !IsDefined( settings.RFCName ) || Length(settings.RFCName) == 0
				
				ok = FALSE
				.fError = 'Erorr getting RFC function'
			end 
		else
			
			ok = FALSE
			.fError = 'Erorr getting RFC function'
		end
		
		if ( ok == TRUE )
			
			resCapi = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDSAPFUNCSETTINGS', settings )
			
			if ( resCapi <> 0 )
				
				ok = FALSE
				.fError = 'Erorr saving settings'
			end
		end
		
		.fLocation = request.HTTP_REFERER
		
		return Undefined
	end
end
