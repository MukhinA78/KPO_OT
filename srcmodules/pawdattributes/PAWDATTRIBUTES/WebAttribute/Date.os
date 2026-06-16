package PAWDATTRIBUTES::WebAttribute

public object #'Date'# inherits WEBATTRIBUTE::WebAttribute::#'Date'#
	override	Boolean	fEnabled = TRUE
	public		String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdDateAttrAttrXLATEMsg]
	override	Integer	fType = 630
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_date_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_date_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_date.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_date.html'
	override	Boolean	fLabelDisplay = false
	
	override function Assoc GetValueFromRequest( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response, \
		Assoc		defAssoc, \
		String		fieldName, \
		Assoc		valueAssoc )
		
		Assoc		rtnval
		Dynamic		val
		
		Date		value = undefined
		String		errMsg, strDirtyFlag = Str.Format( "%1%2", fieldName, "_dirtyFlag" )
		Boolean		ok = true, noChange = undefined, 
					dirtyFlag = IsFeature( request, strDirtyFlag ) ? Str.StringToValue( request.( strDirtyFlag ) ) : true
		
		if IsFeature( request, fieldName ) && dirtyFlag
			val = Str.StringToValue( request.(fieldName) )
			if Type( val ) == DateType
				value = val
				// Making sure that  Enable Time Zone Offset is set to TRUE
				if ( IsFeature( request, "TZOffset" ) && $Kernel.SystemPreferences.GetPrefBoolean( 'dateformats', 'WantTimeZone', FALSE ) )
					//The Time zone offeset should only be add to date-time object. 
					//
					//It should not be calculated for date only object for example date of birth, statutory holidays.
					if ( defAssoc.TimeField == true )
						value = value + request.TZOffset
					end	
				end
			else
				value = undefined
			end
			
		elseif ( IsFeature( request, fieldName ) && !dirtyFlag )
			noChange = true
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			
			rtnval.NoChange = noChange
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
		newInfo.TimeField = RecArray.IsColumn( request, 'TimeField' ) > 0
		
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
		updateInfo.TimeField = RecArray.IsColumn( request, 'TimeField' ) > 0
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		return rtnval
	end
end