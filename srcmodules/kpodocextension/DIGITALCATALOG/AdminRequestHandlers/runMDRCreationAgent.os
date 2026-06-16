package DIGITALCATALOG::AdminRequestHandlers

public object runMDRCreationAgent inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		
		assoc res = $DIGITALCATALOG.Utils.runAgentMDRCreation( prgCtx )
		if( !res.ok )
			return .err( ctxOut, "RH::runMDRCreationAgent[ runAgentMDRCreation ] Error: " + res.errMsg )
		end
		return .ok( ctxOut )
	end
end
