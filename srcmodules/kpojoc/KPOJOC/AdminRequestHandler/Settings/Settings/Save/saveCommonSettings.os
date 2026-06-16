package KPOJOC::AdminRequestHandler::Settings::Settings::Save

public object saveCommonSettings inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	override	List	fPrototype = { 
		{ 'data', stringType, '{}', true, '{}' }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic 	settings = web.FromJSON( web.unescape( r.data ) ) 
		
		if( settings && isFeature( settings, "ProxyGroups" ) && length( settings.ProxyGroups ) > 0 )
			integer i
			for( i = 1; i<=length( settings.ProxyGroups );i+=1 )
				if( type( settings.ProxyGroups[ i ].GroupID ) == StringType )
					 settings.ProxyGroups[ i ].GroupID = str.stringToInteger(  settings.ProxyGroups[ i ].GroupID )
				end
			end
		end
		Assoc		ret = Assoc{'ok':true, 'errMsg':''}
		String		sData = Str.ValueToString( settings )
		
		Dynamic		res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'JOCResolutions', 'commonSettings', sData )
		
		if IsUndefined( res ) or IsError( res )		
			ret = Assoc{'ok':false, 'errMsg':[PME_ATTACHMENTS_HTML_LABEL.SaveSettingsErrorXLATEMsg]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
