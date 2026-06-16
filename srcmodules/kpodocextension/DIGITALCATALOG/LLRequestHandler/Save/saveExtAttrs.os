package DIGITALCATALOG::LLRequestHandler::Save

public Object saveExtAttrs inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	List fPrototype =\
		{\
			{ "nodeID", IntegerType, "nodeID", false }, \
			{ "data", StringType, "data", false } \
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx = r.prgCtx
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		string	data = r.data
		integer	i = 1, nodeID = r.nodeID
		dynamic	dataObj = Web.FromJSON( data )
		
		if( Type( dataObj ) != ListType || length( dataObj ) == 0 )
			
			return .ok( ctxOut )
		end
		CAPI.StartTransaction( con )
		for( i = 1; i <= length( dataObj ); i+=1 )
			dynamic obj = dataObj[ i ]
			integer attrID = obj.AttributeID,
					catID = obj.CategoryID,
					attrType = obj.AttributeType
			string values = Web.ToJSON( obj.values )
			string sqlStr = "merge [KPO_DDCatalog_LLAttrDataExtension] as target " + \
					"USING ( select %1 as CatID, %2 as AttrID, %4 as NodeID ) as source " + \
					" ON ( target.CatID = source.CatID and target.AttrID = source.AttrID and target.NodeID = source.NodeID and source.NodeID IS NOT NULL ) " + \
					" WHEN MATCHED THEN UPDATE SET target.[Value]=N'%5'"+ \
					" WHEN NOT MATCHED THEN INSERT " + \
					" ( [CatID], [AttrID], [AttrType], [NodeID], [Value] ) " + \
					" VALUES ( %1, %2, %3, %4, N'%5' );"
			sqlStr = str.format( sqlStr, catID, attrID, attrType, nodeID, values )
			assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return .err( ctxOut, "RH::getInitWFData[ saveExtAttrs ] Error: " + res.errMsg )
			end	
		end
		
		CAPI.EndTransaction( con, CAPI.COMMIT )
		
		return .ok( ctxOut )
	end
end
