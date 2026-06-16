package KPOEDPM::AdminRequestHandlers::SQSettings

public object getCommonSettings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler
	
	override	Boolean		fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpoedpm', 'SQClassifications' )
		if( isNotError( res ) )
			
			return .ok( ctxOut, res )
		else
			return .err( ctxOut, "RH::getCommonSettings[ Execute ] Error: " + Error.ErrorToString( res ) )
		end
	end
end
