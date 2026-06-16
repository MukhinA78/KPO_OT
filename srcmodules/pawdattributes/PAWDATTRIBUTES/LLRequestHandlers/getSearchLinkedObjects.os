package PAWDATTRIBUTES::LLRequestHandlers

public object getSearchLinkedObjects inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	List	fPrototype = { 
		{ 'parentClassifications'	, IntegerType, 'parentClassifications', FALSE }, \
		{ 'withVersions'			, BooleanType, 'withVersions', FALSE }, \
		{ 'objID'					, IntegerType, 'objID', FALSE }, \
		{ 'parentID'				, IntegerType, 'parentID', FALSE } \
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		 
		Object		prgCtx	 = .PrgSession()
		assoc	ret = $PAWDATTRIBUTES.Utils.getSearchLinkedObjects(
			prgCtx,
			r.objID,
			r.parentID,
			r.parentClassifications,
			r.nickname,
			r.documentname,
			r.withVersions,
			r.data
		
		)
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) ) 
	end
end