package PAWDATTRIBUTES::LLRequestHandlers

public object GetAttrsOfCategory inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { { 'CatID', 2, 'CatID', FALSE } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	$sscommon.Utils.GetAdminPrgCtx()
		Integer		CatID = r.CatID
		Assoc		ret = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, CatID )
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		return undefined
	end
end