package KPOHR::AdminRequestHandlers::Settings::Save

public object SaveOldDataMigrateSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override 	List fPrototype = {
					{ "data",StringType, "Data for save", true, Undefined }
				}
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		
		Object		prgCtx	 = .PrgSession()
		if( !isFeature( r, 'data' ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{"ok":false, "errMsg":"The request is no contain parameter (data)."} ) )
		end
		
		Dynamic data = Web.FromJSON( r.data )
		if( isUndefined( data ) || isError( data ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{"ok":false, "errMsg":"The request is contain incorrect value into parameter (data)."} ) )
		end
		
		CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpohr', 'OldDataMigrateSettings', data )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok":true } ) )
	end
end
