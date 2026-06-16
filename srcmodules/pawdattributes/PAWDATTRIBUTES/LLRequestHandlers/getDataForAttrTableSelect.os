package PAWDATTRIBUTES::LLRequestHandlers

public object getDataForAttrTableSelect inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {
		{ 'query', StringType, 'query', true }
	}
		
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession();
		Assoc		ret = Assoc{"ok":false, "data": Undefined, "errMsg":""}
		String		sqlStr = " with  t as( " + r.query + ") select top 100 * from t "
		//filterField
    	//filterContent
    	if( isFeature( r, "filterField" ) && isFeature( r, "filterContent" ) )
    		sqlStr += " where upper( convert( nvarchar, [" + r.filterField + "]) ) like upper(N'%" + r.filterContent + "%') "
    	end
    	sqlStr += ";"
		Assoc		dbResults = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if ( dbResults.ok && Length( dbResults.data ) >  0 )
			ret = Assoc{"ok":true, "data": dbResults.data, "errMsg":""}
		else
			if IsError( dbResults )
				ret = Assoc{"ok":false, "data": Undefined, "errMsg":dbResults.errMsg}
			else
				ret = Assoc{"ok":false, "data": Undefined, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.NoViewDataXLATEMsg]}
	  		end
		end	
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		return undefined
	end
end