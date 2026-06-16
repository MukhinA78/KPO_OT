package TLDOCNUMBERING

public object #'FacetFormatText ColumnMetadataType'# inherits LLIAPI::MetadataType::ColumnMetadataType

	override	Integer	fDataType = 10887
	override	Boolean	fEnabled = True
	override	Integer	fType = 10887
	/**
		* 
		* This should be overridden for each data type.
		* Returns a string Display value of a given Column
		*
		* @param {Object} prgCtx
		* @param {Dynamic} value
		*
		* @return {Assoc}
		* @returnFeature {Boolean} OK
		* @returnFeature {String} ErrMsg
		* @returnFeature {String} DisplayValue		May be undefined if a display value could not be found.
		*
		*/
	override function Assoc GetDisplayValue( \
							Object		prgCtx, \
							Dynamic		value ) 
		
		String		errMsg 
		Assoc		rtnVal
		
		Boolean		ok	= true
		String		displayValue = Undefined
		
		if ( Type( value ) == IntegerType )
			
			displayValue = Str.ValueToString( value )
		
		elseif ( Type( value ) == StringType )
		
			displayValue = value
		end
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue
		
		return rtnVal
	end
end