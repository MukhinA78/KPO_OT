package KPOINTEGRATIONS::AdminLLRequestHandler::CreateCategoriesForParent

public object GetDataForCreateCategoriesForParent inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { \
							{ 'parentID', IntegerType, 'parentID', true }, \
							{ 'SubType', IntegerType, 'SubType', true }, \
							{ 'Query', StringType, 'Query', true }, \
							{ 'RangeCount', IntegerType, 'RangeCount', true } \
						}
	integer		fCount
	Dynamic		fDataForUpdate
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		Assoc ret = $KPOINTEGRATIONS.Utils.GetDataForUpdateCategories( prgCtx, 
														r.parentID, 
														r.subType, 
														r.Query,
														r.RangeCount )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
