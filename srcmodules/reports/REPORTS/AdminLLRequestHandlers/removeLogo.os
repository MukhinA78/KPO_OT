package REPORTS::AdminLLRequestHandlers

public Object removeLogo inherits WEBLL::LLRequestHandler
	
	override	String	fFuncPrefix = 'admin'
	override	Boolean	fEnabled = True
	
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
		Dynamic result
		
		res.ok = TRUE
		res.errMsg = ''
		fLogoFile = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII='
		result = CAPI.IniPut( .fprgCtx.fDbConnect.fLogin, 'reports', 'LogoFile', fLogoFile )
		
		if IsError( result )
			
			res.ok = FALSE
			res.errMsg = "Error saving settings to the database."
		end
		
		res.fLogoFile = fLogoFile
		
		Web.Write( ctxOut, $WEBLL.JSONUtils.GetJSONHeader( .fExtraHeaders ) );
		Web.Write( ctxOut, $WebLL.JSONUtils.ToJSON( res ) );
		
		if ( Type( ctxOut ) == Socket.SocketType )
			
			Socket.Close( ctxOut )
			.fSocketClosed = true
		end
		
		return Undefined
	end
end