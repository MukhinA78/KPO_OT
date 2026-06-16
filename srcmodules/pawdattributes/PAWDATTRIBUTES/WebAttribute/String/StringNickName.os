package PAWDATTRIBUTES::WebAttribute::String

public object StringNickName inherits WEBATTRIBUTE::WebAttribute::StringField
	public	String	fName = [PAWDATTRIBUTES_HTML_LABEL.AttrNickName]
	override	Integer	fType = 610
	override	Boolean	fEnabled = true
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_string_nickname.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_string_nickname.html'
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_string_nickname_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_string_nickname_edit.html'
	override	List	fPrototypeSubclassAttrCreate2 = { { 'AttrLength', 2, 'The max text length', FALSE }, { 'AttrDisplayLen', 2, 'The display text length', FALSE }, '__LL_CheckPost__' }
	override	List	fPrototypeSubclassAttrEdit2 = { { 'AttrLength', 2, 'The max text length', FALSE }, { 'AttrDisplayLen', 2, 'The display text length', FALSE }, '__LL_CheckPost__' }
	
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
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = TRUE
		Assoc		updateInfo = response.data.UpdateInfo
		
		updateInfo	= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( updateInfo, request )
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end
