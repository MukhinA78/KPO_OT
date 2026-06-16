package KPOPOSTPREAWARD::LLRequestHandler::get

public Object getReport inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		string strSql = str.format("select DataID from DTree where ParentID=%1 and lower(Name)=N'report.pdf'", r.nodeID )
		strSql = str.format( strSql, r.nodeID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, strSql, true )
		if( res.ok && length( res.data ) > 0 )
			return .ok( ctxOut, res.data )
		end
		return .err( ctxOut, "The report has not yet been generated." )
	end
end