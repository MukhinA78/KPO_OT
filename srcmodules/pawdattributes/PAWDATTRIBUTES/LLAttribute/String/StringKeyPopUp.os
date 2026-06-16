package PAWDATTRIBUTES::LLAttribute::String

public object StringKeyPopUp inherits LLIAPI::LLAttribute::StringField
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.StringKeyPopUpXLATEMsg]
	override	Integer	fType = 632
	override	String	fSearchHTMLComponentSimple = 'attrs\pawdattributes_str_key_puopup_select_simple.html'
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "Length", IntegerType, TRUE, 350 } )
		defSpecs	= List.SetAdd( defSpecs, { "DisplayLen", IntegerType, TRUE, 350 } )
		// Individual params
		defSpecs	= List.SetAdd( defSpecs, { "attrRecordsData", StringType, TRUE, "" } )
		//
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
		// Individual params
		if IsFeature( request, 'attrRecordsData' )
			defAssoc.attrRecordsData = request.attrRecordsData
		else
			defAssoc.attrRecordsData = "[]"
		end
		//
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
		// Individual params
		if IsFeature( request, 'attrRecordsData' )
			defAssoc.attrRecordsData = request.attrRecordsData
		else
			defAssoc.attrRecordsData = "[]"
		end
		//
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override function Assoc SearchInfoGetSubclass( \
		Object		prgCtx, \
		Assoc		defAssoc, \
		Assoc		options )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
	
		Assoc		info	= options.SearchInfo
		Boolean		ok		= TRUE
		
		info.attrRecordsData = defAssoc.attrRecordsData
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	/*
	 * Returns the HTML file to use when rendering this attribute on Simple Search / Custom View Search pages.
	 * 
	 * @param	{Object}	prgCtx				A program context for DB access
	 * @param	{Dynamic}	request				The current request.
	 * 
	 * @return	{Assoc}		retVal
	 * @returnFeature {Boolean}	ok				TRUE if there were no errors, FALSE otherwise.
	 * @returnFeature {String}	errMsg			An error message, if applicable.
	 * @returnFeature {Dynamic}	apiError		An API error, is applicable.
	 * @returnFeature {String}	HTMLComponent	The HTML Component to use.
	 */
	override function Assoc SearchGetHTMLComponentSimple(
		Object	prgCtx,
		Dynamic	request )
		
		Assoc	retVal = Assoc{ 'ok':TRUE, 'errMsg':'', 'apiError':Undefined, 'HTMLComponent':'' }
		String	HTMLPrefix = $Kernel.ModuleSubsystem.GetItem( "pawdattributes" ).HTMLPrefix()
		retVal.HTMLComponent = HTMLPrefix + .fSearchHTMLComponentSimple
		
		return	retVal
	end
end