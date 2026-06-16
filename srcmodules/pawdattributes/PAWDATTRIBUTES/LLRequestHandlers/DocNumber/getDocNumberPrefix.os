package PAWDATTRIBUTES::LLRequestHandlers::DocNumber

public object getDocNumberPrefix inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { 
		{ 'template',	StringType, 'template',		FALSE },
		{ 'objID',	IntegerType, 'objID',	true },
		{ 'parentID',	IntegerType, 'parentID',	FALSE },
		{ 'rules',	StringType, 'Rules',	FALSE },
		{ 'attrsData',	StringType, 'attrsData',	FALSE }
	}
	// {DocNum} - Tag for Document Number
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		 
		Object		prgCtx	 = .PrgSession();
		
		dynamic rules = Web.FromJSON( r.rules )
		assoc ret = $PAWDATTRIBUTES.Utils.getDocNumberPrefix( prgCtx, r.objID, r.parentID, r.template, rules )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
	end
end
