package KPOFIN::LLRequestHandlers::Invoices

public object delSignatureForUser inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "userID", IntegerType, "userID", true } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		
		string sqlStr = "delete from [KPO_FIN_Signatures] where [UserID] = %1"
		sqlStr = str.format( sqlStr, r.userID )
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{"ok" : true } ) )
	end
	
end
