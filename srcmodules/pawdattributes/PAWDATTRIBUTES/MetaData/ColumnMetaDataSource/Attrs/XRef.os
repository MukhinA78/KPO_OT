package PAWDATTRIBUTES::MetaData::ColumnMetaDataSource::Attrs

public object XRef inherits LLIAPI::MetadataSource::ColumnMetadataSource::SystemColumnMetadataSource
	
	override	Boolean	fEnabled = true
	override	Integer	fType = 710
	
	override	String fName = 'XReference' 
	override	String fDisplayName = 'XReference'
	override	String fDatabaseIdentifier = "PAWDXRef"
	
	override function Assoc PopulateColumnTable( \
		Object		prgCtx, \
		DAPINODE	column, \
		Integer		minDataID, \
		Integer		maxDataID )
		
		Assoc		rtnVal, forArgs	 = Assoc.CreateAssoc(), row
		String		errMsg, sqlStr, rowString
		Dynamic		apiError, checkVal, item
		Boolean		ok	= true
		Object		cursor, dbConnect	= prgCtx.fDBConnect, llnode		= $LLIAPI.LLNodeSubsystem.GetItem( $TypeColumn )
		Record		rec
		Integer		chunkSize	= 1000, index		= 0, oldID		= 0
		RecArray	args		= RecArray.Create( { 'DataID', 'ColumnValue' } )
		
		sqlStr = "SELECT DISTINCT a.DataID as DataID, a.XDataID as XDataID, b.Name as Name, b.SubType as Type FROM RM_DocXRef a, DTree b WHERE b.DataID = a.XDataID"
		sqlStr += " AND a.DataID BETWEEN :A1 AND :A2 ORDER BY a.XDataID"
		
		checkVal = $LLIAPI.DbCursor.New(\
										dbConnect,\
										sqlStr,\
										{ minDataID, maxDataID } ,\
										SQL.CACHE | 10, \
										1 )
		if ( IsNotError( checkVal ) )
			
			cursor = checkVal
			while ( IsNotError( rec ) )
			
				rec = cursor.Fetch()
				
				if( IsError( rec ) || ( ( index >= chunkSize ) && ( oldID != rec.DataID ) ) )
					
					// generate recarray, clean indexes for next chunk
					for item in Assoc.Keys( forArgs )
						rowString = Web.ToJSON(forArgs.( item ))
						RecArray.AddRecord( args, { item, rowString[1:4000] } )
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
					
					row = Assoc.CreateAssoc()
					row.XDataID = rec.XDataID
					row.Name = rec.Name
					row.Type = rec.Type
					
					if( Assoc.IsKey( forArgs, rec[1] ) )
						
						forArgs.( rec[1]) = { @forArgs.( rec[1]), row } 
						
					else
						
						forArgs.( rec[1]) = {row}
						oldID = rec.DataID
						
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
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.ApiError = apiError
		
		return rtnVal
	end
	
	function Assoc test
		Integer minDataID = 1
		Integer maxDataID = 4070999
		//dynamic dT = $LLIAPI.ColumnMetadataTypeSubsystem.GetItem( .fType )
		DAPINODE column = DAPI.GetNodeByID( $sscommon.Utils.getAdminPrgCtx().DSession().fSession,\
				DAPI.BY_DATAID, 4070999 );
		Object		prgCtx = $RecMan.RIMSUtils._GetPrgCtx()
		.PopulateColumnTable(prgCtx, column, minDataID, maxDataID)
		return Assoc{}
	end
end