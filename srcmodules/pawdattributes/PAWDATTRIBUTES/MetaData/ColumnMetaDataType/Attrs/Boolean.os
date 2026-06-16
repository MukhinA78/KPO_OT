package PAWDATTRIBUTES::MetaData::ColumnMetaDataType::Attrs

public object #'Boolean'# inherits PAWDATTRIBUTES::MetaData::ColumnMetaDataType
	override	Boolean	fEnabled = True
	override	Integer	fType = 670
	override	Integer	fDataType = 670 //5
	override function Assoc GetDisplayValue(\
		Object		prgCtx,\
		Dynamic		value )

		String  errMsg
		Assoc   rtnVal

		Boolean ok = TRUE
		String  displayValue = Undefined


		if ( Type( value ) == IntegerType )

			displayValue = Str.ValueToString( value )

		elseif ( Type( value ) == StringType )

			displayValue = value

		end
		
		if( displayValue == '1')
			displayValue = "<img	src='data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAMAAABEpIrGAAAAV1BMVEVHcEwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACeUznSAAAAHHRSTlMArxzRAu+K9/4olwUSDOZmO91FMrzGdaaAWE/Ubgc2NgAAAPZJREFUOMulU8kWgyAMFJVF6oq45/+/sxUSXmuRQ8uJMPOSIZlk2T/nkURLo5moEoSOA8DR3+J9C+exd3g+ORzknTwNaUInPa5YHB9bTFDEv1FbxPkeFyAQV2u8wIYCgNWOP26m/hAwID44AbXmStrxTQDD/HJzsVBnNAW15aowgSjdA/eRzZGw4wNYrEv8xcfVQQKoKj2Abl5Rw6jFXfgTpVTi5Y+ZEurHV9tBzpkh9pS/OSfI5qLAW9t/dpYY8CXAn2a5EPTVrdS8iICLwbwAExlgVQRczXET0whhaeImMG3SZOeUXI7iflOyamXLnKfXsfxhw59SmCImTcP/pAAAAABJRU5ErkJggg==' width='10' height='10'/>"
		else
			displayValue = ""
		end
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue

		return rtnVal

	end

end