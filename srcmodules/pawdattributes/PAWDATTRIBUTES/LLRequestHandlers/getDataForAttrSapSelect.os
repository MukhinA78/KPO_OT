package PAWDATTRIBUTES::LLRequestHandlers

public object getDataForAttrSapSelect inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { 
		{ 'SAPSystemID', StringType, 'SAPSystemID', FALSE },
		{ 'RFCName', StringType, 'RFCName', FALSE },
		{ 'RFCOutputParam', StringType, 'RFCOutputParam', FALSE },
		{ 'RFCInputParam', StringType, 'RFCInputParam', FALSE },  
		{ 'RFCInputAttributeValue', IntegerType, 'RFCInputAttributeValue', FALSE },
		{ 'RFCInputCategoryValue', IntegerType, 'RFCInputCategoryValue', FALSE },
		{ 'objID', IntegerType, 'objID', FALSE },
		{ 'locationCurrentObj', BooleanType, 'locationCurrentObj', FALSE },
		{ 'LinkAttrInCurCat', BooleanType, 'LinkAttrInCurCat', FALSE },
		{ 'cacheID', IntegerType, 'cacheID', FALSE }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession();
		assoc ret = $PAWDATTRIBUTES.Utils.getSAPTableData( prgCtx, r )
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		return undefined
	end
end
