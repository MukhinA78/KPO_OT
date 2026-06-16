package PAWDATTRIBUTES::LLAttribute

public object #'Boolean'# inherits LLIAPI::LLAttribute::#'Boolean'#
	override	Boolean	fEnabled = TRUE
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.PawdBooleanAttrXLATEMsg]
	override	Integer	fType = 670
	
	override function List DefSpecsSubclass()
		
		List	specs, defSpecs
		defSpecs	= $PAWDATTRIBUTES.AttrPrivateUtils.ComDefSpecsSubclass();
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
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override function Assoc ValueCheck( Object prgCtx, Assoc defAssoc, Assoc dataAssoc, Dynamic value, Integer index )
		
		Assoc		result	
		Assoc		rtnval	
		Dynamic		apiError
		String		errMsg	
		
		Boolean		ok		 = TRUE
		
		if ( IsDefined( value ) )
			//	The value type must be the same as the data type defined
			//	in this specific attribute object.
			if ( .fDataType != Type( value ) )
				ok = FALSE
				errMsg = [LLIAPI_LLAttrErr.DataTypeIsNotCompatible]
			//	The value must be in the list of valid values.
			elseif ( IsFeature( defAssoc, 'ValidValues' ) && !( value in defAssoc.ValidValues ) )
				ok = FALSE
				errMsg = [LLIAPI_LLAttrErr.ValueIsNotOneOfTheValidValues]
			end
		end
		
		//	Subclass specific data validation.
		
		if ( ok )
			result = .ValueCheckSubclass( prgCtx, defAssoc, dataAssoc, value, index )
			if ( !result.OK )
				rtnval = result
				ok = FALSE
			end
		end
		
		if ( IsUndefined( rtnval.OK ) )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		return rtnval
	end
end