package PAWDNOTIFICATIONS::AdminRequestHandler::NOTIFICATIONSETTINGS

public object deleteConstantsSettings inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = Assoc{'ok':true, 'errMsg':''}
		Dynamic		res = CAPI.IniDelete(prgCtx.fDbConnect.fLogin, 'PAWDNOTIFICATIONS', 'constantsSettings' )
		
		if IsUndefined( res ) or IsError( res )
			ret = Assoc{'ok':false, 'errMsg':[PAWD_NOTIFICATIONS.DeleteSettingsErrorXLATEMsg]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
