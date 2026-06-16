package SSCOMMON::LLRequestHandlers

public object getSecureLogoutRequestToken inherits SSCOMMON::SSCommonLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()	
		
		String		outString, headerString = "Pragma: no-cache" + Web.CRLF + \
									"Cache-Control: no-cache" + Web.CRLF + \
									"Content-Type: application/json; charset=utf-8" + ( Web.CRLF + Web.CRLF )
		Assoc result, aResult = $WebLL.WebUtils.GetLogoutToken(prgCtx);//$WEBDSP.RequestHandlerUtils.CreateSecureRequestToken( prgCtx, "Action-Logout" )
		if ( aResult.ok )
			result.SecureLogoutRequestToken = aResult.token
			result.OK = true
			result.errMsg= ""
		else	
			result.OK = false;
			result.errMsg= aResult.errMsg;
		end
		
		outString = Web.ToJSON( result )
		Web.Write( ctxOut, headerString + outString + ( Web.CRLF + Web.CRLF ) )
		
		if ( Type( ctxOut ) == Socket.SocketType )
					
			Socket.Close( ctxOut )
			.fSocketClosed = TRUE
		end		
		return Undefined;
	end
end
