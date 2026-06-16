package CATEGORYEDITOR::AdminRequestHandlers::Settings

public Object saveCommonSettings inherits CATEGORYEDITOR::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'CATEGORYEDITOR', 'CommonSettings', dataForSave )
			return .ok( ctxOut)
		else
			return .err( ctxOut, "RH::saveCommonSettings[ IniPut ] Error: " + 'Incorrect data saving.' )
		end
	end
end
