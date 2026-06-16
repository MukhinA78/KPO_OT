package DIGITALCATALOG::LLRequestHandler::Get

public Object getAttrDefByID inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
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
		assoc res = $DIGITALCATALOG.DCUtils.getAttrDefByID( prgCtx, r.CatID, r.AttrID )
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::getAttrDefByID[ execute $DIGITALCATALOG.DCUtils.getAttrDefByID ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end