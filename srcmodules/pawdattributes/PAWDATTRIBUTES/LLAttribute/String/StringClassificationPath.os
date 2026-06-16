package PAWDATTRIBUTES::LLAttribute::String

public object StringClassificationPath inherits LLIAPI::LLAttribute::StringField::StringMultiLine
	
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringClassificationPathAttrXLATEMsg]
	override	Integer	fType = 652
	
	override function List DefSpecsSubclass()
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "AllowedAll", BooleanType, TRUE, false } )
		defSpecs	= List.SetAdd( defSpecs, { "settingsForClassAllow", StringType, TRUE, "[]" } )
		specs		= defSpecs
		return specs
	end
	
	override function Assoc DefNewSubclass( \
		Object		prgCtx, \
		Assoc		newInfo )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Assoc		defAssoc = newInfo.DefAssoc
		Boolean		ok = TRUE
		Dynamic		request = newInfo.Request
		
		defAssoc = $PAWDATTRIBUTES.AttrPrivateUtils.ComDefNewUpdateSubclass( defAssoc, newInfo )
		
		if IsFeature( request, 'AllowedAll' )
			defAssoc.AllowedAll =  true
		else
			defAssoc.AllowedAll = false
		end
		
		if IsFeature( request, 'settingsForClassAllow' )
			defAssoc.settingsForClassAllow = request.settingsForClassAllow
		else
			defAssoc.settingsForClassAllow = "[]"
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override function Assoc DefUpdateSubclass( \
		Object		prgCtx, \
		Assoc		updateInfo )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Assoc		defAssoc = updateInfo.DefAssoc
		Boolean		ok = TRUE
		Dynamic		request = updateInfo.Request
		
		defAssoc = $PAWDATTRIBUTES.AttrPrivateUtils.ComDefNewUpdateSubclass( defAssoc, updateInfo )
		
		if IsFeature( request, 'AllowedAll' )
			defAssoc.AllowedAll =  true
		else
			defAssoc.AllowedAll = false
		end
		
		if IsFeature( request, 'settingsForClassAllow' )
			defAssoc.settingsForClassAllow = request.settingsForClassAllow
		else
			defAssoc.settingsForClassAllow = "[]"
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end
