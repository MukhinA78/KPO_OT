package PAWDATTRIBUTES::WebAttribute::String

public object StringMultiLine inherits WEBATTRIBUTE::WebAttribute::StringField::StringMultiLine

	override	Boolean	fEnabled = TRUE
				String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringMultilineAttrAttrXLATEMsg]
	override	Integer	fType = 651
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_string_multiline_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_string_multiline_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_string_multiline.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_string_multiline.html'
	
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
