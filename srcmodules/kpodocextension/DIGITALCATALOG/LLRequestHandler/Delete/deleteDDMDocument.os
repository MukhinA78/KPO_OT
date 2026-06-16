package DIGITALCATALOG::LLRequestHandler::Delete

public Object deleteDDMDocument inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "DocumentID", IntegerType, "DocumentID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	prgCtx = .PrgSession()
		assoc	res = $DIGITALCATALOG.DDMUtils.deleteDDMDocument( prgCtx, r.DocumentID )
		
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::deleteDDMDocument[ execute $DIGITALCATALOG.DDMUtils.deleteDDMDocument ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end
