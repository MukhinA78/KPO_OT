package PAWDATTRIBUTES::WebAttribute::String

public object SAPRequestStringField inherits WEBATTRIBUTE::WebAttribute::StringField
	override	Boolean	fEnabled = TRUE
	public		String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringSAPRequstAttrXLATEMsg]
	override	Integer	fType = 660
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_sap_request_string_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_sap_request_string_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_sap_request_string.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_sap_request_string.html'
	
	override function Assoc GetValueFromRequest( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response, \
		Assoc		defAssoc, \
		String		fieldName, \
		Assoc		valueAssoc )
		
		Assoc		rtnval
		String		errMsg, value = undefined
		Boolean		ok = true
		
		if IsFeature( request, fieldName )
			value = request.( fieldName )
			if Length( value ) == 0
				value = undefined
			end
		end
		
		if ( IsDefined( defAssoc.Length ) && Length( value ) > defAssoc.Length )
			ok = FALSE
			errMsg = [WEBATTRIBUTE_ERRMSG.ValueExceedsDefinedAttributeLength]
		end		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.Value = value
		end
		return rtnval
	end
	
	override function Assoc SubclassAttrCreate2( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response )
		
		Assoc		rtnval, newInfo = response.data.NewInfo
		Dynamic		apiError
		String		errMsg
		Boolean		ok = true
		
		newInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( newInfo, request )
		// Individual params
		if IsFeature( request, 'SAPSystemID' )
			newInfo.SAPSystemID = request.SAPSystemID
		end
		if IsFeature( request, 'DelimiterDigits' )
			newInfo.DelimiterDigits = request.DelimiterDigits
		end
		if IsFeature( request, 'DelimiterDecimal' )
			newInfo.DelimiterDecimal = request.DelimiterDecimal
		end
		if IsFeature( request, 'RFCName' )
			newInfo.RFCName = request.RFCName
		end
		if IsFeature( request, 'RFCOutputData' )
			newInfo.RFCOutputData = request.RFCOutputData
		end
		if IsFeature( request, 'RFCInputParam' )
			newInfo.RFCInputParam = request.RFCInputParam
		end
		if ( IsFeature( request, 'CacheEnabled' )  && request.CacheEnabled == 'on' )
			newInfo.CacheEnabled = true
		else
			newInfo.CacheEnabled = false
		end
		/*
		if IsFeature( request, 'PassingData' )
			newInfo.PassingData = Str.StringToValue( request.PassingData );
		end
		if IsFeature( request, 'CachePrefix' )
			newInfo.CachePrefix = request.CachePrefix
		end
		*/
		if IsFeature( request, 'RFCInputAttributeValue' )
			newInfo.RFCInputAttributeValue = Str.StringToValue( request.RFCInputAttributeValue );
		end
		if IsFeature( request, 'RFCInputCategoryValue' )
			newInfo.RFCInputCategoryValue = Str.StringToValue( request.RFCInputCategoryValue );
		end
		//
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end			
		return rtnval
	end
	
	override function Assoc SubclassAttrEdit2( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response )
		
		Assoc		rtnval, updateInfo = response.data.UpdateInfo
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = true
		
		updateInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( updateInfo, request )
		// Individual params
		if IsFeature( request, 'SAPSystemID' )
			updateInfo.SAPSystemID = request.SAPSystemID
		end
		if IsFeature( request, 'DelimiterDigits' )
			updateInfo.DelimiterDigits = request.DelimiterDigits
		end
		if IsFeature( request, 'DelimiterDecimal' )
			updateInfo.DelimiterDecimal = request.DelimiterDecimal
		end
		if IsFeature( request, 'RFCName' )
			updateInfo.RFCName = request.RFCName
		end
		if IsFeature( request, 'RFCOutputData' )
			updateInfo.RFCOutputData = request.RFCOutputData
		end
		if IsFeature( request, 'RFCInputParam' )
			updateInfo.RFCInputParam = request.RFCInputParam
		end
		if ( IsFeature( request, 'CacheEnabled' )  && request.CacheEnabled == 'on' )
			updateInfo.CacheEnabled = true
		else
			updateInfo.CacheEnabled = false
		end
		/*
		if IsFeature( request, 'PassingData' )
			updateInfo.PassingData = Str.StringToValue( request.PassingData );
		end
		*/
		if IsFeature( request, 'RFCInputAttributeValue' )
			updateInfo.RFCInputAttributeValue = Str.StringToValue( request.RFCInputAttributeValue );
		end
		if IsFeature( request, 'RFCInputCategoryValue' )
			updateInfo.RFCInputCategoryValue = Str.StringToValue( request.RFCInputCategoryValue );
		end
		if IsFeature( request, 'CachePrefix' )
			updateInfo.CachePrefix = request.CachePrefix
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
