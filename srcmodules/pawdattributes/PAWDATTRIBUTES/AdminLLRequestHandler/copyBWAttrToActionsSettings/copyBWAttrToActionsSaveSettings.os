package PAWDATTRIBUTES::AdminLLRequestHandler::copyBWAttrToActionsSettings

public object copyBWAttrToActionsSaveSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		String		resultStr
		Dynamic		dataForSave	=	Web.FromJSON( r.settings )
		Assoc		result = Assoc{"ok": true, "errMsg":""}
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'copyBWAttrToActionsSettings', dataForSave )
			result = Assoc{'ok':true, 'errMsg':''}
		else
			result = Assoc{"ok":false, "errMsg":"Incorrect saved data"}
		end
		resultStr = $SSCOMMON.Utils.toJSON( result )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end