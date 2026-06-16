package DIGITALCATALOG::LLRequestHandler::Get

public Object getDDMListData inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	prgCtx = .PrgSession()
		assoc	res = $DIGITALCATALOG.DDMUtils.getDDMListData( prgCtx )
		
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::getDDMListData[ execute $DIGITALCATALOG.XLSXUtils.getDDMListData ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end