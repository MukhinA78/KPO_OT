package DIGITALCATALOG::LLRequestHandler::Generate

public Object generateDocsXLSXList inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		dynamic		cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if( !isFeature( cs, "DocumentListTemplateID" ) )
			return .err( ctxOut, "RH::generateDocsXLSXList[ getCommonSettings ] Error: " + "Incorrect settings. Field 'Document ListTemplate' not filled." )
		end
		assoc res = $DIGITALCATALOG.DCUtils.generateDocsXLSXList( prgCtx, r.nodeID, cs.DocumentListTemplateID, cs )
		//
		if( res.ok )
			return .ok( ctxOut )
		else
			return .err( ctxOut, "RH::generateDocsXLSXList[ generateDocsXLSXList ] Error: " + res.errMsg )
		end
	end
end
