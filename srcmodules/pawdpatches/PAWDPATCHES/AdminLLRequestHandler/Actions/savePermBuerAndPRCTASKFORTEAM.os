package PAWDPATCHES::AdminLLRequestHandler::Actions

public object savePermBuerAndPRCTASKFORTEAM inherits PAWDPATCHES::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		savedSettings = Web.FromJSON( r.settings )
		Assoc		ret = Assoc{'ok':true, 'errMsg':''}
		String		sData = Str.ValueToString( savedSettings )
		Dynamic		res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'setPermBuerAndPRCTASKFORTEAM', sData )
		
		if IsUndefined( res ) or IsError( res )		
			ret = Assoc{'ok':false, 'errMsg':[PME_ATTACHMENTS_HTML_LABEL.SaveSettingsErrorXLATEMsg]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
