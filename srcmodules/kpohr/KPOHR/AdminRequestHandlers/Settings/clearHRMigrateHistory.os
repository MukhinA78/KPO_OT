package KPOHR::AdminRequestHandlers::Settings

public object clearHRMigrateHistory inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		string sqlStr = "truncate table KPO_Binders_TO_Workspaces_History"
		assoc ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		sqlStr = "truncate table KPO_B_TO_WS_Docs_History"
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.toJSON( ret ) )
	end
end
