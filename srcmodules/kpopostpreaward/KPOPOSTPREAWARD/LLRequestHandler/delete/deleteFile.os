package KPOPOSTPREAWARD::LLRequestHandler::delete

public Object deleteFile inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "parentID", IntegerType, "parentID", false },
				{ "nodeID", IntegerType, "nodeID", false },
				{ "scoreId", IntegerType, "scoreId", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, r.nodeID )
		if( isError( node ) )
			.updateRec( prgCtx, r.parentID, r.scoreId )
			return .err( ctxOut, "Get deleting node error: " + Error.ErrorToString( node ) )
		end
		dynamic status = DAPI.DeleteNode( node )
		if( isError( status ) )
			return .err( ctxOut, "Delete node error: " + Error.ErrorToString( status ) )
		else
			.updateRec( prgCtx, r.parentID, r.scoreId )
		end
		return .ok( ctxOut )
	end
	
	function void updateRec( object prgCtx,  integer nodeID, integer scoreId )
		
		string sqlStr = "update [KPO_PPA_ScoresData] set [AttachID] = NULL where NodeID = %1 and ItemID = %2"
		sqlStr = str.format( sqlStr, nodeID, scoreId )
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
	end
end
