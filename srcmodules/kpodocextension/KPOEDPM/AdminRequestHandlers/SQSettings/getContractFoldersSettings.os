package KPOEDPM::AdminRequestHandlers::SQSettings

public object getContractFoldersSettings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler
	
	override	Boolean		fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'ContractFoldersSettings' )
		if( isNotError( res ) )
			
			return .ok( ctxOut, res )
		else
			return .err( ctxOut, "RH::getCommonSettings[ Execute ] Error: " + Error.ErrorToString( res ) )
		end
	end
end
