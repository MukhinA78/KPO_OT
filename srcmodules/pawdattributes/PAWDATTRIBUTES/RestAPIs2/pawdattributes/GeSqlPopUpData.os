package PAWDATTRIBUTES::RestAPIs2::pawdattributes

public object GeSqlPopUpData inherits PAWDATTRIBUTES::RestAPIs2::pawdattributes::pawdattributes

	override	String	fAction = "GeSqlPopUpData" 
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
					 	{ 'query', StringType, 'Search Query', TRUE, undefined },
					 	{ 'limit', IntegerType, 'Number of search results to return', TRUE, 10 },
					 	{ 'sqlQuery', StringType, 'Search Query', TRUE, undefined }
					 }
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		Assoc		data
		Boolean		ok = true
		ObjRef		prgCtx = self.fPrgCtx
		Dynamic		apiError
		String		errMsg
		Assoc		ret = assoc{"ok":false}, envelope	= this.fEnvelope
		string		sq = envelope.sqlQuery
		Dynamic		filter = (envelope.query)?Web.Unescape( envelope.query ):'',
					sqlQuery = Str.FromBase64( sq ),
					columnKey
		
		if( sqlQuery )
			string	sqlStr = "with b_table_tmp as ( " + sqlQuery + ") select top 1 * from b_table_tmp"
			ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if( ret.ok )
				List fielNames = RecArray.FieldNames( ret.data )
				if( Length( fielNames ) > 1 )
					ret = Assoc{"ok":false, "errMsg":"Incorrect sql request, (it sql return more then one column), plese chsnge sql in attribute settings. "}
				else
					columnKey = fielNames[1]
				end
				sqlStr = "with b_table_tmp as ( " + sqlQuery + ") select top 20 * from b_table_tmp where upper([" + columnKey + "]) like (N'%" + str.upper(filter) + "%')"
				ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )  
				if( ret.ok )
					ret.columnKey = columnKey
				end
			end
		end
		
		ok = true
		errMsg = ""
		
		if( ret.ok )
			data = assoc{"ok":true, "errMsg":"", "data": ret }
		else
			data = assoc{"ok":true, "errMsg":"", "data": assoc{ "data":{} } }
		end
		
		ok = data.ok
		errMsg = data.errMsg
		
		if ( ok )
			self.fResult = data.data
			self.fStatusCode = 200
		else		
			self.SetError( errMsg, Undefined, 400, apiError )
			self.fStatusCode = 400
		end
	end
end

