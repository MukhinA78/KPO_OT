package REPORTS::AdminLLRequestHandlers

public Object saveImgFile inherits WEBLL::LLRequestHandler
	
	override	String	fFuncPrefix = 'admin'
	override	Boolean	fEnabled = True
	
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Assoc	response
		Dynamic result
		Dynamic filePath
		
		response.ok = TRUE
		response.errMsg = ''
		
		if IsFeature( request, "filePath" )
			
			filePath = request.filePath
			result = CAPI.IniPut( .fprgCtx.fDbConnect.fLogin, 'reports', 'LogoFile', filePath )
			
			if IsError( result )
				
				response.ok = FALSE
				response.errMsg = "Error saving settings to the database."
			end
			
			Dynamic js = Web.ToJSON( response )
			Web.Write( ctxOut, $WebLL.JSONUtils.GetJSONHeader( .fExtraHeaders ) )
			Web.Write( ctxOut, js );
			
			if ( Type( ctxOut ) == Socket.SocketType )
				
				Socket.Close( ctxOut )
				.fSocketClosed = true
			end
		else
			
			response.ok = FALSE
			response.errMsg = "No filePath"
		end
		
		return response
	end
end