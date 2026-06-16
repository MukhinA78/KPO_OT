package PAWDATTRIBUTES::WebAttribute

public object SAPManualSelectStringField inherits WEBATTRIBUTE::WebAttribute::StringField::StringMultiLine
	override	Boolean	fEnabled = TRUE
				String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringSAPManualSelectXLATEMsg]
	override	Integer	fType = 680
	override	String	fAttrCreateHTML = 'attrs/pawdattributes_sap_manual_select_edit.html'
	override	String	fAttrEditHTML = 'attrs/pawdattributes_sap_manual_select_edit.html'
	override	String	fAttrPainterHTML = 'attrs/pawdattributes_sap_manual_select.html'
	override	String	fAttrRunTimeHTML = 'attrs/pawdattributes_sap_manual_select.html'
	override	Boolean	fLabelValignTop = true
	override	List	fPrototypeSubclassAttrCreate = {}
	override	List	fPrototypeSubclassAttrCreate2 = { '__LL_CheckPost__' }
	override	List	fPrototypeSubclassAttrEdit = {}		
	override	List	fPrototypeSubclassAttrEdit2 = { '__LL_CheckPost__' }
	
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
		
		Assoc		rtnval, newInfo = response.data.NewInfo
		Dynamic		apiError
		String		errMsg
		Boolean		ok = true
		
		newInfo		= $PAWDATTRIBUTES.AttrPrivateUtils.comDefSubclassAttrCreate2( newInfo, request )
		// Individual params
		if IsFeature( request, 'SAPSystemID' )
			newInfo.SAPSystemID = request.SAPSystemID
		end
		if IsFeature( request, 'RFCName' )
			newInfo.RFCName = request.RFCName
		end
		if IsFeature( request, 'RFCOutputParam' )
			newInfo.RFCOutputParam = request.RFCOutputParam
		end
		if IsFeature( request, 'RFCInputParam' )
			newInfo.RFCInputParam = request.RFCInputParam
		end
		if IsFeature( request, 'DataMapping' )
			newInfo.DataMapping = request.DataMapping
		end
		if IsFeature( request, 'RFCInputAttributeValue' )
			newInfo.RFCInputAttributeValue = Str.StringToValue( request.RFCInputAttributeValue );
		end
		if IsFeature( request, 'RFCInputCategoryValue' )
			newInfo.RFCInputCategoryValue = Str.StringToValue( request.RFCInputCategoryValue );
		end
		newInfo.locationCurrentObj = RecArray.IsColumn( request, 'locationCurrentObj' ) > 0
		newInfo.locationCurrentBWS = RecArray.IsColumn( request, 'locationCurrentBWS' ) > 0
		//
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
		// Individual params
		if IsFeature( request, 'SAPSystemID' )
			updateInfo.SAPSystemID = request.SAPSystemID
		end
		if IsFeature( request, 'RFCName' )
			updateInfo.RFCName = request.RFCName
		end
		if IsFeature( request, 'RFCOutputParam' )
			updateInfo.RFCOutputParam = request.RFCOutputParam
		end
		if IsFeature( request, 'RFCInputParam' )
			updateInfo.RFCInputParam = request.RFCInputParam
		end
		if IsFeature( request, 'DataMapping' )
			updateInfo.DataMapping = request.DataMapping
		end
		if IsFeature( request, 'RFCInputAttributeValue' )
			updateInfo.RFCInputAttributeValue = Str.StringToValue( request.RFCInputAttributeValue );
		end
		if IsFeature( request, 'RFCInputCategoryValue' )
			updateInfo.RFCInputCategoryValue = Str.StringToValue( request.RFCInputCategoryValue );
		end
		updateInfo.locationCurrentObj = RecArray.IsColumn( request, 'locationCurrentObj' ) > 0
		updateInfo.locationCurrentBWS = RecArray.IsColumn( request, 'locationCurrentBWS' ) > 0
		//
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override script #'0 Setup'#
		
		.fAttrCreateHTML = 'attrs/pawdattributes_sap_manual_select_edit.html'
		.fAttrEditHTML = 'attrs/pawdattributes_sap_manual_select_edit.html'
		.fAttrPainterHTML = 'attrs/pawdattributes_sap_manual_select.html'
		.fAttrRunTimeHTML = 'attrs/pawdattributes_sap_manual_select.html'
		
		.fLabelValignTop = true
		.fPrototypeSubclassAttrCreate = \
			{ \
			}
		.fPrototypeSubclassAttrCreate2 = \
			{ \
				$WebDsp.kCheckPost \
			}
		.fPrototypeSubclassAttrEdit = \
			{ \
			}
		.fPrototypeSubclassAttrEdit2 = \
			{ \
				$WebDsp.kCheckPost \
			}
	endscript
end