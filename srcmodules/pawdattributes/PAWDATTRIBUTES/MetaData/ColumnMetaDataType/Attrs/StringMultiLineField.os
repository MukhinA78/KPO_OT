package PAWDATTRIBUTES::MetaData::ColumnMetaDataType::Attrs

public object StringMultiLineField inherits PAWDATTRIBUTES::MetaData::ColumnMetaDataType
	
	override	Boolean	fEnabled = true
	override	Integer	fType = 651
	override	Integer	fDataType = 651 //-1
	
	override function Assoc GetDisplayValue( Object	prgCtx, Dynamic	value )
		
		String		errMsg, displayValue = Undefined
		Assoc		rtnVal
		Boolean		ok 	= true
		
		if ( Type( value ) == IntegerType )	
			displayValue = Str.ValueToString( value )
		elseif ( Type( value ) == StringType )
			displayValue = value
		elseif IsUndefined(value)
			displayValue = ''
		end
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue
		
		return rtnVal
	end
end