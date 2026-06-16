package PAWDATTRIBUTES::LLAttribute::String

public object StringRadioButton inherits LLIAPI::LLAttribute::StringField::StringPopup
	
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdStringRadioAttrAttrXLATEMsg]
	override	Integer	fType = 653
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass()
		defSpecs	= List.SetAdd( defSpecs, { "ValidValues", ListType, false } )
		defSpecs	= List.SetAdd( defSpecs, { "ValueIndicatingExtension", StringType, true } )
		defSpecs	= List.SetAdd( defSpecs, { "LabelExtension", StringType, true } )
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
		
		if IsFeature( newInfo, 'ValueIndicatingExtension' )
			defAssoc.ValueIndicatingExtension = newInfo.ValueIndicatingExtension
		else
			defAssoc.ValueIndicatingExtension = ""
		end
		
		if IsFeature( newInfo, 'LabelExtension' )
			defAssoc.LabelExtension = newInfo.LabelExtension
		else
			defAssoc.LabelExtension = ""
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
		if IsFeature( updateInfo, 'ValueIndicatingExtension' )
			defAssoc.ValueIndicatingExtension = updateInfo.ValueIndicatingExtension
		else
			defAssoc.ValueIndicatingExtension = ""
		end
		if IsFeature( updateInfo, 'LabelExtension' )
			defAssoc.LabelExtension = updateInfo.LabelExtension
		else
			defAssoc.LabelExtension = ""
		end
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end



	override function Assoc ValueCheck(\
		Object		prgCtx,\
		Assoc		defAssoc,\
		Assoc		dataAssoc,\
		Dynamic		value,\
		Integer		index )
		
		Assoc   result, rtnval
		Dynamic apiError
		String  errMsg
		
		Boolean ok = TRUE
		
		if IsDefined( value )
			
			//	The value type must be the same as the data type defined
			//	in this specific attribute object.
			
			if ( .fDataType != Type( value ) )
				
				ok = FALSE
				errMsg = [LLIAPI_LLAttrErr.DataTypeIsNotCompatible]
			end
		end
		
		//	Subclass specific data validation.
		
		if ok
			
			result = .ValueCheckSubclass( prgCtx, defAssoc, dataAssoc, value, index )
			if !result.OK
				
				rtnval = result
				ok = FALSE
			end
		end
		
		if IsUndefined( rtnval.OK )
			
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end