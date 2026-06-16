package PAWDATTRIBUTES::LLAttribute

public object SAPManualSelectStringField inherits LLIAPI::LLAttribute::StringField::StringMultiLine

	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringSAPManualSelectXLATEMsg]
	override	Integer	fType = 680
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		//defSpecs	= List.SetAdd( defSpecs, { "Length", IntegerType, TRUE, 32 } )
		//defSpecs	= List.SetAdd( defSpecs, { "DisplayLen", IntegerType, TRUE, 32 } )
		// Individual params
		defSpecs	= List.SetAdd( defSpecs, { "SAPSystemID", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCName", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCOutputParam", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCInputParam", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "DataMapping", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCInputAttributeValue", IntegerType, TRUE, undefined } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCInputCategoryValue", IntegerType, TRUE, undefined } )
		defSpecs	= List.SetAdd( defSpecs, { "locationCurrentObj", BooleanType, TRUE, TRUE } )
		defSpecs	= List.SetAdd( defSpecs, { "locationCurrentBWS", BooleanType, TRUE, FALSE } )
		//
		specs		= defSpecs
		return specs
	end
	
	override function Assoc DefNewSubclass( \
		Object		prgCtx, \
		Assoc		newInfo )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Assoc		defAssoc = newInfo.DefAssoc
		Boolean		ok = TRUE
		Dynamic		request = newInfo.Request
		
		defAssoc = $PAWDATTRIBUTES.AttrPrivateUtils.ComDefNewUpdateSubclass( defAssoc, newInfo )
		/*
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 32
		end		
		if IsFeature( request, 'AttrDisplayLen' )
			defAssoc.DisplayLen = request.AttrDisplayLen
		else
			defAssoc.DisplayLen = 32
		end
		*/
		// Individual params
		if IsFeature( request, 'SAPSystemID' )
			defAssoc.SAPSystemID = request.SAPSystemID
		else
			defAssoc.SAPSystemID = ""
		end
		if IsFeature( request, 'RFCName' )
			defAssoc.RFCName = request.RFCName
		else
			defAssoc.RFCName = ""
		end
		if IsFeature( request, 'RFCOutputParam' )
			defAssoc.RFCOutputParam = request.RFCOutputParam
		else
			defAssoc.RFCOutputParam = ""
		end
		if IsFeature( request, 'RFCInputParam' )
			defAssoc.RFCInputParam = request.RFCInputParam
		else
			defAssoc.RFCInputParam = ""
		end
		if IsFeature( request, 'DataMapping' )
			defAssoc.DataMapping = request.DataMapping
		else
			defAssoc.DataMapping = ""
		end
		if IsFeature( request, 'RFCInputAttributeValue' )
			defAssoc.RFCInputAttributeValue = Str.StringToValue( request.RFCInputAttributeValue )
		else
			defAssoc.RFCInputAttributeValue = undefined
		end
		if IsFeature( request, 'RFCInputCategoryValue' )
			defAssoc.RFCInputCategoryValue = Str.StringToValue( request.RFCInputCategoryValue )
		else
			defAssoc.RFCInputCategoryValue = undefined
		end
		
		defAssoc.locationCurrentObj = RecArray.IsColumn( request, 'locationCurrentObj' ) > 0
		defAssoc.locationCurrentBWS = RecArray.IsColumn( request, 'locationCurrentBWS' ) > 0
		//
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end		
		return rtnval
	end	
	
	override function Assoc DefUpdateSubclass( \
		Object		prgCtx, \
		Assoc		updateInfo )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Assoc		defAssoc = updateInfo.DefAssoc
		Boolean		ok = TRUE
		Dynamic		request = updateInfo.Request
		
		defAssoc = $PAWDATTRIBUTES.AttrPrivateUtils.ComDefNewUpdateSubclass( defAssoc, updateInfo )
		/*
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 32
		end
		
		if IsFeature( request, 'AttrDisplayLen' )
			defAssoc.DisplayLen = request.AttrDisplayLen
		else
			defAssoc.DisplayLen = 32
		end
		*/
		// Individual params
		if IsFeature( request, 'SAPSystemID' )
			defAssoc.SAPSystemID = request.SAPSystemID
		else
			defAssoc.SAPSystemID = ""
		end
		if IsFeature( request, 'RFCName' )
			defAssoc.RFCName = request.RFCName
		else
			defAssoc.RFCName = ""
		end
		if IsFeature( request, 'RFCOutputParam' )
			defAssoc.RFCOutputParam = request.RFCOutputParam
		else
			defAssoc.RFCOutputParam = ""
		end
		if IsFeature( request, 'RFCOutputParam' )
			defAssoc.RFCInputParam = request.RFCInputParam
		else
			defAssoc.RFCInputParam = ""
		end
		if IsFeature( request, 'DataMapping' )
			defAssoc.DataMapping = request.DataMapping
		else
			defAssoc.DataMapping = ""
		end
		if IsFeature( request, 'RFCInputAttributeValue' )
			defAssoc.RFCInputAttributeValue = Str.StringToValue( request.RFCInputAttributeValue )
		else
			defAssoc.RFCInputAttributeValue = undefined
		end
		if IsFeature( request, 'RFCInputCategoryValue' )
			defAssoc.RFCInputCategoryValue = Str.StringToValue( request.RFCInputCategoryValue )
		else
			defAssoc.RFCInputCategoryValue = undefined
		end
		defAssoc.locationCurrentObj = RecArray.IsColumn( request, 'locationCurrentObj' ) > 0
		defAssoc.locationCurrentBWS = RecArray.IsColumn( request, 'locationCurrentBWS' ) > 0
		//
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override function Assoc DefCheckSubclass( \
		Object		prgCtx, \
		Assoc		defAssoc )
		
		Assoc		rtnval
		String		errMsg
		
		Boolean		ok = TRUE
		
		if( IsFeature( defAssoc, "DataMapping" ) )
			Dynamic item, dMap = Web.FromJSON( defAssoc.DataMapping )
			if( IsNotError( dMap ) )
				if( Length( dMap ) > 0 )
					ok = false;
					errMsg = [PAWDATTRIBUTES_HTML_LABEL.NoValuesSelectXLATEMsg];
					for item in dMap
						if( item.selected )
							ok = true;
							errMsg = "";
							break;
						end
					end
				else
					rtnval.OK = false
					rtnval.ErrMsg = "Parameter ""Table return values:"" is empty."
				end
			else
				rtnval.OK = false
				rtnval.ErrMsg = "Incorrect parameter ""DataMapping"""
			end
		else
			rtnval.OK = false
			rtnval.ErrMsg = "Missing parameter ""DataMapping"""
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
		end
		
		return rtnval
	end
	
	override function Assoc ValueCheck( \
		Object		prgCtx, \
		Assoc		defAssoc, \
		Assoc		dataAssoc, \
		Dynamic		value, \
		Integer		index )
		
		Assoc		result
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = TRUE
		
		if IsDefined( value )
		
			//	The value type must be the same as the data type defined
			//	in this specific attribute object.
			
			if ( .fDataType != Type( value ) )
			
				ok = FALSE
				errMsg = [LLIAPI_LLAttrErr.DataTypeIsNotCompatible]
			
			//	The value must be in the list of valid values.
			
			elseif IsFeature( defAssoc, 'ValidValues' ) && !( value in defAssoc.ValidValues )
				
				ok = FALSE
				errMsg = [LLIAPI_LLAttrErr.ValueIsNotOneOfTheValidValues]
			end
		end
		
		//	Subclass specific data validation.
		
		if ok
			result = .ValueCheckSubclass( prgCtx, defAssoc, dataAssoc, value, index )
			
			if !result.OK
				rtnval = result
				ok = FALSE
			end
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override function Assoc ValueCheckSubclass( \
		Object		prgCtx, \
		Assoc		defAssoc, \
		Assoc		dataAssoc, \
		Dynamic		value, \
		Integer		index )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = TRUE
		
		/*
		if ( IsDefined( defAssoc.Length ) && Length( value ) > defAssoc.Length )
		
			ok = FALSE
			errMsg = [WEBATTRIBUTE_ERRMSG.ValueExceedsDefinedAttributeLength]
		
		end
		*/
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end