package PAWDATTRIBUTES::LLAttribute

public object DocumentLinkInteger inherits LLIAPI::LLAttribute::#'Integer'#
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdLinkDocumentIntegerAttrAttrXLATEMsg]
	override	Integer	fType = 641
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "attrsForSearch", StringType, TRUE, "[]" } )
		defSpecs	= List.SetAdd( defSpecs, { "attrsForDisplayed", StringType, TRUE, "[]" } )
		defSpecs	= List.SetAdd( defSpecs, { "withVersions", BooleanType, TRUE, false } )
		defSpecs	= List.SetAdd( defSpecs, { "makeCrossLink", BooleanType, TRUE, false } )
		defSpecs	= List.SetAdd( defSpecs, { "parentClassifications", IntegerType, TRUE, -1 } )
		defSpecs	= List.SetAdd( defSpecs, { "defaultParentID", IntegerType, TRUE, -1 } )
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
		
		if IsFeature( request, 'attrsForDisplayed' )
			defAssoc.attrsForDisplayed = request.attrsForDisplayed
		else
			defAssoc.attrsForDisplayed = "[]"
		end
		
		if IsFeature( request, 'attrsForSearch' )
			defAssoc.attrsForSearch = request.attrsForSearch
		else
			defAssoc.attrsForSearch = "[]"
		end
		
		if IsFeature( request, 'withVersions' )
			defAssoc.withVersions =  ( Type( request.withVersions ) == StringTYpe )? Str.StringToValue( request.withVersions ) : request.withVersions
		else
			defAssoc.withVersions = false
		end
		
		if IsFeature( request, 'makeCrossLink' )
			defAssoc.makeCrossLink =  ( Type( request.makeCrossLink ) == StringType )? Str.StringToValue( request.makeCrossLink ) : request.makeCrossLink
		else
			defAssoc.makeCrossLink = false
		end
		
		if IsFeature( request, 'parentClassifications' )
			defAssoc.parentClassifications = ( Type( request.parentClassifications ) == StringTYpe )? Str.StringToValue( request.parentClassifications ) : request.parentClassifications
		else
			defAssoc.parentClassifications = -1
		end
		
		if IsFeature( request, 'defaultParentID' )
			defAssoc.defaultParentID = ( Type( request.defaultParentID ) == StringTYpe )? Str.StringToValue( request.defaultParentID ) : request.defaultParentID
		else
			defAssoc.defaultParentID = -1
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
		if IsFeature( request, 'attrsForDisplayed' )
			defAssoc.attrsForDisplayed = request.attrsForDisplayed
		else
			defAssoc.attrsForDisplayed = "[]"
		end
		if IsFeature( request, 'attrsForSearch' )
			defAssoc.attrsForSearch = request.attrsForSearch
		else
			defAssoc.attrsForSearch = "[]"
		end 
		if IsFeature( request, 'withVersions' )
			defAssoc.withVersions =  ( Type( request.withVersions ) == StringTYpe )? Str.StringToValue( request.withVersions ) : request.withVersions
		else
			defAssoc.withVersions = false
		end
		if IsFeature( request, 'makeCrossLink' )
			defAssoc.makeCrossLink =  ( Type( request.makeCrossLink ) == StringTYpe )? Str.StringToValue( request.makeCrossLink ) : request.makeCrossLink
		else
			defAssoc.makeCrossLink = false
		end
		if IsFeature( request, 'parentClassifications' )
			defAssoc.parentClassifications = ( Type( request.parentClassifications ) == StringTYpe )? Str.StringToValue( request.parentClassifications ) : request.parentClassifications
		else
			defAssoc.parentClassifications = -1
		end
		
		if IsFeature( request, 'defaultParentID' )
			defAssoc.defaultParentID = ( Type( request.defaultParentID ) == StringTYpe )? Str.StringToValue( request.defaultParentID ) : request.defaultParentID
		else
			defAssoc.defaultParentID = -1
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end
