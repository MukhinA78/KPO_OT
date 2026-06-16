package DIGITALCATALOG::AdminRequestHandlers

public object saveMDRCreationAgentSettings inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'KPODigitalCatalogMDRCreationAgentSettings', Web.FromJSON( r.data ) )
			return .ok( ctxOut)
		else
			return .err( ctxOut, "RH::saveMDRCreationAgentSettings[ IniPut ] Error: " + "Incorrect saved data" )
		end
	end
end
