package PAWDATTRIBUTES::MetaData::ColumnMetaDataType::Attrs

public object SAPManualSelectStringField inherits PAWDATTRIBUTES::MetaData::ColumnMetaDataType
	
	override	Boolean	fEnabled = true
	override	Integer	fType = 680
	override	Integer	fDataType = -1
	
	override function Assoc GetDisplayValue( Object	prgCtx, Dynamic	value )
		
		String		errMsg, displayValue = Undefined
		Assoc		rtnVal
		Boolean		ok 	= true
		
		if ( Type( value ) == IntegerType )
			displayValue = Str.ValueToString( value )
		elseif ( Type( value ) == StringType )
			if( value )
				displayValue = ""
				Dynamic el, parsedValue = web.fromJSON( value )
				String	realValue = ""
				if( IsNotError( parsedValue ) )
					for el in parsedValue
						if( realValue )
							realValue += ", "
						end
						realValue += el.viewFieldName + " : " + Str.String( el.value )
					end
				end
				displayValue = realValue
			else
				displayValue = value
			end	
		elseif IsUndefined( value )
			displayValue = ""
		end
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.DisplayValue = displayValue
		
		return rtnVal
	end
	
	override function Dynamic ConvertDataSourceValueToDBValue( \
		Dynamic	value, 
		Frame	dataSource = Undefined )
		
		return .ConvertValueToDBValue( value )
	end
	
	override function Dynamic ConvertValueToDBValue( \
		Dynamic	value )
		
		return value
	end
	
	override function String GetSQLSortString( \
		Object		prgCtx, \
		String		columnName )
		
		return columnName
	end
end
