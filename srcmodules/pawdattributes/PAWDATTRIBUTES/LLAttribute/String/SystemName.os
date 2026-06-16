package PAWDATTRIBUTES::LLAttribute::String

public object SystemName inherits LLIAPI::LLAttribute::StringField
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringAttrSystemNameXLATEMsg]
	override	Integer	fType = 691
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
 		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "Length", IntegerType, TRUE, 350 } )
		defSpecs	= List.SetAdd( defSpecs, { "DisplayLen", IntegerType, TRUE, 350 } )
		defSpecs	= List.SetAdd( defSpecs, { "RenameDocumentClassification", IntegerType, TRUE, -1 } )
		defSpecs	= List.SetAdd( defSpecs, { "MinimumNumberDigits", IntegerType, TRUE, 4 } ) 
		defSpecs	= List.SetAdd( defSpecs, { "NoRenameDocumentClassification", IntegerType, TRUE, -1 } )
		defSpecs	= List.SetAdd( defSpecs, { "Rule", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "Template", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "DocRenameTemplate", StringType, TRUE, "" } )
		defSpecs	= List.SetAdd( defSpecs, { "RenameDocument", BooleanType, TRUE, false } )
		defSpecs	= List.SetAdd( defSpecs, { "AlwaysEdit", BooleanType, TRUE, false } )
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
		if IsFeature( request, 'MinimumNumberDigits' )
			defAssoc.MinimumNumberDigits = (Type(request.MinimumNumberDigits)==IntegerType)?
							request.MinimumNumberDigits:
								str.stringToInteger( request.MinimumNumberDigits )
		else
			defAssoc.MinimumNumberDigits = 4
		end
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 150
		end		
		if IsFeature( request, 'AttrDisplayLen' )
			defAssoc.DisplayLen = request.AttrDisplayLen
		else
			defAssoc.DisplayLen = 150
		end	
		if IsFeature( request, 'RenameDocumentClassification' )
			defAssoc.RenameDocumentClassification = ( Type(request.RenameDocumentClassification) == StringType )?Str.StringToValue( request.RenameDocumentClassification ):request.RenameDocumentClassification
		else
			defAssoc.RenameDocumentClassification = -1
		end	
		if IsFeature( request, 'NoRenameDocumentClassification' )
			defAssoc.NoRenameDocumentClassification = ( Type(request.NoRenameDocumentClassification) == StringType )?Str.StringToValue( request.NoRenameDocumentClassification ):request.NoRenameDocumentClassification
		else
			defAssoc.NoRenameDocumentClassification = -1
		end	
		if IsFeature( request, 'Rule' )
			defAssoc.Rule = request.Rule
		else
			defAssoc.Rule = "[]"
		end
		if IsFeature( request, 'Template' )
			defAssoc.Template = request.Template
		else
			defAssoc.Template = "[]"
		end		
		if IsFeature( request, 'DocRenameTemplate' )
			defAssoc.DocRenameTemplate = request.DocRenameTemplate
		else
			defAssoc.DocRenameTemplate = "[]"
		end	
		if IsFeature( request, 'RenameDocument' )
			if( request.RenameDocument == 'on' )
				defAssoc.RenameDocument = true
			else
				defAssoc.RenameDocument = false
			end
		else
			defAssoc.RenameDocument = false
		end
		if IsFeature( request, 'AlwaysEdit' )
			if( request.RenameDocument == 'on' )
				defAssoc.AlwaysEdit = true
			else
				defAssoc.AlwaysEdit = false
			end
		else
			defAssoc.AlwaysEdit = false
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
		
		if IsFeature( request, 'MinimumNumberDigits' )
			defAssoc.MinimumNumberDigits = (Type(request.MinimumNumberDigits)==IntegerType)?
							request.MinimumNumberDigits:
								str.stringToInteger( request.MinimumNumberDigits )
		else
			defAssoc.MinimumNumberDigits = 4
		end
		
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 150
		end
		
		if IsFeature( request, 'AttrDisplayLen' )
			defAssoc.DisplayLen = request.AttrDisplayLen
		else
			defAssoc.DisplayLen = 150
		end
		
		if IsFeature( request, 'RenameDocumentClassification' )
			defAssoc.RenameDocumentClassification = ( Type(request.RenameDocumentClassification) == StringType )?Str.StringToValue( request.RenameDocumentClassification ):request.RenameDocumentClassification
		else
			defAssoc.RenameDocumentClassification = -1
		end
		if IsFeature( request, 'NoRenameDocumentClassification' )
			defAssoc.NoRenameDocumentClassification = ( Type(request.NoRenameDocumentClassification) == StringType )?Str.StringToValue( request.NoRenameDocumentClassification ):request.NoRenameDocumentClassification
		else
			defAssoc.NoRenameDocumentClassification = -1
		end	
		if IsFeature( request, 'Rule' )
			defAssoc.Rule = request.Rule
		else
			defAssoc.Rule = "[]"
		end
		if IsFeature( request, 'Template' )
			defAssoc.Template = request.Template
		else
			defAssoc.Template = "[]"
		end	
		if IsFeature( request, 'DocRenameTemplate' )
			defAssoc.DocRenameTemplate = request.DocRenameTemplate
		else
			defAssoc.DocRenameTemplate = "[]"
		end
		if IsFeature( request, 'RenameDocument' )
			if( request.RenameDocument == 'on' )
				defAssoc.RenameDocument = true
			else
				defAssoc.RenameDocument = false
			end
		else
			defAssoc.RenameDocument = false
		end
		if IsFeature( request, 'AlwaysEdit' )
			if( request.RenameDocument == 'on' )
				defAssoc.AlwaysEdit = true
			else
				defAssoc.AlwaysEdit = false
			end
		else
			defAssoc.AlwaysEdit = false
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end