package DIGITALCATALOG::LLRequestHandler::Generate

public Object runWTM inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{ \
				{ "nodeID", IntegerType, "nodeID", false }, \
				{ "compaundID", IntegerType, "compaundID", false } \
			}
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		dynamic		cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if( !isFeature( cs, "DocumentListTemplateID" ) )
			return .err( ctxOut, "RH::runWTM[ getCommonSettings ] Error: " + "Incorrect settings. Field 'Document ListTemplate' not filled." )
		end
		
		assoc res = $DIGITALCATALOG.DCUtils.generateWTMDocument( prgCtx, r.nodeID, r.nodeID, r.compaundID )
		//
		if( res.ok )
			return .ok( ctxOut )
		else
			return .err( ctxOut, "RH::runWTM[ generateWTMDocument ] Error: " + res.errMsg )
		end
	end
end
