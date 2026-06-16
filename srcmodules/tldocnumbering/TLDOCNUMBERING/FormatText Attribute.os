package TLDOCNUMBERING

public object #'FormatText Attribute'# inherits LLIAPI::LLAttribute::StringField

	override	Integer	fDataType = -1
	override	Boolean	fEnabled = TRUE
	override	String	fName = 'Text: Format Field'
	override	Integer	fSearchDisplayType
	override	Integer	fType = 10887
	override	Boolean	fUseRequired = TRUE
	override	Boolean	fUseRows = TRUE
	override	Boolean	fUseShowInSearch = TRUE
	
	override function Assoc DefNewSubclass( \
		Object		prgCtx, \
		Assoc		newInfo )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Assoc		defAssoc = newInfo.DefAssoc
		Boolean		ok = TRUE
		Dynamic		request = newInfo.Request
		
		
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 10
		end
			
		if IsFeature( request, 'Symbol' )
			defAssoc.Symbol = request.Symbol
		else
			defAssoc.Symbol = ''
		end	
		
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end

	
	override function List DefSpecsSubclass()
		
		List	specs
		
		specs = { { "Length", IntegerType, TRUE, 32 } }
					
		return specs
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
		
		
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 10
		end
		
		if IsFeature( request, 'Symbol' )
			defAssoc.Symbol = request.Symbol
		else
			defAssoc.Symbol = ''
		end		
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end

	override script ValueSetSubclass
			
		//	Private method
		//
		//	Overridden this if the value need to be altered or
		//	some some data validation is needed. 
		//
		//	Parameters:
		//
		//		prgCtx			The PrgSession object.
		//		defAssoc		The definition assoc of a specific attribute.
		//		dataAssoc		The data assoc of a specific attribute.
		//		value			The value to be set.
		//		index			The index of the value entry in the value list (default
		//						to 1 for for getting the first one in the list).
		//							
		//	Return an assoc:
		//
		//		OK			TRUE if ok.
		//		ErrMsg		Application error message if not ok.
		//		ApiError	Error returned by API if not ok.
		//
		//		Value		The value to be set.
		
		function Assoc ValueSetSubclass( \
			Object		prgCtx, \
			Assoc		defAssoc, \
			Assoc		dataAssoc, \
			Dynamic		value, \
			Integer		index )
			
			Assoc		rtnval
			Dynamic		apiError
			String		errMsg
			
			Boolean		ok = TRUE
			
			
			String 		sym = defAssoc.Symbol
			Integer		totalLen = defAssoc.Length
			
			value = Aggregate( value, sym, totalLen )
			
				
			if IsUndefined( rtnval.OK )
				rtnval.OK = ok
				rtnval.ErrMsg = errMsg
				rtnval.ApiError = apiError
				
				rtnval.Value = value
			end
			
			return rtnval
		end
		
		function String Aggregate( String value, String sym, Integer totalLen )
			
			String ret
			Integer len
			
			if ( totalLen > 0 )
			
				len = Str.ByteLength( value )
				
				if (len < totalLen)
					
					ret = Str.Format("%1%2", Str.Set(totalLen - len, sym), value)	
					
				else
					ret = value
				end
			else
				ret = value
			end
			
			return ret
		end
	endscript
end
