package PAWDATTRIBUTES::AdminLLRequestHandler::regNumberSettings

public object checkRegRulesExists inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	List	fPrototype = {
		{ 'folderID', IntegerType, 'folderID', FALSE }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = Assoc{"ok":true, "errMsg":""}
		String		sqlStr = "select count(*) as countExists from [PAWDRegNumberRules] where FolderID = " + Str.String( r.folderID )
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
