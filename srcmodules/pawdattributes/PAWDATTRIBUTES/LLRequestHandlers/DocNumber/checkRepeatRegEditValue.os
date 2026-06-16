package PAWDATTRIBUTES::LLRequestHandlers::DocNumber

public object checkRepeatRegEditValue inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE },
		{ 'parentID', IntegerType, 'parentID', FALSE },
		{ 'value', StringTYpe, 'value', FALSE } 
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession();
		Assoc		ret = $pawdattributes.AttrPrivateUtils.checkUnique( prgCtx, r.objID, r.parentID, r.value )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
end