package PAWDATTRIBUTES::MetaData::ColumnMetaDataType::Attrs

public object UserOfGroup inherits PAWDATTRIBUTES::MetaData::ColumnMetadataType
	
	override	Boolean	fEnabled = True
	override	Integer	fType = 614
	override	Integer	fDataType = 614 //-1
	
	override function Assoc GetDisplayValue( Object	prgCtx, Dynamic	value )
		
		String		errMsg, displayValue = Undefined
		Assoc		rtnVal
		Boolean		ok 	= true
		
		if ( Type( value ) == IntegerType )	
			displayValue = Str.ValueToString( value )
		elseif ( Type( value ) == StringType )
			displayValue = value
		elseif IsUndefined( value )
			displayValue = ''
		end
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue
		
		return rtnVal
	end
	
	override function Dynamic ConvertValueToDBValue( Dynamic	value )
		
		if IsUndefined(value)
			return value
		end
		Object				prgCtx = $RecMan.RIMSUtils._GetPrgCtx()
		Object				dbConnect = prgCtx.fDbConnect
		CAPICONNECT			LLConnect = dbConnect.fConnection
		Dynamic				dbResults, retValue =  value
		
		String query = "SELECT k.LastName + ', ' + k.FirstName + ' (' + k.Name + ')' ColumnValue FROM KUAF k WHERE k.ID = %1"
		query = Str.Format(query, value)
		dbResults = CAPI.Exec( LLConnect, query)
		if !( IsUnDefined( dbResults ) || IsError( dbResults ) ) && ( Length( dbResults ) > 0 )
			retValue = dbResults[1].ColumnValue
		end
		return retValue
	end
end