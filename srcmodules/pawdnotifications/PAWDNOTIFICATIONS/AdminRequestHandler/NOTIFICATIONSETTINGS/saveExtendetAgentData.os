package PAWDNOTIFICATIONS::AdminRequestHandler::NOTIFICATIONSETTINGS

public object saveExtendetAgentData inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	override	List	fPrototype = { { 'agentID', IntegerType, 0, FALSE, 0 }, \
	 	{ 'userID', IntegerType, 0, FALSE, 0 } \
	 }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession();
		Dynamic		data;
		Assoc		ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
		Dynamic		settings
		Assoc		savedData
		if( isFeature( r, 'data' ) )
			data = Web.FromJSON( r.data )
			if( data && IsNotError( data ) )
				settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDNOTIFICATIONS', 'ExtendetAgentsData')
				if( settings )
					savedData = settings; 
					savedData.( r.agentID ) = data
				else
					savedData.( r.agentID ) = data
				end
				CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDNOTIFICATIONS', 'ExtendetAgentsData', savedData)
				ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
			else
				ret = Assoc{'ok':false, 'data':'', 'errMsg':[PAWD_NOTIFICATIONS.badFormatExtendetData]}
			end
		else
			ret = Assoc{'ok':false, 'data':'', 'errMsg':[PAWD_NOTIFICATIONS.badFormatExtendetData]}
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
