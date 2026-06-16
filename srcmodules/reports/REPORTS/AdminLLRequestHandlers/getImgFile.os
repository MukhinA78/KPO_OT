package REPORTS::AdminLLRequestHandlers

public Object getImgFile inherits WEBLL::LLRequestHandler
	
	override	String	fFuncPrefix = 'admin'
	override	Boolean	fEnabled = TRUE
	
	/*
	 * This is the method subclasses implement to provide their functionality.
	 *
	 * @param {Dynamic} ctxIn
	 * @param {Dynamic} ctxOut
	 * @param {Record} request
	 *
	 * @return {Dynamic} Undefined
	 */
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Dynamic fLogoFile = Undefined
		Assoc	res
		
		res.ok = TRUE
		res.errMsg = ''
		fLogoFile = CAPI.IniGet(.fprgCtx.fDbConnect.fLogin, 'reports', 'LogoFile' )
		
		if IsError( fLogoFile ) || IsUnDefined( fLogoFile )
		
			fLogoFile = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII='
		end
		
		res.fLogoFile = fLogoFile
		
		Web.Write( ctxOut, $WEBLL.JSONUtils.GetJSONHeader( .fExtraHeaders ) )
		Web.Write( ctxOut, $WebLL.JSONUtils.ToJSON( res ) )
		
		if ( Type( ctxOut ) == Socket.SocketType )
			
			Socket.Close( ctxOut )
			.fSocketClosed = true
		end
		
		return Undefined
		
	end
end
