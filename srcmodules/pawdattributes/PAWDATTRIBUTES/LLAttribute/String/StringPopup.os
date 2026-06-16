package PAWDATTRIBUTES::LLAttribute::String

public object StringPopup inherits LLIAPI::LLAttribute::StringField::StringPopup
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringPopUpAttrXLATEMsg]
	override	Integer	fType = 616
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "ValidValues", ListType, FALSE } )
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
			
		defAssoc = $PAWDATTRIBUTES.AttrPrivateUtils.ComDefNewUpdateSubclass( defAssoc, newInfo )
		
		if IsFeature( newInfo, 'ValidValues' )
			defAssoc.ValidValues = newInfo.ValidValues
		else
			defAssoc.ValidValues = {}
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
		
		defAssoc = $PAWDATTRIBUTES.AttrPrivateUtils.ComDefNewUpdateSubclass( defAssoc, updateInfo )
		
		if IsFeature( updateInfo, 'ValidValues' )
			defAssoc.ValidValues = updateInfo.ValidValues
		else
			defAssoc.ValidValues = {}
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end