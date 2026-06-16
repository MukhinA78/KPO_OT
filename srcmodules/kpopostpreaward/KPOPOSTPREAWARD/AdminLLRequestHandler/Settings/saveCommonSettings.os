package KPOPOSTPREAWARD::AdminLLRequestHandler::Settings

public object saveCommonSettings inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean		fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'CommonSettings', Web.FromJSON( r.data ) )
			return .ok( ctxOut )
		else
			return .err( ctxOut, 'Incorrect data saving.' )
		end
	end
end
