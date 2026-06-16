package PAWDATTRIBUTES::LLRequestHandlers

public object getPopUpSqlData inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	List	fPrototype = { 
		{ 'sqlQuery', StringType, 'sqlQuery', FALSE }
	}
		
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret
		String		resultStr,
					filter = ( IsFeature( r, 'filter') && r.filter ) ? r.filter : ""
		
		filter = Web.Unescape( filter )
		
		string	columnKey,
				sqlStr = "with b_table_tmp as ( " + r.sqlQuery + ") select top 1 * from b_table_tmp"
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr ) 
		if( ret.ok )
			List fielNames = RecArray.FieldNames( ret.data )
			if( Length( fielNames ) > 1 )
				ret = Assoc{"ok":false, "errMsg":"Incorrect sql request, (it sql return more then one column), plese chsnge sql in attribute settings. "}
			else
				columnKey = fielNames[1]
			end
			sqlStr = "with b_table_tmp as ( " + r.sqlQuery + ") select top 20 * from b_table_tmp where upper([" + columnKey + "]) like (N'%" + str.upper(filter) + "%')"
			ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )  
			if( ret.ok )
				ret.columnKey = columnKey
			end
		end
		
		resultStr = $SSCOMMON.Utils.toJSON( ret )
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end