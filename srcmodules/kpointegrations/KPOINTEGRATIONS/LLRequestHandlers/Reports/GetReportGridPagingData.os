package KPOINTEGRATIONS::LLRequestHandlers::Reports

public object GetReportGridPagingData inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fPrototype = {\
					{ "categoryID", IntegerType, "categoryID", false, Undefined },
					{ "subtypes", ListType, "Sub Type", TRUE, Undefined}, \
					{ "nodeLocation", IntegerType, "nodeLocation", false, Undefined }
				}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}
		Dynamic res
		
		RecArray data = RecArray.Create({"Year","Type"})
		RecArray.AddRecord(data, {2006, "Test"})
		
		Dynamic rData = Web.FromJSON(r.rData)
		List displAttrs = Web.FromJSON(r.attrs)	// displayed columns attrs
		Dynamic rec
		
		//make header
		
		res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, r.categoryID )
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg	
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		list attrsResords = res.value
		attrsResords = { @attrsResords,
			assoc{ "Type" : -100, "ID" : "CreateDate", "DisplayName" : "CreateDate" }, \// Create date
			assoc{ "Type" : -200, "ID" : "ModifyDate", "DisplayName" : "ModifyDate" } // Modify date
		}
		
		
		assoc dictDataList, setAttrDBResult
		assoc headersData = $kpointegrations.ReportUtils.getReportHeader(
			prgCtx,
			displAttrs,
			attrsResords,
			r.categoryID )
		if( headersData.ok )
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
		
		String stmt
		assoc sqlData = $kpointegrations.ReportUtils.getReportSql(
			prgCtx, 
			displAttrs,
			dictDataList,
			nodeLocation,
			subtypes,
			rData,
			r.categoryID,
			setAttrDBResult )
			
		if( sqlData.ok  )
			stmt = sqlData.data
		else
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( sqlData ) )
		end
		
		string numbersSQL = stmt + \
		", numbers_data as ( " + \
		"select row_number() over(order by Link desc) as RowNumber, * from allRecords " + \
		") " + \
		"select * from numbers_data where RowNumber BETWEEN %1 and %2;"
		
		
		string countSQL = stmt + "select count([Link]) countRows from allRecords"
		
		Dynamic countResults = $SSCOMMON.Utils.execSQL( prgCtx, this, countSQL, false )
		if !countResults.ok
			retVal.ok = false 
			retVal.errMsg = countResults.errMsg
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		
		integer total = countResults.data[1].countRows
		integer start = ( isFeature( r, '$skip') && isDefined( r.('$skip' ) ) ) ? str.stringToInteger( r.( '$skip' ) ) : 1
		integer top = ( isFeature( r, '$top') && isDefined( r.('$top' ) ) ) ? str.stringToInteger( r.( '$top' ) ) : 20
		top = start + top - 1
		
		numbersSQL = str.format( numbersSQL, start, top )
		
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, numbersSQL, false )
		
		if !dbResults.ok
			retVal.ok = false 
			retVal.errMsg = dbResults.errMsg
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		
		//make data for body
		RecArray dataRefact = dbResults.data
		RecArray resultData
		
		resultData = RecArray.Create( recArray.FieldNames( dataRefact ) )
		integer i = 1
		
		for ( i = 1; i<= length( dbResults.data ); i+=1 )
			rec = dbResults.data[ i ]
			if rec.subType == 749 //email
				dataRefact[i].Link = .Url() + "?func=ll&objaction=viewheader&objid=" + Str.String(rec.Link)
			elseif rec.subType == 136 //compaund
				dataRefact[i].Link = .Url() + "?func=ll&objaction=browse&objid=" + Str.String(rec.Link)
			else //Document
				dataRefact[i].Link = .Url() + "?func=ll&objaction=overview&objid=" + Str.String(rec.Link)
			end
			
			RecArray.AddRecord( resultData, RecArray.GetRecord( dataRefact[i] ) )
		end
		
		retVal.ok = true
		retVal.data = resultData
		retVal.total = total
		retVal.errMsg = ""
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
end
