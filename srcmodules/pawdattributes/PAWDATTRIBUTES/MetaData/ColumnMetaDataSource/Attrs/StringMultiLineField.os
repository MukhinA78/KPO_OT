package PAWDATTRIBUTES::MetaData::ColumnMetaDataSource::Attrs

public object StringMultiLineField inherits PAWDATTRIBUTES::MetaData::ColumnMetaDataSource
	
	override	Boolean	fEnabled = True
	override	Integer	fType = 651
	
	/*
		This method full emulated run ( distributed agent "PopulateColumn" ) on Back-end side
	*/
	function Assoc _testRunPopulateColumn( Assoc taskData = Assoc{"ColumnID":3633520, "MaxDataID":3633520, "MinDataID":1} )
		
		Assoc		rtnVal, data
		String		errMsg
		Dynamic		checkVal
		DAPINODE	columnNode
		Frame		dataSource
		
		Integer		columnID	= taskData.columnID, max = taskData.maxDataID, min = taskData.minDataID
		Object		prgCtx		= $sscommon.Utils.GetAdminPrgCtx()
		Object		dapiCtx		= prgCtx.DSession() 
		RecArray	errDetail	= Undefined
		Boolean		ok			= TRUE
		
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
				if ( checkVal.OK == TRUE )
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
				if ( checkVal.OK == TRUE )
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
	
	override function String _GetSQLQuery( Object prgCtx )
		
		String	query
		query = "SELECT att.ID DataID, att.ValLong ColumnValue " +
					"FROM LLAttrData att, DTree dt " +
					"WHERE att.ID = dt.DataID " +
					"AND ( " +
					"( dt.Major IS NULL AND att.VerNum = dt.VersionNum ) " +
					"OR ( dt.Major IS NOT NULL AND att.VerNum = dt.Major ) " +
					"OR ( att.VerNum = 0 ) ) " +
					"AND DefID = :A1 " +
					"AND AttrID = :A2 " +
					"AND att.ValLong IS NOT NULL " +
					"AND att.ID BETWEEN :A3 AND :A4 " +
					"AND att.EntryNum = 1"
		
		return query
	end
end

