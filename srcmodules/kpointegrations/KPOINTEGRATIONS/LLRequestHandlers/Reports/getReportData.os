package KPOINTEGRATIONS::LLRequestHandlers::Reports

public object getReportData inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fPrototype = {\
					{ "nodeLocation", IntegerType, "Search in container node", TRUE, Undefined}, \
					{ "subtypes", ListType, "Sub Type", TRUE, Undefined}, \
					{ "categoryID", IntegerType, "Category ID", TRUE, Undefined}, \
					{ "categories", ListType, "List of Categories", TRUE, Undefined}//, \
					//{ "additionalParams", StringType, "Additional parameters", TRUE, Undefined}
				}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		dynamic additionalParameters = $KPOINTEGRATIONS.ReportUtils.getAdditionalParams( prgCtx, r.additionalParams )
		Assoc retVal = Assoc{ "ok":true, "data" : Undefined, "errMsg" : Undefined }
		Dynamic res
		
		RecArray data = RecArray.Create( { "Year", "Type" } )
		RecArray.AddRecord( data, { 2006, "Test" } )
		
		Dynamic rData = Web.FromJSON( r.rData )
		List displAttrs
		if( isFeature( r, "attrs" ) && isDefined( r.attrs )  && r.attrs != 'null' )
			displAttrs = { Web.FromJSON( r.attrs ) }	// displayed columns attrs
		elseif( isFeature( r, "attrs_set" ) && isDefined( r.attrs_set ) )
			displAttrs = Web.FromJSON( r.attrs_set )	// displayed columns attrs
		end
		
		Dynamic c, rec, dr
		list attrsResords
		
		//make header
		
		if( r.categoryID )
			res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, r.categoryID )
			if !res.ok
				retVal.ok = false
				retVal.errMsg = res.errMsg	
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
			end
			for dr in res.value 
				dr.categoryID = r.categoryID
			end
			attrsResords = {res.value}
		elseif( isFeature( r, "categories" ) && isDefined( r.categories ) )
			for c in r.categories
				res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, c )
				if !res.ok
					retVal.ok = false
					retVal.errMsg = res.errMsg	
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
				end
				for dr in res.value
					dr.categoryID = c
				end
				attrsResords = { @attrsResords, res.value }
			end
		end
		attrsResords[ length( attrsResords ) ] = { @attrsResords[ length( attrsResords ) ],
			assoc{ "Type" : -100, "ID" : "CreateDate", "DisplayName" : "CreateDate" }, \// Create date
			assoc{ "Type" : -200, "ID" : "ModifyDate", "DisplayName" : "ModifyDate" } // Modify date
		}
		if( additionalParameters )
			
			dynamic key, keys = Web.FromJSON( additionalParameters.keys )
			for key in keys
				
				attrsResords[ length( attrsResords ) ] = { @attrsResords[ length( attrsResords ) ], \ 
					assoc{ "Type" : key.type, "ID" : key.ID, "DisplayName" : key.DisplayName, "DataType": key.DataType } \// additional text param
				}
			end
		end
		List header
		assoc dictDataList, setAttrDBResult
		assoc headersData = $kpointegrations.ReportUtils.getReportHeader(
			prgCtx,
			displAttrs,
			attrsResords,
			( r.categoryID ) ? { r.categoryID } : r.categories,
			additionalParameters )
			
		if( headersData.ok )
			header = headersData.data.header
			dictDataList = headersData.data.dictDataList
			setAttrDBResult = headersData.data.setAttrDBResult
		else
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( headersData ) )
		end
		
		integer nodeLocation = r.nodeLocation
		list subtypes = { 144, 749 }
		if( isDefined( r.subtypes ) && length( r.subtypes ) > 0 )
			subtypes = r.subtypes
		end
		
		String stmt, where
		assoc sqlData = $kpointegrations.ReportUtils.getReportSql(
			prgCtx, 
			displAttrs,
			dictDataList,
			nodeLocation,
			subtypes,
			rData,
			( r.categoryID ) ? { r.categoryID } : r.categories,
			setAttrDBResult,
			additionalParameters )
		if( sqlData.ok  )
			stmt = sqlData.data
			where = sqlData.where
		else
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( sqlData ) )
		end
		
		stmt = stmt + " select * from allRecords " + where + " order by Link"
		
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt )
		
		if !dbResults.ok
			retVal.ok = false 
			retVal.errMsg = dbResults.errMsg
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		
		//make data for body
		RecArray dataRefact = dbResults.data
		integer i = 1
		for rec in dbResults.data
			
			if rec.subType == 749 //email
				dataRefact[i].Link = .Url() + "?func=ll&objaction=viewheader&objid=" + Str.String(rec.Link)
			elseif rec.subType == 136 //compaund
				dataRefact[i].Link = .Url() + "?func=ll&objaction=browse&objid=" + Str.String(rec.Link)
			elseif rec.subType == 800100 //feedback
				dataRefact[i].Link = .Url() + "?func=ll&objaction=scores&objid=" + Str.String(rec.Link)
			else //Document
				dataRefact[i].Link = .Url() + "?func=ll&objaction=overview&objid=" + Str.String(rec.Link)
			end
			
			i += 1
		end
		
		retVal.ok = true
		retVal.data = dataRefact
		retVal.header = header
		retVal.errMsg = ""
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
end
