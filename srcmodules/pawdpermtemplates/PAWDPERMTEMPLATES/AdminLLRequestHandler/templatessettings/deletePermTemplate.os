package PAWDPERMTEMPLATES::AdminLLRequestHandler::templatessettings

public object deletePermTemplate inherits PAWDPERMTEMPLATES::AdminLLRequestHandler::AdminLLRequestHandler
	override	List	fPrototype = { 
		{'templateID', IntegerType, 'templateID', false }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		String		sqlStr =	" delete from [PAWDPermTemplatesData] where [TemplateID] = " + Str.String( r.templateID )
		
		Assoc		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true ); 
		String 		resultStr = $SSCOMMON.Utils.toJSON( ret );
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr );
	end
end
