package PMEDOCSNOTIFICATIONS::AdminRequestHandlers::settings

public object getNotificationsExtSettings inherits PMEDOCSNOTIFICATIONS::#'PMEDocsNotifications ADminRequestHandlers'#
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r ) 
		
		Object		prgCtx		= $sscommon.Utils.GetAdminPrgCtx();
		Assoc 		ret	= Assoc{"ok":false,"extData":Assoc{}, "errMsg":"Can not get settings data."}
		Dynamic		settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PMEDOCSNOTIFICATIONSAGENT', 'ExtendetAgentsData');
		if( settings )
			ret.extData = settings;	
			ret	= Assoc{"ok":true,"extData":settings, "errMsg":""}				
		end
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) ); 
		return undefined
	end
end
