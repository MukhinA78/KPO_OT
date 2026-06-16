package SSCOMMON::AdminRequestHandlers

public object getNodeSubType inherits SSCOMMON::SSCommonAdminLLRequestHandler
	
	override	List	fPrototype = {
		{ 'id', IntegerType, 'Node ID', false }
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Object		dapiCtx	= prgCtx.DSession()
		String		resultStr
		Assoc		result = Assoc{"ok": true, "errMsg":""}
		
		dynamic node = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, r.id )
		
		if( isUnDefined( node ) && isError( node ) )
			result = Assoc{"ok" : false, "errMsg" : "Getting node error." }
		else
			result = Assoc{"ok" : true, "errMsg" : "", "value" : node.pSUBTYPE }
		end
		resultStr = $SSCOMMON.Utils.toJSON( result )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end