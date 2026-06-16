package TLDOCNUMBERING

public object #'FacetNumber ColumnMetadataSource'# inherits LLIAPI::MetadataSource::ColumnMetadataSource::CategoryColumnMetadataSource

	override	Boolean	fEnabled = True
	override	Integer	fType = 10888
	Boolean 	fCharSize255 = True
	
	 function Assoc test
		
		String		errMsg
		Dynamic		apiError
		Dynamic		checkVal
		
		//scheduler.debugbreak()
		
		Integer minDataID = 0
		Integer maxDataID = 84887
		DAPINODE column
		
		Object		prgCtx = $RecMan.RIMSUtils._GetPrgCtx()
		
		checkVal = DAPI.GetNodeByID( prgCtx.DSession().fSession, 84887 )
			
		if ( IsNotError( checkVal ) )
			
			column = checkVal
			
		end
		
		String		query		= ._GetSQLQuery( prgCtx )
		Object		llnode		= $LLIAPI.LLNodeSubsystem.GetItem( $TypeColumn )
		Boolean		ok			= TRUE
		
		
		checkVal = llnode.PopulateColumnTableFromSQL( prgCtx,
													column,
													query,
													{ 66809, 19, minDataID, maxDataID } )
		
		if ( checkVal.OK == FALSE )
			
			ok = FALSE
			errMsg = checkVal.ErrMsg
			apiError = checkVal.ApiError
			
		end
		
		return Assoc{
				'ok': ok,
				'errMsg': errMsg,
				'apiError': apiError }
	end
		
	/*
	* Returns an SQL query used to get data to populate the column table.
	*
	* @param {Object} prgCtx
	*
	* @return {String}
	*/
	override function String _GetSQLQuery( Object		prgCtx )
		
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
				"AND att.ValStr IS NOT NULL " +
				"AND att.ID BETWEEN :A3 AND :A4 " +
				"AND att.EntryNum = 1"
		
		return query
	end

	/**
		* Used to populate a column table when creating a new column object.
		*
		* @param {Object} prgCtx		Program session object
		* @param {DAPINODE} column		Column node to populate
		* @param {Integer} minDataID	Starting data ID
		* @param {Integer} maxDataID	Ending dataID
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok			FALSE if an error occurred, TRUE otherwise
		* @returnFeature {String} errMsg		Error message, if an error occurred
		* @returnFeature {Dynamic} apiError		Application error, if applicable
		*/
	override function Assoc PopulateColumnTable(
		Object		prgCtx,
		DAPINODE	column,
		Integer		minDataID,
		Integer		maxDataID )
		
		String		errMsg
		Dynamic		apiError, checkVal
		
		String		query		= ._GetSQLQuery( prgCtx )
		Object		llnode		= $LLIAPI.LLNodeSubsystem.GetItem( $TypeColumn )
		Boolean		ok			= true
		
		checkVal = llnode.PopulateColumnTableFromSQL( prgCtx,
													column,
													query,
													{ .fCatID, .fAttID, minDataID, maxDataID } )
		
		if ( checkVal.OK == FALSE )
			
			ok = FALSE
			errMsg = checkVal.ErrMsg
			apiError = checkVal.ApiError
			
		end
		
		return Assoc{
				'ok': ok,
				'errMsg': errMsg,
				'apiError': apiError }
	end
end
