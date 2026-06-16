package PAWDPERMTEMPLATES::AdminLLRequestHandler::templatessettings

public object getTemplatesData inherits PAWDPERMTEMPLATES::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		/*
			[TemplateID] [bigint] NOT NULL
			[UserID] [bigint] NOT NULL
			[PermissionMask] [bigint] NOT NULL
		*/
		String		sqlStr =	"SELECT * FROM [PAWDPermTemplatesData]"		
		
		Assoc		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr ); 
		String 		resultStr = $SSCOMMON.Utils.toJSON( ret );
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr );
	end
end
