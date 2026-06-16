package WAREHOUSEDOCS::AdminLLRequestHandler::Settings::Save

public object saveConstantsSettings inherits WAREHOUSEDOCS::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .fPrgCtx
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		Assoc		result = Assoc{"ok": true, "errMsg":""}
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings', dataForSave )
			result = Assoc{'ok':true, 'errMsg':''}
		else
			result = Assoc{"ok":false, "errMsg":"Incorrect saved data"}
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( result ) )
	end
end
