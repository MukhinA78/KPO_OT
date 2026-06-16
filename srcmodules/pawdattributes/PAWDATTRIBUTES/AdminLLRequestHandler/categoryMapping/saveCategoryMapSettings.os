package PAWDATTRIBUTES::AdminLLRequestHandler::categoryMapping

public object saveCategoryMapSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	List	fPrototype = { { 'data', StringType, 'data', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Dynamic		data
		Assoc		ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
		if( isFeature( r, 'data' ) )
			data = Web.FromJSON( r.data );
			if( IsDefined( data ) && IsNotError( data ) )
				CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'mapClassCategoriesSettingsData', data)
				ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
			else
				ret = Assoc{'ok':false, 'data':'', 'errMsg':"Incorrect saved data"}
			end
		else
			ret = Assoc{'ok':false, 'data':'', 'errMsg':"Request not containing parameter data"}
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end