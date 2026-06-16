package PAWDATTRIBUTES::MetaData::FacetMetadataType::Attrs

public object StringField inherits LLIAPI::MetadataType::FacetMetadataType::StringType
	
	override	Boolean	fEnabled = true
	override	Integer	fType = 650
	//override	Integer	fDataType = 650 //-1 inherit from standart StringType
	
	override function Assoc GetDisplayValues( \
		Object		prgCtx, \
		Assoc		facet, \
		RecArray	values, \
		Integer		descendantCount, \
		Boolean		inMoreDialog = false )
		
		Assoc		rtnVal, checkVal
		Boolean		doTotalCounts
		Dynamic		apiError
		Record		rec
		String		errMsg
		
		Boolean		display	= false, ok = true
		
		if ( ( Length( values ) >= facet.hideLessThan && descendantCount > 0 ) || inMoreDialog )
			display = true
		end
		
		if ( display )
			if( RecArray.IsColumn( values, "Total" ) )
				doTotalCounts = true
			else
				doTotalCounts = false
			end
			if ( facet.displayMode == 1 && doTotalCounts )
				values = RecArray.Sort( values, { -2 } ) // Total DESC
				if ( inMoreDialog == false && Length( values ) > facet.itemsToShow + 5 )
					RecArray.Allocate( values, facet.itemsToShow + 5 )
				end
			end
			RecArray.AddField( values, { "DisplayValue" } )
			for rec in values
				checkVal = .GetDisplayValue( prgCtx, facet, rec.Facet )
				if ( checkVal.OK == true )
					rec.DisplayValue = checkVal.DisplayValue
				else
					ok = false
					errMsg = checkVal.ErrMsg
					apiError = checkVal.ApiError
				end
			end
			if ( doTotalCounts ) 
				RecArray.AddField( values, { "Percentage" } )
				for rec in values
					if ( IsFeature( facet, "CountAccuracy" ) && facet.CountAccuracy > 0 )
						rec.Total = $WEBLL.WebUtils.SignificantDigits( rec.Total, facet.CountAccuracy )
					end
					// descendantCount can't be 0, this is checked in ExecuteFacet
					rec.Percentage = ( rec.Total * 100.00 ) / descendantCount
				end
			end
			if ( facet.displayMode == 2 ||  ( !doTotalCounts ) )
				values = RecArray.Sort( values, { "DisplayValue"  } ) // DisplayValue ASC
			elseif ( facet.displayMode == 1 )
				values = RecArray.Sort( values, { -2, 3 } ) // Total DESC, DisplayValue ASC
			end
			// Truncate the values to the appropriate length
			if ( Length( values ) > facet.itemsToShow )
				RecArray.Allocate( values, facet.itemsToShow )
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		rtnVal.values = values
		rtnVal.display = display
		
		return rtnVal
	end
	
	override function Assoc GetFacetSelectParameters( \
		Object		prgCtx, \
		Dynamic		facetValues, \
		List		params, \
		String		tableAlias, \
		String		whereClause, \
		List		tables, \
		String		dataSourceID )
		
		Assoc		retVal
		Dynamic		apiError, checkVal, facetValue
		Object		dateFacetTypeObj
		String		errMsg
		
		Boolean		firstParam = true, ok = true
		
		for facetValue in facetValues
			if ( !firstParam )
				whereClause += " OR "
			end
			
			if ( .fDataType == DateType )
				dateFacetTypeObj = $LLIAPI.FacetMetadataTypeSubsystem.GetItem( DateType )
				if ( IsNotError( dateFacetTypeObj ) )
					checkVal = dateFacetTypeObj.GetFacetSelectParameters( \
													prgCtx, \
													facetValue, \
													params, \
													tableAlias, \
													whereClause, \
													tables, \
													dataSourceID )
					
					if ( checkVal.ok == true )
						params = checkVal.params
						whereClause = checkVal.whereClause
						tables = checkVal.tables
					else
						ok = false
						errMsg = checkVal.errMsg
						apiError = checkVal.apiError
					end
				else
					ok = false
					errMsg = [LLIAPI_ERRMSG.FailedToGetFacetMetadataType]
					apiError = dateFacetTypeObj
				end
			else
				if ( .fDataType == StringType )
					params = { @params, facetValue }
				else
					//params = { @params, Str.StringToInteger( facetValue ) }
					params = { @params, facetValue }
				end
				whereClause += Str.Format( "%1.Facet=:A%2 ", tableAlias, Length( params ) )
			end
			firstParam = false
		end
		retVal.ok = ok
		retVal.errMsg = errMsg
		retVal.apiError = apiError
		retVal.whereClause = whereClause
		retVal.params = params
		retVal.tables = tables
		
		return retVal
	end
end