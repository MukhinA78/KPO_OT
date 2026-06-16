package PAWDATTRIBUTES::MetaData::ColumnMetaDataType::Attrs

public object COrValidityStart inherits PAWDATTRIBUTES::MetaData::ColumnMetaDataType
	override	Boolean	fEnabled = True
	override	Integer	fType = 711
	override	Integer	fDataType = -7
	
	override function Assoc GetDisplayValue( Object		prgCtx, Dynamic		value ) 
		
		String		errMsg, displayValue = Undefined
		Assoc		rtnVal
		Boolean		ok 	= true
		Date		dateValue
		
		if ( Type( value ) == IntegerType )
			dateValue = Date.StringToDate( Str.ValueToString( value ), "%Y%m%d" )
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