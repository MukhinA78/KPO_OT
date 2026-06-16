package KPOINTEGRATIONS::AdminLLRequestHandler::pawdlinks

public object SettingsSave inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = true
	override	String	fFuncPrefix = 'pawdlinksadmin'
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		Integer		classMain, classForDoc, resCapi, classPreAward
		Assoc		settings	
		Boolean		ok = TRUE
		
		if IsFeature( request, 'classMain' )
			
			classMain = Str.StringToInteger( request.classMain )
			
			if IsError( classMain ) || !IsDefined( classMain )
			
				ok = FALSE
				.fError = [PAWDLINKS.ErorrGettingClassificationForMainFolderActivity]
			end 
		else
			
			ok = FALSE
			.fError = [PAWDLINKS.ErorrGettingClassificationForMainFolderActivity]
		end
		
		if ( ok == TRUE )
			
			if IsFeature( request, 'classForDoc' )
				
				classForDoc = Str.StringToInteger( request.classForDoc )
				
				if isError( classForDoc ) || !isDefined( classForDoc )
				
					ok = FALSE
					.fError = [PAWDLINKS.ErorrGettingClassificationForDocument]
				else
				
					if ( classMain == classForDoc )
					
						ok = FALSE
						.fError = [PAWDLINKS.MainFolderActivityClassificationConnotBeTheSameAsClassificationForDocumet]
					end
				end 
			else
			
				ok = FALSE
				.fError = [PAWDLINKS.ErorrGettingClassificationForDocument]
			end
		end
		
		if ( ok == TRUE )
			
			if IsFeature( request, 'classPreAward' )
				
				classPreAward = Str.StringToInteger( request.classPreAward )
				
				if isError( classPreAward ) || !isDefined( classPreAward )
				
					ok = FALSE
					.fError = [PAWDLINKS.ErorrGettingClassificationForPreAwardDocument]
				end 
			else
			
				ok = FALSE
				.fError = [PAWDLINKS.ErorrGettingClassificationForPreAwardDocument]
			end
		end
		
		if ( ok == TRUE )
			
			settings.classMain = classMain
			settings.classForDoc = classForDoc
			settings.classPreAward = classPreAward
			
			resCapi = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDLINKS', 'PAWDLINKSSETTINGS', settings )
			
			if ( resCapi <> 0 )
				
				ok = FALSE
				.fError = [PAWDLINKS.ErorrSavingSettings]
			end
		end
		
		.fLocation = request.HTTP_REFERER
		
		return Undefined
	end
end
