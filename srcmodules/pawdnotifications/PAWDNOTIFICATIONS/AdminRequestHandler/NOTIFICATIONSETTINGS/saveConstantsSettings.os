package PAWDNOTIFICATIONS::AdminRequestHandler::NOTIFICATIONSETTINGS

public object saveConstantsSettings inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		savedSettings = Web.FromJSON( r.settings )
		Assoc		ret = Assoc{'ok':true, 'errMsg':''}
		String		sData = Str.ValueToString( savedSettings )
		Dynamic		res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'PAWDNOTIFICATIONS', 'constantsSettings', sData )
		
		if IsUndefined( res ) or IsError( res )		
			ret = Assoc{'ok':false, 'errMsg':[PAWD_NOTIFICATIONS.SaveSettingsErrorXLATEMsg]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
