package PAWDATTRIBUTES::AdminLLRequestHandler::Related

public object relatedattrsettingssave inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler

	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		Integer		resCapi
		Assoc		settings =  Assoc.CreateAssoc()	
		Boolean		ok = TRUE
		
		if IsFeature( request, 'classCOR' )
			
			settings.classCOR = Str.StringToInteger( request.classCOR )
			
			if IsError( settings.classCOR ) || !IsDefined( settings.classCOR )
			
				ok = FALSE
				.fError = 'Erorr getting classification for COR folder activity'
			end 
		else
		
			ok = FALSE
			.fError = 'Erorr getting classification for COR folder activity'
		end
		
		if IsFeature( request, 'CORContractAttr' )
			
			settings.CORContractAttr = request.CORContractAttr
			
			if !IsDefined( settings.CORContractAttr )
			
				ok = FALSE
				.fError = 'Erorr getting attribute for CORContractAttr'
			end 
		else
			
			ok = FALSE
			.fError = 'Erorr getting attribute for CORContractAttr'
		end
		
		if IsFeature( request, 'CONContractAttr' )
			
			settings.CONContractAttr = request.CONContractAttr
			
			if !IsDefined( settings.CONContractAttr )
				
				ok = FALSE
				.fError = 'Erorr getting attribute for CONContractAttr'
			end 
		else
			
			ok = FALSE
			.fError = 'Erorr getting attribute for CONContractAttr'
		end
		
		if IsFeature( request, 'CONValidityStart' )
			
			settings.CONValidityStart = request.CONValidityStart
			
			if !IsDefined( settings.CONValidityStart )
				
				ok = FALSE
				.fError = 'Erorr getting attribute for CONValidityStart'
			end 
		else
			
			ok = FALSE
			.fError = 'Erorr getting attribute for CONValidityStart'
		end
		
		if IsFeature( request, 'CONValidityEnd' )
			
			settings.CONValidityEnd = request.CONValidityEnd
			
			if !IsDefined( settings.CONValidityEnd )
				
				ok = FALSE
				.fError = 'Erorr getting attribute for CONValidityEnd'
			end 
		else
			
			ok = FALSE
			.fError = 'Erorr getting attribute for CONValidityEnd'
		end
		
		if ( ok == TRUE )
			
			resCapi = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDCLASSCORSETTINGS', settings )
			if ( resCapi <> 0 )
			
				ok = FALSE
				.fError = 'Erorr saving settings'
			end
		end
		
		.fLocation = request.HTTP_REFERER
		
		return Undefined
	end
end
