package PAWDATTRIBUTES::WebAttribute

public object User inherits WEBATTRIBUTE::WebAttribute::User
	override	Boolean	fEnabled = TRUE
				String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdUserAttrXLATEMsg]
	override	Integer	fType = 615
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_user_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_user_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_user.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_user.html'
	
	override function Assoc SubclassAttrCreate2( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response )
		
		Assoc		rtnval, newInfo = response.data.NewInfo
		Dynamic		apiError
		String		errMsg
		Boolean		ok = true
		
		newInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( newInfo, request )
		newInfo.selectGroup = RecArray.IsColumn( request, 'selectGroup' ) > 0
		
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
		updateInfo.selectGroup = RecArray.IsColumn( request, 'selectGroup' ) > 0
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		return rtnval
	end
end