package DIGITALCATALOG::LLRequestHandler::Delete

public Object deleteDDM inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "ddmID", IntegerType, "ddmID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	prgCtx = .PrgSession()
		assoc	res = $DIGITALCATALOG.DDMUtils.deleteDDM( prgCtx, r.ddmID )
		
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::deleteDDM[ execute $DIGITALCATALOG.DDMUtils.deleteDDM ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end
