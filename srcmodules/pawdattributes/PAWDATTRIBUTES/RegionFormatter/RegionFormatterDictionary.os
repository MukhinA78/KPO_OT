package PAWDATTRIBUTES::RegionFormatter

public object RegionFormatterDictionary inherits WEBOTCINDEX::RegionFormatter
	
	override	String	fType	= "dictionary"
	override	Boolean	fEnabled = true
	
	override function String GetValue( Object 	prgCtx, \
							  Dynamic	request, \
							  Assoc 	data, \
							  String 	key )
		
		String		retval = ""
		
		if ( Assoc.IsKey( data, key ) )
			retval = str.String( data.( key ) )
		end
		return retval
	end
end