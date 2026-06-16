package KPOINTEGRATIONS::AdminLLRequestHandler::pawdlinks

public object SettingsGet inherits  KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = true
				Dynamic	settings
				Dynamic classList
	override	Dynamic	fHTMLFile = 'pawdlinks/settings.html'
	override	String	fFuncPrefix = 'pawdlinksadmin'
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Object		prgCtx	= .PrgSession()
			Boolean		ok = TRUE
			
			.settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDLINKS', 'PAWDLINKSSETTINGS' )
			
			if IsError( .settings )
				
				ok = FALSE
				.fError = [PAWDLINKS.CannotGetSettings]
			end	
			
			if ( ok == TRUE )
				
				//.classList = $Classification.ClassificationUtils.GetClassificationNodes( prgCtx )
				
				.classList = $SSCommon.Utils.getClassificationsList( prgCtx )
				
				if !( .classList.ok )
					
					.fError = [PAWDLINKS.CannotGetClassificationList]
				end
			end
			
			return Undefined
		end

end
