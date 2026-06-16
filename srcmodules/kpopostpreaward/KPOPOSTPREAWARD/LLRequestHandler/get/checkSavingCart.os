package KPOPOSTPREAWARD::LLRequestHandler::get

public Object checkSavingCart inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype = \
			{\
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		string		sqlStr = "select * from KPO_PPA_ScoresData where NodeID=%1"
		sqlStr = Str.Format( sqlStr, r.nodeID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return .err( ctxOut, res.errMsg )
		end
		if( length( res.data ) <= 11 )
			return .ok( ctxOut, false )
		end
		sqlStr += sqlStr + " and Value is not null"
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return .err( ctxOut, res.errMsg )
		end
		if( length( res.data ) <= 0 )
			return .ok( ctxOut, false )
		end
		return .ok( ctxOut, true )
	end
end
