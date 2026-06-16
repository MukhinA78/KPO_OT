package DIGITALCATALOG::LLRequestHandler::Delete

public Object deleteFile inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		
		dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, r.nodeID )
		if( isError( node ) )
			
			return .err( ctxOut, "RH::deleteFileDelete[ GetNodeByID ] Error: " + Error.ErrorToString( node ) )
		end
		
		dynamic status = DAPI.DeleteNode( node )
		if( isError( status ) )
			
			return .err( ctxOut, "RH::deleteFileDelete[ DeleteNode ] Error: " + Error.ErrorToString( status ) )
		end
		
		return .ok( ctxOut )
	end
end
