package PAWDATTRIBUTES::MetaData::ColumnMetaDataSource::Attrs

public object COrValidityStart inherits LLIAPI::MetadataSource::ColumnMetadataSource::SystemColumnMetadataSource::DateType
	override	Boolean	fEnabled = True
	override	Integer	fType = 711
	
	override	String fName = 'COrValidityStart'
	override	String fDisplayName = 'Related Category: COr: ValidityStart'
	override	String fDatabaseIdentifier = "PAWDCOrValidityStart"
	
	override function Assoc PopulateColumnTable( \
		Object		prgCtx, \
		DAPINODE	column, \
		Integer		minDataID, \
		Integer		maxDataID )
		
		Assoc		rtnVal, forArgs = Assoc.CreateAssoc(), cRet
		String		errMsg, sqlStr, CONContractAttr, CORContractAttr, CONValidityStart
		Dynamic		apiError, checkVal, item, classCON, classCOR, rNode
		Boolean		ok = true, hasNEXT = true
		Object		cursor, llnode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeColumn ), dbConnect = prgCtx.fDBConnect
		Record		rec
		Integer		chunkSize	= 1000, index = 0, oldID = 0, DefID, AttrID
		RecArray	args = RecArray.Create( { 'DataID', 'ColumnValue' } )
		List		dataIDs, relatedNodes
		
		sqlStr = "SELECT att.ID DataID, att.ValDate ColumnValue " + \
				 "FROM LLAttrData att, DTree dt " + \
				 "WHERE att.ID = dt.DataID " + \
				 "AND ( " + \
				 "      ( dt.Major IS NULL AND att.VerNum = dt.VersionNum ) " + \
				 "       OR ( dt.Major IS NOT NULL AND att.VerNum = dt.Major ) " + \
				 "       OR ( att.VerNum = 0 ) ) " + \ // Attributes for Compound Documents always have version 0
				 "AND DefID = :A1 " + \
				 "AND AttrID = :A2 " + \
				 "AND att.ValDate IS NOT NULL " + \
				 "AND att.ID BETWEEN :A3 AND :A4 " + \
				 "AND att.EntryNum = 1"
		
		// get settings
		cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		if IsNotError( cRet ) && IsDefined( cRet )
			if IsFeature( cRet, 'classCON' ) && IsDefined( cRet.classCON )
				classCON = cRet.classCON
			else
				hasNEXT = FALSE
			end
		end
		
		cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDCLASSCORSETTINGS' )
		if IsNotError( cRet ) && IsDefined( cRet )
			if IsFeature( cRet, 'classCOR' ) && IsDefined( cRet.classCOR )
				classCOR = cRet.classCOR
			else
				hasNEXT = FALSE
			end
			if IsFeature( cRet, 'CONContractAttr' ) && IsDefined( cRet.CONContractAttr )
				CONContractAttr = cRet.CONContractAttr
			else
				hasNEXT = FALSE
			end
			if IsFeature( cRet, 'CORContractAttr' ) && IsDefined( cRet.CORContractAttr )
				CORContractAttr = cRet.CORContractAttr
			else
				hasNEXT = FALSE
			end
			if IsFeature( cRet, 'CONValidityStart' ) && IsDefined( cRet.CONValidityStart )
				CONValidityStart = cRet.CONValidityStart
			else
				hasNEXT = FALSE
			end
		end
		
		if (hasNEXT)
			dataIDs = Str.Elements( CONValidityStart, "_" )
			DefID = Str.StringToValue( dataIDs[ 2 ] )
			AttrID = Str.StringToValue( dataIDs[ 3 ] )
			
			checkVal = $LLIAPI.DbCursor.New(\
											dbConnect,\
											sqlStr,\
											{ DefID, AttrID, minDataID, maxDataID } ,\
											SQL.CACHE | 10, \
											1 )
			
			if( IsNotError( checkVal ) )
				
				cursor = checkVal
				
				while ( IsNotError( rec ) )
					
					rec = cursor.Fetch()
					
					if ( IsError( rec ) || ( ( index >= chunkSize ) && ( oldID != rec.DataID ) ) )
						
						// generate recarray, clean indexes for next chunk
						for item in Assoc.Keys( forArgs )
							RecArray.AddRecord( args, { item, forArgs.( item ) } )
						end
						
						checkVal = llnode.PopulateColumnTableFromRecArray( prgCtx, column, args )
						
						if ( checkVal.OK == FALSE )
								
							ok = FALSE
							errMsg = checkVal.ErrMsg
							apiError = checkVal.ApiError
							break
						end
						
						args = RecArray.Create( { 'DataID', 'ColumnValue' } )
						forArgs = Assoc.CreateAssoc()
						index = 0
						oldID = 0
					end
					
					if ( IsNotError( rec ) )
						
						if( oldID == 0 )
							
							oldID = rec.DataID 
							
						end
						
						// get all related nodes
						cRet = PAWDATTRIBUTES::Utils::Utils.getRelatedByDataID(prgCtx, rec.DataID, classCON, classCOR, CONContractAttr, CORContractAttr)
						
						if ( cRet.ok )
							relatedNodes = cRet.value
							for rNode in relatedNodes
								forArgs.( rNode) = rec.ColumnValue
								oldID = rec.DataID
							end
						end
						
						index = Length( forArgs )
					end
				end
				
				cursor.Delete()
			else
				
				ok = FALSE
				apiError = checkVal
				errMsg = [LLIAPI_ERRMSG.CouldNotCreateACursorToPopulateColumnData]
			end
		end
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.ApiError = apiError
		
		return rtnVal
	end
	
	function Assoc test
		Integer minDataID = 1865958
		Integer maxDataID = 1865958
		
		Object		prgCtx = $RecMan.RIMSUtils._GetPrgCtx()
		Object		dapiCtx		= prgCtx.DSession()
		Dynamic		checkVal
		Frame		dataSource
		
		DAPINODE columnNode = DAPI.GetNodeByID( dapiCtx.fSession, 2076251 )
		checkVal = $LLIAPI.ColumnUtil.GetValidDataSource( prgCtx, columnNode.pExtendedData.DataSource ) 
		dataSource = checkVal.DataSource
		checkVal = dataSource.PopulateColumnTable( prgCtx, columnNode, minDataID, maxDataID )
		return Assoc{}
	end
end