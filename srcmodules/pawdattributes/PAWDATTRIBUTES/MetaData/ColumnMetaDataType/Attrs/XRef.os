package PAWDATTRIBUTES::MetaData::ColumnMetaDataType::Attrs

public object XRef inherits PAWDATTRIBUTES::MetaData::ColumnMetaDataType
	override	Boolean	fEnabled = True
	override	Integer	fType = 710
	override	Integer	fDataType = 710
	
	override function Assoc GetDisplayValue( Object	prgCtx, Dynamic	value ) 
		
		String		errMsg, displayValue = Undefined
		Assoc		rtnVal
		Boolean		ok	= true
		
		if ( Type( value ) == IntegerType )	 
			displayValue = Str.ValueToString( value )
		elseif ( Type( value ) == StringType )
			if( value )
				displayValue = ""
				Dynamic parsedValue = web.fromJSON( value )
				String	realValue = ""
				if( IsNotError( parsedValue ) )
					realValue = Web.ToJSON( parsedValue )
				end
				displayValue = realValue
			else
				displayValue = value
			end	
		elseif IsUndefined(value)
			displayValue = ""
		end
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue
		
		return rtnVal
	end
end