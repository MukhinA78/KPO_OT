package PAWDATTRIBUTES::LLAttribute::String

public object StringField inherits LLIAPI::LLAttribute::StringField
	
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringAttrAttrXLATEMsg]
	override	Integer	fType = 650
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "Length", IntegerType, TRUE, 32 } )
		defSpecs	= List.SetAdd( defSpecs, { "DisplayLen", IntegerType, TRUE, 32 } )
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
		
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 32
		end		
		if IsFeature( request, 'AttrDisplayLen' )
			defAssoc.DisplayLen = request.AttrDisplayLen
		else
			defAssoc.DisplayLen = 32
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
		
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 32
		end
		
		if IsFeature( request, 'AttrDisplayLen' )
			defAssoc.DisplayLen = request.AttrDisplayLen
		else
			defAssoc.DisplayLen = 32
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end
