package PAWDATTRIBUTES::LLAttribute

public object #'Date'# inherits LLIAPI::LLAttribute::#'Date'#
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdDateAttrAttrXLATEMsg]
	override	Integer	fType = 630
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "TimeField", BooleanType, TRUE, FALSE } )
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
		
		if IsFeature( newInfo, 'TimeField' )
			defAssoc.TimeField = newInfo.TimeField
		else
			defAssoc.TimeField = FALSE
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
		
		if IsFeature( updateInfo, 'TimeField' )
			defAssoc.TimeField = updateInfo.TimeField
		else
			defAssoc.TimeField = FALSE
		end		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		return rtnval
	end
end