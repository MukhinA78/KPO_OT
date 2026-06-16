package DIGITALCATALOG::LLRequestHandler::Generate

public Object generateDocsZIP inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		dynamic		cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if( !isFeature( cs, "DocumentListTemplateID" ) )
			return .err( ctxOut,  "RH::generateDocsZIP[ getCommonSettings ] Error: " + "Incorrect settings. Field 'Document ListTemplate' not filled." )
		end
		assoc res = $DIGITALCATALOG.ZIPUtils.createZip( prgCtx,  r.nodeID, '\\Documents List' )
		//
		if( res.ok )
			return .ok( ctxOut )
		else
			return .err( ctxOut, "RH::generateDocsZIP[ createZip ] Error: " + res.errMsg )
		end
	end
end
