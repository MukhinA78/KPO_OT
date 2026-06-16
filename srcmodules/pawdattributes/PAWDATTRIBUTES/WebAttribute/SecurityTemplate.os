package PAWDATTRIBUTES::WebAttribute

public object SecurityTemplate inherits WEBATTRIBUTE::WebAttribute::#'Integer'#
	override	Boolean	fEnabled = TRUE
	public		String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdSecurityTemplateAttrXLATEMsg]
	override	Integer	fType = 642
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_security_template_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_security_template_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_security_template.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_security_template.html'
	
	override function Assoc GetValueFromRequest( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response, \
		Assoc		defAssoc, \
		String		fieldName, \
		Assoc		valueAssoc )
		
		Assoc		rtnval
		String		errMsg, tmpStr
		
		Boolean		ok = true
		Integer		value = undefined
		
		if IsFeature( request, fieldName )
			tmpStr = request.( fieldName )
			if Length( tmpStr ) > 0
				value = Str.StringToInteger( tmpStr )
				if IsUndefined( value )
					ok = FALSE
					errMsg = Str.Format( [WebAttribute_ErrMsg.TheValueOfTheAttribute1MustBeAnInteger], defAssoc.DisplayName )
				end
			else
				value = UNDEFINED
			end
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
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end
