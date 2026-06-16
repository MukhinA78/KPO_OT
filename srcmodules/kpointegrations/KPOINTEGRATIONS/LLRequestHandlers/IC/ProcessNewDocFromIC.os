package KPOINTEGRATIONS::LLRequestHandlers::IC

public object ProcessNewDocFromIC inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		dapinode node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, Str.StringToInteger(request.nodeID) )
		if( isError( node ) )
			.fError = Str.Format("Can't get node ID = %1 : %2", request.nodeID, Str.String(node))
			return Undefined
		end
		
		Assoc res = $KPOINTEGRATIONS.ICUtils.ProcessNewDocFromIC(prgCtx, node, "update")
		
		if !res.ok
			.fError = res.errMsg
			return Undefined
		end
		
		.fLocation = request.nexturl	
		return Undefined
	end
end
