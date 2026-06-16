package PAWDATTRIBUTES::MetaData::FacetMetadataType::Attrs

public object DateField inherits PAWDATTRIBUTES::MetaData::FacetMetadataType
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
end