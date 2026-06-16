package KPOINTEGRATIONS::LLRequestHandlers::EDS

public Object PrintForm inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fPrototype = {\
					{ "nodeID", IntegerType, "Original node ID", TRUE, Undefined}
					
				}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		dynamic res
		object	prgCtx	= .PrgSession()
		
		res = $KPOINTEGRATIONS.SignUtils.getPrintForm( prgctx, r.nodeID )
		if( !res.ok )
			.fError = res.errMsg
			return undefined
		end
		
		String printFormFilePath = res.data.body
		
		
		
		.fDownloadFile = printFormFilePath
		.fDeleteDownloadFile = TRUE
		//we need set Content-Disposition because downloading wrong file name
		String header = Str.Format( "Content-Disposition: attachment; filename*=utf-8''%1", Web.EscapeForJS( res.srcNodeFileName, Web.JS_ENCODEURICOMPONENT ) ) + Web.CRLF
		Web.Write( ctxOut, header )
		
		return undefined
	end
end