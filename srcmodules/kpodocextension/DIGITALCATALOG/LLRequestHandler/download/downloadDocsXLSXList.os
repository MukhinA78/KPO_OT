package DIGITALCATALOG::LLRequestHandler::Download

public Object downloadDocsXLSXList inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		dynamic		cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if( !isFeature( cs, "DocumentListTemplateID" ) )
			
			return .err( ctxOut,  "RH::downloadDocsXLSXList[ getCommonSettings ] Error: " + "Incorrect settings. Field 'Document ListTemplate' not filled." )
		end
		assoc res = $DIGITALCATALOG.DCUtils.getDocumentListID( prgCtx, r.nodeID, cs )
		//
		if( res.ok )
			return .ok( ctxOut, res.data )
		else
			return .err( ctxOut, "RH::downloadDocsXLSXList[ getDocumentListID ] Error: " + res.errMsg )
		end
	end
end
