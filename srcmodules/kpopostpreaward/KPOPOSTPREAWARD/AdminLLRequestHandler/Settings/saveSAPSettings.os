package KPOPOSTPREAWARD::AdminLLRequestHandler::Settings

public object saveSAPSettings inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean		fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		if(	dataForSave )
			
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOPOSTPREAWARD', 'SAPSettings', dataForSave )
			return .ok( ctxOut )
		else
			return .err( ctxOut, 'Incorrect data saving.' )
		end
	end
end
