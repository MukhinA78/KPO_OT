package KPOPOSTPREAWARD::AdminLLRequestHandler::Settings

public object runRemoveDelegationAgent inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		
		assoc res = $KPOPOSTPREAWARD.Utils.runRemoveDelecrationAgent( prgCtx )
		if( !res.ok )
			return .err( ctxOut, "RH::runRemoveDelegationAgent[ runRemoveDelegationAgent ] Error: " + res.errMsg )
		end
		return .ok( ctxOut )
	end
end
