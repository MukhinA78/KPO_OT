package PAWDATTRIBUTES::WebAttribute::String

public object StringClassificationPath inherits WEBATTRIBUTE::WebAttribute::StringField::StringMultiLine
	override	Boolean	fEnabled = TRUE
				String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringClassificationPathAttrXLATEMsg]
	override	Integer	fType = 652
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_string_classpath_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_string_classpath_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_string_classpath.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_string_classpath.html'
	
	override function Assoc SubclassAttrCreate2( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response )
		
		Assoc		rtnval, newInfo = response.data.NewInfo
		Dynamic		apiError
		String		errMsg
		Boolean		ok = true
		
		newInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( newInfo, request )
		
		if IsFeature( request, 'settingsForClassAllow' )
			newInfo.settingsForClassAllow = request.settingsForClassAllow
		end
		if IsFeature( request, 'AllowedAll' )
			newInfo.AllowedAll =  "true"
		else
			newInfo.AllowedAll =  "false"
		end
		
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
		
		if IsFeature( request, 'settingsForClassAllow' )
			updateInfo.settingsForClassAllow = request.settingsForClassAllow
		end
		if IsFeature( request, 'AllowedAll' ) 
			updateInfo.AllowedAll = "true"
		else
			updateInfo.AllowedAll = "false"
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end
