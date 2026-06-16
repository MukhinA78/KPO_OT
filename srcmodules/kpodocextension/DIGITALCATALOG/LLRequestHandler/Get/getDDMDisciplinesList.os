package DIGITALCATALOG::LLRequestHandler::Get

public Object getDDMDisciplinesList inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		assoc res = $DIGITALCATALOG.DDMUtils.getDDMDisciplinesList( prgCtx )
		
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::getDDMDisciplinesList[ execute $DIGITALCATALOG.DCUtils.getDDMDisciplinesList ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end