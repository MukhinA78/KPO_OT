package PAWDATTRIBUTES::WebAttribute

public object UserOfGroup inherits WEBATTRIBUTE::WebAttribute::User
	override	Boolean	fEnabled = TRUE
				String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdUserOfGroupAttrXLATEMsg]
	override	Integer	fType = 614
	override	String	fAttrCreateHTML = 'attrs\pawdattributes_userofgroup_edit.html'
	override	String	fAttrEditHTML = 'attrs\pawdattributes_userofgroup_edit.html'
	override	String	fAttrPainterHTML = 'attrs\pawdattributes_userofgroup.html'
	override	String	fAttrRunTimeHTML = 'attrs\pawdattributes_userofgroup.html'
	
	override function Assoc SubclassAttrCreate2( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response )
		
		Assoc		rtnval, newInfo = response.data.NewInfo
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = true
		
		newInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( newInfo, request )
		newInfo.selectGroup = Str.StringToValue( (request.selectGroup)?request.selectGroup:request.selectGroup_ID )
		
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
		
		Boolean		ok = TRUE
		
		updateInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( updateInfo, request )
		updateInfo.selectGroup = Str.StringToValue( (request.selectGroup)?request.selectGroup:request.selectGroup_ID )
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override function Assoc GetValueFromRequest( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response, \
		Assoc		defAssoc, \
		String		fieldName, \
		Assoc		valueAssoc )
		
		Assoc		rtnval
		String		errMsg, tmpStr, userID = fieldName + "_ID"
		
		Boolean		ok = TRUE
		Integer		value = undefined
		
		if IsFeature( request, userID )
			
			tmpStr = request.( userID )
			
			if( Length( tmpStr ) > 0 ) 
				value = Str.StringToInteger( tmpStr )
			end
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.Value = value
		end
		
		return rtnval
	end
end
