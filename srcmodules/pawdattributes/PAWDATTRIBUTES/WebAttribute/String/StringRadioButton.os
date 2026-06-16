package PAWDATTRIBUTES::WebAttribute::String

public object StringRadioButton inherits WEBATTRIBUTE::WebAttribute::StringField::StringPopup
	override	Boolean	fEnabled = TRUE
	public		String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringRadioAttrAttrXLATEMsg]
	override	Integer	fType = 653
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_string_radio_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_string_radio_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_string_radio.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_string_radio.html'
	
	override function Assoc SubclassAttrCreate2( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response )
		
		Assoc		callrtn, rtnval, newInfo = response.data.NewInfo
		Dynamic		apiError
		String		errMsg
		Boolean		ok = true
		
		newInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( newInfo, request )
		
		if IsFeature( request, 'validValues' )
			callrtn = $LLIAPI.AttrUtil.TextToValidValues( request.validValues, STRINGTYPE )
			if callrtn.OK
				newInfo.ValidValues = callrtn.ValidValues
			else
				ok = FALSE
				errMsg = callrtn.ErrMsg
				apiError = callrtn.ApiError
			end
		end
		
		if IsFeature( request, 'LabelExtension' )
			newInfo.LabelExtension = request.LabelExtension
		else
			newInfo.LabelExtension = ""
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
		
		Assoc		callrtn, rtnval, updateInfo = response.data.UpdateInfo
		Dynamic		apiError
		String		errMsg
		Boolean		ok = true
		
		updateInfo	= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( updateInfo, request )
		
		if IsFeature( request, 'validValues' )
			callrtn = $LLIAPI.AttrUtil.TextToValidValues( request.validValues, STRINGTYPE )
			if callrtn.OK
				updateInfo.ValidValues = callrtn.ValidValues
			else
				ok = false
				errMsg = callrtn.ErrMsg
				apiError = callrtn.ApiError
			end
		end
		if IsFeature( request, 'ValueIndicatingExtension' )
			updateInfo.ValueIndicatingExtension = request.ValueIndicatingExtension
		else
			updateInfo.ValueIndicatingExtension = ""
		end
		if IsFeature( request, 'LabelExtension' )
			updateInfo.LabelExtension = request.LabelExtension
		else
			updateInfo.LabelExtension = ""
		end
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		return rtnval
	end
end
