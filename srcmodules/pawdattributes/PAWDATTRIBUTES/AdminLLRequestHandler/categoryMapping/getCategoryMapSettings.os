package PAWDATTRIBUTES::AdminLLRequestHandler::categoryMapping

public object getCategoryMapSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret
		Dynamic		settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'mapClassCategoriesSettingsData' )
		if( settings )
			ret = Assoc{'ok':true, 'data':settings, 'errMsg':''}
		else
			ret = Assoc{'ok':true, 'data':'', 'errMsg':'Can not get settings data.'}
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end