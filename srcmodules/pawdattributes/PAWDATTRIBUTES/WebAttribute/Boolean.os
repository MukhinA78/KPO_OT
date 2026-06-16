package PAWDATTRIBUTES::WebAttribute

public object #'Boolean'# inherits WEBATTRIBUTE::WebAttribute::#'Boolean'#
	override	Boolean	fEnabled = TRUE 
	public		String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdBooleanAttrXLATEMsg]
	override	Integer	fType = 670
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_boolean_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_boolean_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_boolean.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_boolean.html'
	
	override function Assoc GetValueFromRequest( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response, \
		Assoc		defAssoc, \
		String		fieldName, \
		Assoc		valueAssoc )
		
		Assoc		rtnval
		String		errMsg
		Boolean		value, ok = TRUE
		
		if IsFeature( request, fieldName ) && IsDefined( request.(fieldName) )
			value = TRUE
		else
			value = FALSE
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
		
		updateInfo	= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( updateInfo, request )
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end
