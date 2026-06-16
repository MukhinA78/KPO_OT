package KPOINTEGRATIONS::AdminLLRequestHandler::CreateCategoriesForParent

public object clearCreateCategoryLog inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = TRUE	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		string sqlStr = "drop table [update_categories_history_tmp]"
		Assoc  res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( res ) )
	end
end
