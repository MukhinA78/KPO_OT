package KPOHR::AdminRequestHandlers::Settings::Save

public object SaveCreatePositionFolderAgentSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		String		resultStr
		
		Assoc		result = assoc{ "ok":true, "errMsg":"" }, settings, data = Web.FromJSON( r.data )
		
		settings.RootFolder 	=  ( type( data.rootFolder_ID ) == IntegerType ) ? data.rootFolder_ID : Str.StringToInteger( data.rootFolder_ID )
		settings.TemplateFolder 	= ( type( data.templateFolder_ID ) == IntegerType ) ? data.templateFolder_ID : Str.StringToInteger( data.templateFolder_ID )
		 
		dynamic res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpohr', 'CreatePositionFoldersAgent', settings )
		
		if IsUndefined( res ) or IsError( res )
			result = assoc{ "ok":false, "errMsg":"Settings not saved" }
		end	
		resultStr = $SSCOMMON.Utils.toJSON( result )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
