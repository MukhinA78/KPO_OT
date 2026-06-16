package PAWDATTRIBUTES::AdminLLRequestHandler::mapping

public object checkExistSavedClassification inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	List	fPrototype = { { 'classID', 2, 'classID', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		ret
		String		sqlStr = "select count(*) as countClass from PAWDAttributesSAPAttrMapping where ClassID = " + Str.String( r.classID )
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
