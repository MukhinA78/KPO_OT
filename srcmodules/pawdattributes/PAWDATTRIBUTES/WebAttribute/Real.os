package PAWDATTRIBUTES::WebAttribute

	/*	Created: 15.05.2018,	Last modified: 15.05.2018
	*	Purpose: The new attribute calculate the value by JavaScript
	*/	
public object #'Real'# inherits WEBATTRIBUTE::WebAttribute::#'Real'#
	override	Boolean	fEnabled = TRUE
	//override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdRealAttrAttrXLATEMsg]
	override	Integer	fType = 10890
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_real_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_real_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_real.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_real.html'
	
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
		Real		value = undefined
		
		if IsFeature( request, fieldName )
			tmpStr = request.( fieldName )
			if tmpStr == 'Infinity'
				tmpStr = '0'
			end
			if Length( tmpStr ) > 0
				value = Str.StringToReal( tmpStr )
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
		
		updateInfo	= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( updateInfo, request )
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end