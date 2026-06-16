package PAWDATTRIBUTES::MetaData::ColumnMetaDataSource::Attrs

public object SAPManualSelectStringField inherits PAWDATTRIBUTES::MetaData::ColumnMetaDataSource
	override	Boolean	fEnabled = true
	override	Integer	fType = 680
	
	function Assoc test
		
		String		errMsg
		Dynamic		apiError, checkVal
		
		//scheduler.debugbreak()
		
		Integer		minDataID = 0
		Integer		maxDataID = 66809
		DAPINODE	column
		Object prgCtx = $RecMan.RIMSUtils._GetPrgCtx()
		
		checkVal = DAPI.GetNodeByID( prgCtx.DSession().fSession, 84887 )
		
		if( IsNotError( checkVal ) )
			
			column = checkVal
		end
		
		String		query		= ._GetSQLQuery( prgCtx )
		Object		llnode		= $LLIAPI.LLNodeSubsystem.GetItem( $TypeColumn )
		Boolean		ok			= true
		
		checkVal = llnode.PopulateColumnTableFromSQL( prgCtx,
													column,
													query,
													{ 66809, 14, minDataID, maxDataID } )
		
		if ( checkVal.OK == false )
			
			ok = false
			errMsg = checkVal.ErrMsg
			apiError = checkVal.ApiError
			
		end
		
		return Assoc{
				'ok': ok,
				'errMsg': errMsg,
				'apiError': apiError }
	end
	
	override function String _GetSQLQuery( Object prgCtx )
		
		String		query
		
		query = "SELECT att.ID DataID, att.ValStr ColumnValue " +
				"FROM LLAttrData att, DTree dt " +
				"WHERE att.ID = dt.DataID " +
				"AND ( " +
					"( dt.Major IS NULL AND att.VerNum = dt.VersionNum ) " +
					"OR ( dt.Major IS NOT NULL AND att.VerNum = dt.Major ) " +
					"OR ( att.VerNum = 0 ) ) " +	// Attributes for Compound Documents always have version 0
				"AND DefID = :A1 " +
				"AND AttrID = :A2 " +
				"AND att.ValLong IS NOT NULL " +
				"AND att.ID BETWEEN :A3 AND :A4 " +
				"AND att.EntryNum = 1"
		
		return query
	end
	
	override function Frame New(
		String	prefix,
		Integer	catID,
		String	catName,
		Integer	attID,
		String	attName,
		String	setName = Undefined )
		
		Frame	instance	= Frame.New( { this } )
		
		instance.fEnabled = true
		instance.fName = Str.Format( "%1_%2", catID, attID )
		instance.fDatabaseIdentifier = Str.Format( "att_%1_%2", ._EncodeID( catID ), ._EncodeID( attID ) )
		instance.fCatID = catID
		instance.fAttID = attID
		
		if ( IsDefined( setName ) )
			
			instance.fDisplayName = Str.Format( "%1: %2:%3:%4", prefix, catName, setName, attName )
		else
			
			instance.fDisplayName = Str.Format( "%1: %2:%3", prefix, catName, attName )
		end
		
		instance.fInheritedPermID = catID
		return instance
	end
	
	override function Assoc PopulateColumnTable(
		Object		prgCtx,
		DAPINODE	column,
		Integer		minDataID,
		Integer		maxDataID )
		
		String		errMsg, query = ._GetSQLQuery( prgCtx )
		Dynamic		apiError, checkVal
		Object		llnode		= $LLIAPI.LLNodeSubsystem.GetItem( $TypeColumn )
		Boolean		ok			= true
		
		checkVal = llnode.PopulateColumnTableFromSQL( prgCtx,
													column,
													query,
													{ .fCatID, .fAttID, minDataID, maxDataID } )
		
		if ( checkVal.OK == false )
			
			ok = false
			errMsg = checkVal.ErrMsg
			apiError = checkVal.ApiError
			
		end
		
		return Assoc{
				'ok': ok,
				'errMsg': errMsg,
				'apiError': apiError }
	end
	/**
	* Get a ColumnMetadataType object associated with this data source.
	*
	* @return {Object}
	*/
	override function Object GetDataType()
		
		return $LLIAPI.ColumnMetadataTypeSubsystem.GetItem( .fType )
		
	end
	/**
	* Register the data source with the CategoryColumnMetadataSourceSubsystem.
	*/
	override function Void __Init()
		
		if ( .fEnabled )
			
			$LLIAPI.CategoryColumnMetadataSourceTypes.RegisterItem( OS.NewTemp( this ), .fType ) 
		
		end
	end
end
