package KPOPOSTPREAWARD::AdminLLRequestHandler::Settings

public object saveRemoveDelegationAgentSettings inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'KPORemoveDelegationAgentSettings', Web.FromJSON( r.data ) )
			return .ok( ctxOut)
		else
			return .err( ctxOut, "RH::KPORemoveDelegationAgentSettings[ IniPut ] Error: " + "Incorrect saved data" )
		end
	end
end
