package PAWDATTRIBUTES::LLAttribute::String

public object SAPRequestStringField inherits LLIAPI::LLAttribute::StringField
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringSAPRequstAttrXLATEMsg]
	override	Integer	fType = 660 
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "Length", IntegerType, TRUE, 32 } )
		defSpecs	= List.SetAdd( defSpecs, { "DisplayLen", IntegerType, TRUE, 32 } )
		// Individual params
		defSpecs	= List.SetAdd( defSpecs, { "SAPSystemID", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "DelimiterDigits", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "DelimiterDecimal", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCName", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCOutputData ", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCInputParam ", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "CacheEnabled", BooleanType, TRUE, false } )
		//defSpecs	= List.SetAdd( defSpecs, { "PassingData", IntegerType, TRUE, undefined } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCInputAttributeValue", IntegerType, TRUE, undefined } )
		defSpecs	= List.SetAdd( defSpecs, { "RFCInputCategoryValue", IntegerType, TRUE, undefined } )
		defSpecs	= List.SetAdd( defSpecs, { "CachePrefix", StringType, TRUE, "" } )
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
		if IsFeature( request, 'DelimiterDigits' )
			defAssoc.DelimiterDigits = request.DelimiterDigits
		else
			defAssoc.DelimiterDigits = " "
		end
		if IsFeature( request, 'DelimiterDecimal' )
			defAssoc.DelimiterDecimal = request.DelimiterDecimal
		else
			defAssoc.DelimiterDecimal = "."
		end
		if IsFeature( request, 'RFCOutputData' )
			defAssoc.RFCOutputData = request.RFCOutputData
		else
			defAssoc.RFCOutputData = "[]"
		end
		if IsFeature( request, 'RFCInputParam' )
			defAssoc.RFCInputParam = request.RFCInputParam
		else
			defAssoc.RFCInputParam = ""
		end
		if IsFeature( request, 'РЎacheEnabled' )
			if( request.CacheEnabled == 'on' )
				defAssoc.CacheEnabled = true
			else
				defAssoc.CacheEnabled = false
			end
		else
			defAssoc.CacheEnabled = false
		end
		/*
		if IsFeature( request, 'PassingData' )
			defAssoc.PassingData = Str.StringToValue( request.PassingData )
		else
			defAssoc.PassingData = undefined
		end
		*/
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
		if IsFeature( request, 'CachePrefix' )
			defAssoc.CachePrefix = request.CachePrefix
		else
			defAssoc.CachePrefix = ""
		end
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
		// Individual params
		if IsFeature( request, 'SAPSystemID' )
			defAssoc.SAPSystemID = request.SAPSystemID
		else
			defAssoc.SAPSystemID = ""
		end
		if IsFeature( request, 'DelimiterDigits' )
			defAssoc.DelimiterDigits = request.DelimiterDigits
		else
			defAssoc.DelimiterDigits = " "
		end
		if IsFeature( request, 'DelimiterDecimal' )
			defAssoc.DelimiterDecimal = request.DelimiterDecimal
		else
			defAssoc.DelimiterDecimal = "."
		end
		if IsFeature( request, 'RFCName' )
			defAssoc.RFCName = request.RFCName
		else
			defAssoc.RFCName = ""
		end
		if IsFeature( request, 'RFCOutputData' )
			defAssoc.RFCOutputData = request.RFCOutputData
		else
			defAssoc.RFCOutputData = "[]"
		end
		if IsFeature( request, 'RFCInputParam' )
			defAssoc.RFCInputParam = request.RFCInputParam
		else
			defAssoc.RFCInputParam = ""
		end
		if IsFeature( request, 'CacheEnabled' )
			if( request.CacheEnabled == 'on' )
				defAssoc.CacheEnabled = true
			else
				defAssoc.CacheEnabled = false
			end
		else
			defAssoc.CacheEnabled = false
		end
		/*
		if IsFeature( request, 'PassingData' )
			defAssoc.PassingData = Str.StringToValue( request.PassingData )
		else
			defAssoc.PassingData = undefined
		end
		*/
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
		if IsFeature( request, 'CachePrefix' )
			defAssoc.CachePrefix = request.CachePrefix
		else
			defAssoc.CachePrefix = ""
		end
		//
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end