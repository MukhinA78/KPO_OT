package DIGITALCATALOG::LLRequestHandler::Get

public Object getExtAttrDefByID inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "CatID", IntegerType, "CatID", false }, \
				{ "AttrID", IntegerType, "AttrID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		assoc res = $DIGITALCATALOG.DCUtils.getExtAttrDefByID( prgCtx, r.CatID, r.AttrID )
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::getExtAttrDefByID[ execute $DIGITALCATALOG.DCUtils.getExtAttrDefByID ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end