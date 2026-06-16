package TLDOCNUMBERING

public object #'FacetFormatText FacetMetadataType'# inherits LLIAPI::MetadataType::FacetMetadataType
	
	override	Integer	fDataType = 10887
	override	Boolean	fEnabled = True 
	override	Integer	fType = 10887
	
	/**
		* 
		* This should be overridden for each data type.
		* Returns a string Display value of a given Facet
		*
		* @param {Object} prgCtx
		* @param {Assoc} facet
		* @param {Dynamic} value
		*
		* @return {Assoc}
		* @returnFeature {Boolean} OK
		* @returnFeature {String} ErrMsg
		* @returnFeature {String} DisplayValue
		*
		*/
	override function Assoc GetDisplayValue( \
			Object		prgCtx, \
			Assoc		facet, \
			Dynamic		value ) 
		
		String		errMsg, displayValue
		Assoc		rtnVal
			
		Boolean		ok	= true
		if ( Type( value ) == IntegerType )
			
			displayValue = Str.ValueToString( value )
		else
			
			displayValue = value
		end
		
	
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue
		
		return rtnVal
	end
end