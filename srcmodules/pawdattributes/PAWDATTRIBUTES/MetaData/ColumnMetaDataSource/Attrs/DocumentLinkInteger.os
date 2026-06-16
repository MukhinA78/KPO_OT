package PAWDATTRIBUTES::MetaData::ColumnMetaDataSource::Attrs

public object DocumentLinkInteger inherits PAWDATTRIBUTES::MetaData::ColumnMetaDataSource
	
	override	Boolean	fEnabled = true
	override	Integer	fType = 641
	
	/*
		This method full emulated run ( distributed agent "PopulateColumn" ) on Back-end side
	*/
	function Assoc _testRunPopulateColumn( Assoc taskData = Assoc{"ColumnID":2781572, "MaxDataID":2781572, "MinDataID":1} )
		
		Assoc 		rtnVal
		String		errMsg
		Dynamic		checkVal
		DAPINODE	columnNode
		Frame		dataSource
		Assoc		data
		
		Integer		columnID	= taskData.columnID, max = taskData.maxDataID, min = taskData.minDataID
		Object		prgCtx		= $sscommon.Utils.GetAdminPrgCtx()
		Object		dapiCtx		= prgCtx.DSession() 
		RecArray	errDetail	= Undefined
		Boolean		ok			= true
		
		// Set the count of the number of columns populated
		data.count = 0
		if ( IsUndefined( min ) || IsUndefined( max ) || IsUndefined( columnID ) )
			ok = FALSE
			errMsg = [DISTRIBUTEDAGENT_ERRMSG.RequiredParametersAreMissing]
		end
		
		// Get the column node
		if ( ok )
			data.columnID = columnID
			checkVal = DAPI.GetNodeByID( dapiCtx.fSession, columnID )
			if ( IsNotError( checkVal ) )
				columnNode = checkVal
			else
				ok = FALSE
				errMsg = [DISTRIBUTEDAGENT_ERRMSG.CouldNotGetColumnNode]
			end
		end
		if ( ok )
			// Get the data source
			if ( IsDefined( columnNode.pExtendedData ) && Assoc.IsKey( columnNode.pExtendedData, 'DataSource' ) && IsDefined( columnNode.pExtendedData.DataSource ) )
				checkVal = $LLIAPI.ColumnUtil.GetValidDataSource( prgCtx, columnNode.pExtendedData.DataSource )
				if ( checkVal.OK == true )
					dataSource = checkVal.DataSource
				else
					ok = FALSE
					errMsg = checkVal.ErrMsg
				end
			else
				ok = FALSE
				errMsg = [DISTRIBUTEDAGENT_ERRMSG.CouldNotGetDataSource]
			end
	
			// Fill the database table
			if ( ok )
				prgCtx.SetSessionProperty( 'PopulateColumnCount', 0 )
				checkVal = dataSource.PopulateColumnTable( prgCtx, columnNode, min, max )
				if ( checkVal.OK == true )
					data.count = prgCtx.GetSessionProperty( 'PopulateColumnCount' )
				else
					ok = FALSE
					errMsg = checkVal.ErrMsg
				end
			end
		end
		rtnVal.ok = ok
		rtnVal.errDetail = errDetail
		rtnVal.errMsg = errMsg
		rtnVal.data = data
		return rtnVal
	end
	
	override function Assoc PopulateColumnTable(
		Object		prgCtx,
		DAPINODE	column,
		Integer		minDataID,
		Integer		maxDataID )
		
		String		errMsg, query = ._GetSQLQueryNew( prgCtx, .fCatID, .fAttID )
		Dynamic		apiError, checkVal
		//String		query		= ._GetSQLQuery( prgCtx )	
		Object		llnode		= $LLIAPI.LLNodeSubsystem.GetItem( $TypeColumn )
		Boolean		ok			= true
		
		if query <> ""
			checkVal = llnode.PopulateColumnTableFromSQL( prgCtx,
													column,
													query,
													{ .fCatID, .fAttID, minDataID, maxDataID } )
			
			if ( checkVal.OK == FALSE )
			
				ok = FALSE
				errMsg = checkVal.ErrMsg
				apiError = checkVal.ApiError
			
			end
		end	
		
		return Assoc{
				'ok': ok,
				'errMsg': errMsg,
				'apiError': apiError }
	end
	
	function String _GetSQLQueryNew( Object prgCtx, Integer CatID, Integer AttrID )
		
		String			query
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT		LLConnect = dbConnect.fConnection
		Dynamic			dbResults, attrsForDisplayed, displayAttr
		
		query  = "SELECT top 1 att.ID DataID, att.VerNum "
		query += "FROM LLAttrData att " 
		query += "inner join DTree dt on dt.DataID = att.ID "
		query += "WHERE  DefID = %1 and att.EntryNum = 1 "
		query += "ORDER BY DefVerN desc"
		
		query = Str.Format( query, CatID )
		dbResults = CAPI.Exec( LLConnect, query )
		
		if !( IsUnDefined( dbResults ) || IsError( dbResults ) ) && ( Length( dbResults ) > 0 )
			
			Dynamic 	attrData, catDefAssoc, catDefList, attrValueToSet
			Boolean		removeNonInherit = FALSE, srcRemoveNonInherit = true
			Integer		secSourceID = 0, secSourceVNum = 0, sourceType = $LLIApi.AttrSourceOriginal
			Assoc	result = $LLIApi.AttrUtil.GetAttrDataWithSourceOption( \
										prgCtx, \
										0, \
										dbResults[1].DataID, \
										dbResults[1].VerNum, \
										removeNonInherit, \
										sourceType, \
										secSourceID, \
										secSourceVNum, \
										srcRemoveNonInherit )
			
			if result.OK
				// Get attributedata from result frame
				attrData = result.AttrData
				attrData.fDefID = CatID
				//Loop over node categories
				for catDefList in Assoc.Keys( attrData.fDefinitions )
					// Check if category is right category to update
					if ( catDefList[ 1 ] == catID )
						// Get category definition (from definition can read attribute type, length, multivalue etc. for use later)
						catDefAssoc = attrData.fDefinitions.( catDefList )
						// Loop over category attributes
						for attrValueToSet in catDefAssoc.Children
							// if found right attribute
							if (attrValueToSet.ID == AttrID)
								attrsForDisplayed = web.fromJSON( attrValueToSet.attrsForDisplayed )
								break
							end
						end
					end
				end
				
				if IsDefined( attrsForDisplayed ) && ( Length( attrsForDisplayed ) > 0 )
					string valuesPart, joinsPart
					integer i = 1
					for displayAttr in attrsForDisplayed
						valuesPart += " ISNULL(CONVERT(nvarchar(10), ad" + str.string( i ) + ".ValDate ),'') + ISNULL(CONVERT(nvarchar(10), ad" + str.string( i ) + ".ValReal ),'') + ISNULL(CONVERT(nvarchar(10), ad" + str.string( i ) + ".ValInt ),'') + ad" + str.string( i ) + ".ValStr "
						joinsPart += " left join LLAttrData ad" + str.string( i ) + " on ad" + str.string( i ) + ".ID = att.ValInt AND ad" + str.string( i ) + ".DefID = " + str.string( displayAttr.category ) + " AND ad" + str.string( i ) + ".AttrID = " + str.string( displayAttr.attribute ) + " "
						if( i < Length( attrsForDisplayed ) )
							valuesPart += displayAttr.delimiter
						end
						i+=1
					end
					//query = "SELECT att.ID DataID, ISNULL(" + valuesPart + ", SUBSTRING(dt1.Name,1,50) ) ColumnValue " +
					query = "SELECT att.ID DataID, ISNULL(" + valuesPart + ", dt1.Name ) ColumnValue " +
						"FROM LLAttrData att " +
						"  left join DTree dt 	on att.ID = dt.DataID " +
						joinsPart +
						" left join DTree dt1 on dt1.DataID = att.ValInt " +
						"WHERE ( " +
							"( dt.Major IS NULL AND att.VerNum = dt.VersionNum ) " +
							"OR ( dt.Major IS NOT NULL AND att.VerNum = dt.Major ) " +
							"OR ( att.VerNum = 0 ) ) " +	
						"AND att.DefID = :A1 " +
						"AND att.AttrID = :A2 " +
						"AND att.ValInt IS NOT NULL " +
						"AND att.ID BETWEEN :A3 AND :A4 " + 
						"AND att.EntryNum = 1"
				end
			end
		end
		return query
	end
end