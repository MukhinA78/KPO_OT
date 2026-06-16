package PAWDPATCHES::AdminLLRequestHandler::Actions

public object deleteConstantsSettings inherits PAWDPATCHES::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = Assoc{'ok':true, 'errMsg':''}
		Dynamic		res = CAPI.IniDelete(prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'constantsSettings' )
		
		if IsUndefined( res ) or IsError( res )		
			ret = Assoc{'ok':false, 'errMsg':[PME_ATTACHMENTS_HTML_LABEL.DeleteSettingsErrorXLATEMsg]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
