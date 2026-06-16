package DIGITALCATALOG::LLRequestHandler::Get

public Object getDDMByID inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "ddmID", IntegerType, "ddmID", true }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	prgCtx = .PrgSession()
		assoc	res = $DIGITALCATALOG.DDMUtils.getDDMByID( prgCtx, r.ddmID )
		
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::getDDMListData[ execute $DIGITALCATALOG.XLSXUtils.getDDMListData ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end