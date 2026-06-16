package PAWDATTRIBUTES::WebAttribute

public object DocumentLinkInteger inherits WEBATTRIBUTE::WebAttribute::#'Integer'#
	override	Boolean	fEnabled = TRUE
	public		String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdLinkDocumentIntegerAttrAttrXLATEMsg]
	override	Integer	fType = 641
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_doclink_integer_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_doclink_integer_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_doclink_integer.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_doclink_integer.html'
	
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
				value = undefined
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
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = TRUE
		Assoc		newInfo = response.data.NewInfo
		
		newInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( newInfo, request )
		if IsFeature( request, 'attrsForDisplayed' )
			newInfo.attrsForDisplayed = request.attrsForDisplayed
		end
		if IsFeature( request, 'attrsForSearch' )
			newInfo.attrsForSearch = request.attrsForSearch
		end 
		if IsFeature( request, 'withVersions' )
			newInfo.withVersions =  ( Type( request.withVersions ) == StringType )? Str.StringToValue( request.withVersions ) : request.withVersions
		end
		if IsFeature( request, 'makeCrossLink' )
			newInfo.makeCrossLink =  ( Type( request.makeCrossLink ) == StringType )? Str.StringToValue( request.makeCrossLink ) : request.makeCrossLink
		end
		if IsFeature( request, 'parentClassifications' )
			newInfo.parentClassifications = ( Type( request.parentClassifications ) == StringTYpe )? Str.StringToValue( request.parentClassifications ) : request.parentClassifications
		end
		
		if IsFeature( request, 'defaultParentID' )
			newInfo.defaultParentID = ( Type( request.defaultParentID ) == StringTYpe )? Str.StringToValue( request.defaultParentID ) : request.defaultParentID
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
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = TRUE
		Assoc		updateInfo = response.data.UpdateInfo
		
		updateInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( updateInfo, request )
		if IsFeature( request, 'attrsForDisplayed' )
			updateInfo.attrsForDisplayed = request.attrsForDisplayed
		end
		if IsFeature( request, 'attrsForSearch' )
			updateInfo.attrsForSearch = request.attrsForSearch
		end 
		if IsFeature( request, 'withVersions' )
			updateInfo.withVersions = ( Type( request.withVersions ) == StringType )? Str.StringToValue( request.withVersions ) : request.withVersions
		end
		if IsFeature( request, 'makeCrossLink' )
			updateInfo.makeCrossLink = ( Type( request.makeCrossLink ) == StringType )? Str.StringToValue( request.makeCrossLink ) : request.makeCrossLink
		end
		if IsFeature( request, 'parentClassifications' )
			updateInfo.parentClassifications = ( Type( request.parentClassifications ) == StringTYpe )? Str.StringToValue( request.parentClassifications ) : request.parentClassifications
		end
		if IsFeature( request, 'defaultParentID' )
			updateInfo.defaultParentID = ( Type( request.defaultParentID ) == StringTYpe )? Str.StringToValue( request.defaultParentID ) : request.defaultParentID
		end
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end