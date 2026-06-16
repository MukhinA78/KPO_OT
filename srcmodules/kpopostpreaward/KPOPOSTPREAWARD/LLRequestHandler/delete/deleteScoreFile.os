package KPOPOSTPREAWARD::LLRequestHandler::delete

public Object deleteScoreFile inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "DataID", IntegerType, "parentID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, r.DataID )
		if( isError( node ) )
			return .err( ctxOut, "Get deleting node error: " + Error.ErrorToString( node ) )
		end
		dynamic status = DAPI.DeleteNode( node )
		if( isError( status ) )
			return .err( ctxOut, "Delete node error: " + Error.ErrorToString( status ) )
		end
		
		return .ok( ctxOut )
	end
end
