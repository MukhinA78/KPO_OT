package KPOPOSTPREAWARD::LLRequestHandler::get

public Object checkExistFilesInFolder inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype = \
			{\
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		object		dapiCtx = prgCtx.DSession()
		dynamic		node = DAPI.GetNodeById( dapiCtx.fSession, DAPI.BY_DATAID, math.abs( r.nodeID ) )
		string		sqlStr
		if( isError( node ) )
			sqlStr = "select  -1 [DataID] where 1 = 2"
		else
		
			if( node.pSubType == 0 )
				sqlStr = "select DataID from DTree where ParentID=%1"
			else
				sqlStr = "select DataID from DTree where DataID=%1"
			end
		end
		sqlStr = Str.Format( sqlStr, r.nodeID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			return .err( ctxOut, res.errMsg )
		end
		
		return .ok( ctxOut, res.data )
	end
end
