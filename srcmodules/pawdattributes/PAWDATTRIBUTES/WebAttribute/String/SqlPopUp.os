package PAWDATTRIBUTES::WebAttribute::String

public object SqlPopUp inherits WEBATTRIBUTE::WebAttribute::StringField
	override	Boolean	fEnabled = TRUE
				String	fName = [PAWDATTRIBUTES_HTML_LABEL.PopUpSelectXLATEMsg]
	override	Integer	fType = 631
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_sql_puopup_select_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_sql_puopup_select_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_sql_puopup_select.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_sql_puopup_select.html'
	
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
				value = UNDEFINED
			end
		end
		
		if ( IsDefined( defAssoc.Length ) && Length( value ) > defAssoc.Length )
			ok = false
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
		if IsFeature( request, 'Query' )
			newInfo.Query = request.Query
		end
		if IsFeature( request, 'ManualEntryAllowed' )
			newInfo.ManualEntryAllowed = request.ManualEntryAllowed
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
		if IsFeature( request, 'Query' )
			updateInfo.Query = request.Query
		end
		if IsFeature( request, 'ManualEntryAllowed' )
			updateInfo.ManualEntryAllowed = request.ManualEntryAllowed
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