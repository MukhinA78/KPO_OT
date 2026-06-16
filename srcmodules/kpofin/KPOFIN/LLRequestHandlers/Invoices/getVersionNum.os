package KPOFIN::LLRequestHandlers::Invoices

public object getVersionNum inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "nodeID", IntegerType, "nodeID", false }
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		Object	prgCtx = .PrgSession()
		
		dapinode node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.nodeID )
		if( isUndefined( node ) || isError( node ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg" : str.format( "Error geting node by ID = ", r.nodeID ) } ) )
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok":true,"versionNum": node.pVersionNum } ) )
	end
	
end
