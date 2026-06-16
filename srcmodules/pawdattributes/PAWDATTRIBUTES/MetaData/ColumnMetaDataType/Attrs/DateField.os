package PAWDATTRIBUTES::MetaData::ColumnMetaDataType::Attrs

public object DateField inherits LLIAPI::MetadataType::ColumnMetadataType::DateType
	
	override	Boolean	fEnabled = True
	override	Integer	fType = 630
	override	Integer	fDataType = 630 //-7
	
	override function Dynamic ConvertValueToDBValue( Dynamic	value )
		
		if ( Type( value ) == DateType )
			value =  Date.DateToString( value, '%Y%m%d' )
		elseif ( Type( value ) == StringType )
			value = value
		else
			value = Undefined
		end
		return value
	end	
	
	override function Assoc GetDisplayValue( Object		prgCtx, Dynamic		value )
		
		String		errMsg, displayValue = Undefined
		Assoc		rtnVal
		Boolean		ok 	= TRUE
		Date		dateValue
		
		if ( Type( value ) == IntegerType )
			dateValue = dateValue = Date.StringToDate( Str.ValueToString( value ), "%Y%m%d" )
			if ( IsDefined( dateValue ) )
				displayValue = Date.DateToString( dateValue, $Kernel.SystemPreferences.GetPrefLocale( "shortDateFormat" ) )
			end
		elseif ( Type( value ) == StringType )
			dateValue = Date.StringToDate( value , "%Y%m%d" )
			if ( IsDefined( dateValue ) )
				displayValue = Date.DateToString( dateValue, $Kernel.SystemPreferences.GetPrefLocale( "shortDateFormat" ) )
			end
		elseif ( Type( value ) == DateType )
			displayValue = Date.DateToString( value, $Kernel.SystemPreferences.GetPrefLocale( "shortDateFormat" ) )
		elseif IsUndefined( value )
			displayValue = ''
		end
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue
		return rtnVal
	end
end