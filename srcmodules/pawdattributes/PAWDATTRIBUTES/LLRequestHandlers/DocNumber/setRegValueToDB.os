package PAWDATTRIBUTES::LLRequestHandlers::DocNumber

public object setRegValueToDB inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE },
		{ 'parentID', IntegerType, 'parentID', FALSE },
		{ 'cacheID', IntegerType, 'cacheID', FALSE },
		{ 'value', StringType, 'value', FALSE } 
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		 
		object	prgCtx	 = .PrgSession();
		assoc	ret = $pawdattributes.AttrPrivateUtils.setRegValueToDB( prgCtx, r.objID, r.parentID, r.cacheID, r.value )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end