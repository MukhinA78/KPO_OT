package DIGITALCATALOG::LLRequestHandler::Get

public Object getAttrDisplayValue inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "CatID", IntegerType, "CatID", false }, \
				{ "AttrID", IntegerType, "AttrID", false }, \
				{ "Value", IntegerType, "Value", false } \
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
		if( res.data.Type in {600, 601, 620, 621} > 0 )
			res = $KPODICTIONARIES.Utils.GetAttrDisplayValue(
							prgCtx, res.data.DictionaryID,
							r.Value, res.data.dictionaryTableName,
							res.data.CurrentPrimaryKey, undefined )
			return .ok( ctxOut, res.value )
		else
			return .ok( ctxOut, r.Value )
		end
	end
end