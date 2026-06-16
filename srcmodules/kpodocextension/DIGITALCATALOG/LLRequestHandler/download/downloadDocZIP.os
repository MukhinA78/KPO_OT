package DIGITALCATALOG::LLRequestHandler::Download

public Object downloadDocZIP inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		dynamic		cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		assoc res = $DIGITALCATALOG.DCUtils.getDocumentZIPID( prgCtx, r.nodeID, cs )
		//
		if( res.ok )
			return .ok( ctxOut, res.data )
		else
			return .err( ctxOut, "RH::downloadDocZIP[ getDocumentZIPID ] Error: " + res.errMsg )
		end
	end
end
