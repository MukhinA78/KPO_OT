package PAWDATTRIBUTES::AdminLLRequestHandler::regNumberSettings

public object deleteRegRulesSettingsRow inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	List	fPrototype = {
		{ 'folderID', IntegerType, 'folderID', FALSE }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = Assoc{"ok":true, "errMsg":""}
		String		sqlStr = "delete from [PAWDRegNumberRules] where FolderID = " + Str.String( r.folderID )
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
