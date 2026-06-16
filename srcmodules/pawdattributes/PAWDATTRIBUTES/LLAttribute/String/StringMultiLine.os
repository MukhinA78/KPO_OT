package PAWDATTRIBUTES::LLAttribute::String

public object StringMultiLine inherits LLIAPI::LLAttribute::StringField::StringMultiLine

	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringMultilineAttrAttrXLATEMsg]
	override	Integer	fType = 651
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "Rows", IntegerType, TRUE, 3 } )
		defSpecs	= List.SetAdd( defSpecs, { "Columns", IntegerType, TRUE, 32 } )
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
		
		if IsFeature( request, 'AttrRows' )
			defAssoc.Rows = request.AttrRows
		else
			defAssoc.Rows = 3
		end
		
		if IsFeature( request, 'AttrColumns' )
			defAssoc.Columns = request.AttrColumns
		else
			defAssoc.Columns = 32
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
		
		if IsFeature( request, 'AttrRows' )
			defAssoc.Rows = request.AttrRows
		else
			defAssoc.Rows = 3
		end
		
		if IsFeature( request, 'AttrColumns' )
			defAssoc.Columns = request.AttrColumns
		else
			defAssoc.Columns = 32
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end
