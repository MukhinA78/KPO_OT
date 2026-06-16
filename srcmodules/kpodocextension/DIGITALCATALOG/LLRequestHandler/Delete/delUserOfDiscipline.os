package DIGITALCATALOG::LLRequestHandler::Delete

public Object delUserOfDiscipline inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "ddmID", IntegerType, "ddmID", false },
			{ "disciplineID", IntegerType, "disciplineID", false },
			{ "userID", IntegerType, "userID", false }
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	prgCtx = .PrgSession()
		assoc	res = $DIGITALCATALOG.DDMUtils.deleteUserFromDDMDiscipline( prgCtx, r.ddmID, r.disciplineID, r.userID )
		
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::delUserOfDiscipline[ execute $DIGITALCATALOG.DDMUtils.deleteUserFromDDMDiscipline ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end
