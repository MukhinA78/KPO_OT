package DIGITALCATALOG::AdminRequestHandlers

public object CreatePrImmediately inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		assoc res = $DIGITALCATALOG.DCUtils.addProjectToQueue( prgCtx, r.nodeID )
		if( res.ok )
			return .ok( ctxOut )
		else
			return .err( ctxOut, "RH::CreatePrImmediately[ addProjectToQueue ] Error: " + res.errMsg )
		end
	end
end
