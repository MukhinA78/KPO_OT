package DIGITALCATALOG::LLRequestHandler::Get

public object getAttrsOfExtCategory inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {
		{ 'CatID', IntegerType, 'CatID', false }, \
		{ 'AttrID', IntegerType, 'AttrID', true } \
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	=	$sscommon.Utils.GetAdminPrgCtx()
		Integer		CatID = r.CatID, AttrID = r.AttrID
		Assoc		res = $DIGITALCATALOG.ExtUtils.getAttrsOfExtCategory( prgCtx, CatID, AttrID )
		if( !res.ok )
			return .err( ctxOut, "RH::getAttrsOfExtCategory[ getAttrsOfExtCategory ] Error: " + res.errMsg )
		end
		return .ok( ctxOut, res.data )
	end
end
