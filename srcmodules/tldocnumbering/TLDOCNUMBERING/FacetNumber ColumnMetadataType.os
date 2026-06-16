package TLDOCNUMBERING

public object #'FacetNumber ColumnMetadataType'# inherits LLIAPI::MetadataType::ColumnMetadataType

	override	Integer	fDataType = -1
	override	Boolean	fEnabled = True
	override	Integer	fType = 10888
	Boolean 	fCharSize255 = True
	
	/**
		* This is a wrapper for ConvertValueToDBValue() method. 
		* It provides now the ability to make some decision 
		* based on dataSource definitions ( e.g: String Type column size ).
		* 
		* Converts a given value into a format which will be stored in the
		* database. We are also passing the dataSource. 
		*
		* @param {Dynamic} value
		* @param {Frame} dataSource
		* 
		* @return {Dynamic}
		*/
	override function Dynamic ConvertDataSourceValueToDBValue( \
		Dynamic	value, 
		Frame	dataSource = Undefined )
		
		return .ConvertValueToDBValue( value )
	end

	/**
		* Converts a given value into a format which will be stored in the
		* database.
		*
		* @param {Dynamic} value
		* 
		* @return {Dynamic}
		*/
	override function Dynamic ConvertValueToDBValue( \
		Dynamic	value )
		
		return value
	end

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
			
		Boolean		ok 	= TRUE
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

	/*
		* Get the string used to sort SQL queries by the column.
		*
		* @param {Object} prgCtx		Program session object
		* @param {String} columnName	Name of the database column
		*/
	override function String GetSQLSortString( \
		Object		prgCtx, \
		String		columnName )
		
		return columnName
	end
end
