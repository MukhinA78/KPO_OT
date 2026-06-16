package PMEDOCSNOTIFICATIONS::AdminRequestHandlers::settings

public object saveExtendetAgentData inherits PMEDOCSNOTIFICATIONS::#'PMEDocsNotifications ADminRequestHandlers'#
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession();
		Dynamic		data;
		Assoc		ret = Assoc{ 'ok':true, 'data':'', 'errMsg':'' };
		if( isFeature( r, 'data' ) )
			data = Web.FromJSON( r.data );
			if( data && IsNotError( data ) )
				CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PMEDOCSNOTIFICATIONSAGENT', 'ExtendetAgentsData', data );
				ret = Assoc{ 'ok':true, 'data':'', 'errMsg':'' };
			else
				ret = Assoc{ 'ok':false, 'data':'', 'errMsg':[PMEDOCSNOTIFICATIONS_LABEL.badFormatExtendetData] };
			end
		else
			ret = Assoc{ 'ok':false, 'data':'', 'errMsg':[PMEDOCSNOTIFICATIONS_LABEL.badFormatExtendetData] };
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
end
