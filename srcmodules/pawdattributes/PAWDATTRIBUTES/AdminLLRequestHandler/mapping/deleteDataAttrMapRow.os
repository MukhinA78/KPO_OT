package PAWDATTRIBUTES::AdminLLRequestHandler::mapping

public object deleteDataAttrMapRow inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		ret		= Assoc{"ok":true}
		String		delsql = "delete from [PAWDAttributesSAPAttrMapping] where [ClassID] = " + r.classId
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, delsql, true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
