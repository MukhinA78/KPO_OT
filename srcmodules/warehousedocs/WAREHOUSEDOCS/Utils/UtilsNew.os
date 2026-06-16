package WAREHOUSEDOCS::Utils

public object UtilsNew inherits WAREHOUSEDOCS::warehousedocsRoot
	
	/*public function Assoc getSettings( Object prgCtx = $sscommon.Utils.GetAdminPrgCtx() )
		Dynamic ret = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings' ) 
		return ret
	end*/
	
	function Assoc insertToCRTQueue( Object prgCtx, RecArray _data )
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined}
		//we clear previous data if exists and insert new one
		String	sqlIns
		dynamic res, rec
		for rec in _data
			//res = $SSCOMMON.Utils.execSQL( prgCtx, this, str.format( sqlDel_1, rec.DataID ), false )
			//string sqlDel = str.format( sqlDel_2, rec.Batch, rec.Material )
			//res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlDel, false )
			sqlIns= 	"delete from KPO_Warehouse_CRTQueue where Batch = N'%2' and Material = N'%3'; INSERT KPO_Warehouse_CRTQueue( DataID, Batch, Material )" + \
							" VALUES ( %1, N'%2', N'%3' )"
			sqlIns = str.format( sqlIns, rec.DataID, rec.Batch, rec.Material )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlIns, false )
			echo(1)
		end
		if( !res.ok  )
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return retVal
		end
		return retVal
	end
	
	public function Assoc getOldBachData( Object prgCtx, integer nodeID )
		String stmt	= 	"select * from KPO_Warehouse_CRTQBatchOldValues where DataID = %1"
		stmt = str.format( stmt, nodeID )
		return $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false )
	end
	
	public function Assoc checkPDFSignatures(object prgCtx, List userEmails, Dynamic doc)
		// doc - may be Integer (documentID) or DAPINODE or String path to file
		
		Boolean needToDeleteTempFile = true
		
		Assoc retVal = assoc{"ok":false, "errMsg":Undefined}
		String filepath
		
		if Type(doc) == StringType
			// no need get doc node and fetch version
			filepath = doc
			needToDeleteTempFile = false
		else
			if Type(doc) == IntegerType
				doc = DAPI.GetNodeByID(prgCtx.fDsession.fSession, doc)
				if IsError(doc)
					retVal.ok = false
					retVal.errMsg = Str.String(doc)
					return retVal
				end
			end
			
			DAPIVERSION docVer = DAPI.GetVersion(doc, DAPI.VERSION_GET_CURRENT)
			
			if IsError(docVer)
				retVal.ok = false
				retVal.errMsg = Str.String(docVer)
				return retVal
			end
			
			if docVer.pMIMETYPE != 'application/pdf' //docVer.pFILETYPE != 'pdf'
				retVal.ok = false
				retVal.errMsg = Str.Format([WAREHOUSEDOCS_ERRMSG.FileIsNotPdf], doc.pNAME )
				return retVal
			end
			
			string uuid = KPOEXCELUTILS::Root::Utils.newUUID()
			filepath =  $FileUtils.GetTempDirWithName( "edpm" ) + uuid
			Dynamic status = DAPI.FetchVersion(docVer, filepath)
			if isError(status)
				retVal.ok = false
				retVal.errMsg = Str.String(status)
				return retVal
			end
		end
		
		Assoc res = $KPOTransmittalExtension.Utils.getPDFSignatures(prgCtx, filepath, false)
		
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return retVal
		end
		
		Integer i
		for (i = 1; i <= length(userEmails); i+=1)
			userEmails[i] = Str.Lower(userEmails[i])
		end
		
		Assoc signature
		for signature in res.data
			if signature.ok
				if IsDefined(signature.email)
					if Str.Lower(signature.email) in userEmails
						retVal.ok = true
						break
					end
				else
					//C=KZ, EMAILADDRESS=voropm@kpo.kz, OU=TerraLink, O=TerraLink, CN=Mikhail Voropaev
					String elm
					for elm in Str.Elements(signature.Subject, ", ")
						if Str.Trim(Str.Elements(elm, "=")[1]) == "EMAILADDRESS" && \
							Str.Lower(Str.Elements(elm, "=")[2]) in userEmails
							
							retVal.ok = true
							break
						end
					end
				end
			end
		end
		
		if !retVal.ok
			retVal.errMsg = [WAREHOUSEDOCS_ERRMSG.CouldNotGetSignature]
		end
		
		if needToDeleteTempFile
			echo("Deleted temp file: ", File.Delete(filepath))
		end
		return retVal
	end
	
	public function Assoc updateHistoryBachValue( Object prgCtx, RecArray _data )
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined}
		//we clear previous data if exists and insert new one
		String stmt	= 	"DELETE FROM KPO_Warehouse_CRTQBatchOldValues where DataID in (%1)"
				
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, Str.Format(stmt, Str.Join(RecArray.ColumnToList( _data, "DataID" ), "," ) ), false )
		
		if( !dbResults.ok  )
			retVal.ok = false
			retVal.errMsg = dbResults.errMsg
			return retVal
		end
		
		stmt	= 	"INSERT KPO_Warehouse_CRTQBatchOldValues(DataID, Batch, Material )" + \
							" VALUES (:A1, :A2, :A3)"
		
		dbResults = $SSCOMMON.Utils.execSQLN( prgCtx, this, stmt, _data)
		 
		if( !dbResults.ok  )
			retVal.ok = false
			retVal.errMsg = dbResults.errMsg
			return retVal
		end
		return retVal
	end
	
	public function Assoc updateCRTQueueIteration(Object prgCtx, List recordIDs)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined}
		
		String	stmt	=	"update KPO_Warehouse_CRTQueue set Iteration = Iteration + 1, IterationToday = IterationToday + 1 where RecordID in (%1)" 
		
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, Str.Format(stmt, Str.Join(recordIDs, ",")), false)
		 
		if( !dbResults.ok  )
			retVal.ok = false
			retVal.errMsg = dbResults.errMsg
			return retVal
		end
		return retVal
	end
	
	public function void insertToCRTLog( Object prgCtx, string message, integer DataID = Undefined, String Batch = undefined, string Material = undefined, string Status = undefined )
		
		String	stmt	= 	"INSERT KPO_Warehouse_CRTLog( Message, DataID, Batch, Material, Status )" + \
							" VALUES (N'%1', %2, %3, %4, %5)"
		string	_Batch = ( Batch ) ? "N'" + Batch + "'" : "null",
				_Material = ( Material ) ? "N'" + Material + "'" : "null",
				_Status = ( Status ) ? "N'" + Status + "'" : "null"
		stmt =	str.format( stmt, 
			message,
			( DataID ) ? DataID : 'null', 
			_Batch, 
			_Material,
			_Status )
		$SSCOMMON.Utils.execSQL( prgCtx, this, stmt )
	end
	
	public function Assoc removeFromCRTBatchQuery(Object prgCtx, List recordIDs)
		Assoc	retVal = assoc{"ok":true, "errMsg":Undefined}
		String	stmt	= 	"delete from KPO_Warehouse_CRTQueue where RecordID in (%1)"
		
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, Str.Format(stmt, Str.Join(recordIDs, ",")), false)
		
		if( !dbResults.ok  )
			retVal.ok = false
			retVal.errMsg = dbResults.errMsg
			return retVal
		end
		return retVal
	end
	
	public function Assoc removeBatchFromCRTByDataID(Object prgCtx, List DataIDs)
		
		string	batch, material, stmt = "select * from KPO_Warehouse_CRTQBatchOldValues where DataID = %1"
		stmt = str.format( stmt, DataIDs[ 1 ] )
		assoc oldData = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false )//, res
		
		if( !oldData.ok )
			return oldData
		end
		if( length( oldData.data ) == 0 )
			return assoc{ "ok":true }
		end
		
		dynamic rec
		for rec in oldData.data
			batch = rec.Batch
			material = rec.Material
			stmt =	"delete from KPO_Warehouse_CRTQueue where Batch = N'%2' and Material = N'%3'; INSERT KPO_Warehouse_CRTQueue( DataID, Batch, Material )" + \
							" VALUES ( %1, N'%2', N'%3' )"
			stmt =	str.format( stmt, rec.DataID, batch, material )
			$SSCOMMON.Utils.execSQL( prgCtx, this, stmt )
		end
		
		stmt	=	str.format( "DELETE FROM KPO_Warehouse_CRTQBatchOldValues where DataID = %1", DataIDs[ 1 ] )
		
		$SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false )
		return assoc{ "ok":true, "errMsg":Undefined }
	end
	
	public function Assoc runAgentCRTQueueToSap(Object prgCtx)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined}
		
		//.insertToCRTLog( prgCtx, "Agent started" )
		Assoc	CRTAgentSettings	= CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'CRTAgent' )
		if IsUndefined( CRTAgentSettings ) or IsError( CRTAgentSettings )
			.insertToCRTLog( prgCtx, "Agent finshed with error: Cannot read WAREHOUSEDOCS.CRTAgent settings." )
			retVal.ok = false
			retVal.errMsg = "Cannot read WAREHOUSEDOCS.CRTAgent settings"
			return retVal
		end
		Assoc	ConstantsSettings	= CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings' )
		if IsUndefined( ConstantsSettings ) or IsError( ConstantsSettings )
			.insertToCRTLog( prgCtx, "Agent finshed with error: Cannot read WAREHOUSEDOCS.ConstantsSettings settings." )
			retVal.ok = false
			retVal.errMsg = "Cannot read WAREHOUSEDOCS.CRTAgent settings"
			return retVal
		end
		
		String stmtUpdate	=	"update KPO_Warehouse_CRTQueue " + \
							"set Cdate = GETDATE(), " + \
							"IterationToday = ( case " + \
									"when CONVERT(DATE, Cdate) < CONVERT(DATE, GETDATE() ) then 0 " + \
									"else IterationToday " + \
									"end ) " + \
							"WHERE Iteration < %1 and ( IterationToday <= %2 and CONVERT(DATE, Cdate) < CONVERT(DATE, GETDATE() ) )"
		stmtUpdate = str.format( stmtUpdate, str.string( CRTAgentSettings.Iterations ), str.string( CRTAgentSettings.IterationsToday ) )
		$SSCOMMON.Utils.execSQL( prgCtx, this, stmtUpdate )
		
		String stmt	= 	"SELECT * from KPO_Warehouse_CRTQueue a" + \
							" WHERE a.Iteration <= %1 and ( a.IterationToday <= %2 and CONVERT(DATE, Cdate) = CONVERT(DATE, GETDATE() ) )"
		
		stmt = str.format( stmt, str.string( CRTAgentSettings.Iterations ), str.string( CRTAgentSettings.IterationsToday ) )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt )
		
		if( !res.ok  )
			.insertToCRTLog( prgCtx, "Agent finshed with error: " + res.errMsg )
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return retVal
		end
		RecArray data = res.data
		RecArray errors = RecArray.Create( { "QueueRecID", "NUMBER", "MESSAGE", "LOG_MSG_NO" } )
		Record QueueRow, sapReturnRow
		
		Assoc queueForUpdateIteration = assoc{}
		List recordIdsForClear = {}
		
		if( length( data ) == 0 )
			.insertToCRTLog( prgCtx, "Agent finished. Data not found." )
		end
		
		for QueueRow in data
			integer whCatID = ConstantsSettings.fWarehouseCategoryIdNew,
				DocTypeAttrID = CRTAgentSettings.DocTypeAttrID, //5
				CRTValueRecID = CRTAgentSettings.CRTValueRecID, //26
				BatchAttrID = CRTAgentSettings.BatchAttrID //49
			string sqlCheck = "with ids as " + \
						" ( " + \
						" select distinct DataID from DTree dt " + \
						" inner join LLAttrData la on la.ID = dt.DataID and la.DefID = %1 and la.AttrID = %2 and la.ValInt = %3 and dt.SubType = 144 and dt.Deleted = 0 " + \
						" ) " + \
						" select la.*, mv.RecordID from DTree dt " + \
						" inner join ids on ids.DataID = dt.DataID " + \
						" inner join LLAttrData la on la.ID = dt.DataID and la.DefID = %1 and la.AttrID = %4 and dt.SubType = 144 " + \
						" inner join KPO_MDicts_Values mv on mv.Value = la.ValInt and mv.RecordID is not null " + \
						" inner join KPO_Warehouse_BATCH b on b.Attr_RecordID = mv.RecordID and b.Attr_Batch = N'%5' and b.Attr_ItemNum = N'%6'"
			sqlCheck = str.format( sqlCheck, whCatID, DocTypeAttrID, CRTValueRecID, BatchAttrID, QueueRow.Batch, QueueRow.Material )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck )
			if( !res.ok )
				.insertToCRTLog( prgCtx, 
						"SQL check exists documents error: " + str.format( "for ( system: %1, batch :%2, material:%3, dataId: %4)", 
						CRTAgentSettings.sapSys, QueueRow.Batch, QueueRow.Material, QueueRow.DataID ),
						QueueRow.DataID,
						QueueRow.Batch,
						QueueRow.Material,
						"success" )
			end
			integer DataID = undefined
			if( length( res.data ) > 0 )
				DataID = QueueRow.DataID
			end
			.insertToCRTLog( prgCtx, "Attempt call SAP." )
			res = ._SapCall(prgCtx, CRTAgentSettings.sapSys, QueueRow.Batch, QueueRow.Material, DataID )
			
			for sapReturnRow in res.SAPreturn
				if sapReturnRow.TYPE == 'E'
					RecArray.AddRecord( errors, { QueueRow.RecordID, sapReturnRow.NUMBER, sapReturnRow.MESSAGE, sapReturnRow.LOG_MSG_NO } )
					.insertToCRTLog( prgCtx, 
						"SAP call return error: " + sapReturnRow.MESSAGE + str.format( "for ( system: %1, batch :%2, material:%3, dataId: %4)", CRTAgentSettings.sapSys, QueueRow.Batch, QueueRow.Material, QueueRow.DataID ),
						DataID,
						QueueRow.Batch,
						QueueRow.Material,
						"error" )
					queueForUpdateIteration.( QueueRow.RecordID ) = Undefined
				else
					.insertToCRTLog( prgCtx, 
						"SAP call return success " + str.format( "for ( system: %1, batch :%2, material:%3, dataId: %4)", CRTAgentSettings.sapSys, QueueRow.Batch, QueueRow.Material, QueueRow.DataID ),
						DataID,
						QueueRow.Batch,
						QueueRow.Material,
						"success" )
					break
				end
			end
			
			if !(QueueRow.RecordID in Assoc.Keys( queueForUpdateIteration ) )
				recordIdsForClear = {@recordIdsForClear, QueueRow.RecordID}
			end
		end
		
		if length(recordIdsForClear) > 0
			//delete from KPO_Warehouse_CRTQueue
			.removeFromCRTBatchQuery( prgCtx, recordIdsForClear )
		end
		if length( Assoc.Keys( queueForUpdateIteration ) ) > 0
			// update Iteration in KPO_Warehouse_CRTQueue
			.updateCRTQueueIteration( prgCtx, Assoc.Keys(queueForUpdateIteration ) )
		end
		
		retVal.value = Str.Format("Processed %1 rows: %2 success, %3 errors", length(data), length(recordIdsForClear), length(Assoc.Keys(queueForUpdateIteration)))
		//.insertToCRTLog( prgCtx, "Agent successfuly finished." )
		return retVal
	end
	
	function Assoc _SapCall(Object prgCtx, String sapSys, String batch, String material, Integer DataID)
		
		String fm = 'ZMM_135_RFC_UPDATE_CHARACT'
		
		RecArray IT_CHARACT = RecArray.Create({"CHAR_NAME", "CHAR_VALUE"})
		if( isDefined( DataID ) )
			RecArray.AddRecord(IT_CHARACT, {'CERTIFICATEEDMSNUMBER', Str.String(DataID)})
		else
			RecArray.AddRecord(IT_CHARACT, {'CERTIFICATEEDMSNUMBER', ""})
		end
		
		//String batch = 'PVVGGM60TG08'
		//String batch = 'A000001720'
		
		assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
			prgCtx, sapSys,
			"", fm,
			assoc{	"IT_CHARACT": assoc{"name" : "IT_CHARACT", "value":IT_CHARACT},
					"IV_MATNR":	assoc{"name" : "IV_MATNR", "value": material},
					"IV_CHARG":	assoc{"name" : "IV_CHARG", "value": batch}},
					"ET_RETURN" )
		
		echo (Str.TAB, Str.Catenate({material, batch, IT_CHARACT[1]}, Str.TAB))
		if !SAPData.ok
			SAPData.SAPreturn = RecArray.Create({"TYPE", "NUMBER", "MESSAGE", "LOG_MSG_NO"})
			RecArray.AddRecord(SAPData.SAPreturn, {"E", "0", SAPData.errMsg, "0"})
			return SAPData
		end
		echo (Str.TAB, Str.Catenate(RecArray.FieldNames(SAPData.SAPreturn), Str.TAB))
		Record rec
		for rec in SAPData.SAPreturn
			echo (Str.TAB, Str.Catenate(RecArray.GetRecord(rec), Str.TAB))
		end
		
		return SAPData
	end
	
	public function Assoc DeleteSequence ( Object prgCtx, Integer categoryId, Integer nodeId )
		
		Object		dbConnect = prgCtx.fDbConnect
		Dynamic		result
		String		query
		
		query =	"DELETE FROM CN_Sequences "
		query +=	"WHERE CategoryId=:A1 and DataId=:A2"
		
		result = CAPI.Exec( \
					dbConnect.fConnection, \
					query, \
					categoryId, \
					nodeId )
		
		if ( IsError( result ) )
		
			return assoc{
				"ok" : false,
				"errMsg"	: IsError( result ) ? result : "",
				"ApiError"	: IsError( result ) ? result : ""
			}
		end
		
		return assoc{ "ok" : true }
	end
	
	public function Assoc PurgeSequence ( Object prgCtx, Integer nodeId )
		
		assoc	res
		String	query
		
		query	=	"delete from CN_Attributes where SequenceId = (select Id from CN_Sequences where DataId=%1);"
		query	+=	"delete from CN_Sequences where DataId=%1"
		query	=	str.format( query, nodeId)
		
		res	= $SSCOMMON.Utils.execSQL( prgCtx, this, query, true )
		return res
	end
	
	public function Assoc DeleteSequenceSettings(Object prgCtx, Integer nodeID, Integer nodeSubType, Integer nodeVerNum )
		Assoc		 ret, attrDef
		List		catList, thisCat
		Integer		categoryId
		Object		attrDataObj
		Dynamic		result
		RecArray	arrayData
		Boolean		isMigrationProcess
		
		Dynamic	wsettings = $Warehousedocs.SettingsUtils.getConstantsSettings( prgCtx )
		if( !( wsettings && isnotError( wsettings ) ) )
			return Assoc{"ok":false, "ErrMsg" : [WAREHOUSEDOCS_ERRMSG.SettingsError] }
		end
		
		if ( ( nodeSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes ) <= 0 )
			return assoc{ "ok" : true }
		end
		
		attrDataObj = $LLIApi.AttrData.New( prgCtx, nodeID, nodeVerNum )
		result = attrDataObj.DBGet()
		
		if( !result.OK )
			return result
		end
		
		attrDef = attrDataObj.fDefinitions
		catList = Assoc.Keys( attrDef )
		
		// Check if current user is ServiceUser
		result = $SSCOMMON.Utils.GetSAPDMParam(prgCtx, "ServiceUserForMigration")
		if result.ok
			arrayData = UAPI.GetUser( prgCtx.Usession().fSession, result.data )
			if IsError( arrayData )
				isMigrationProcess = False
			else
				boolean yes = true, no = false
				isMigrationProcess = arrayData[1].ID != prgCtx.DSession().fUserID ? no : yes
			end
		else
			isMigrationProcess = False
		end
		
		for thisCat in catList
			categoryId = thisCat[1]
			if( categoryId == wsettings.fWarehouseCategoryIdNew && isMigrationProcess )
				
				ret = $TLDOCNUMBERING.Utils.ClearSequenceSettings( prgCtx, -1, categoryId, nodeID )
				if ( !ret.Ok )
					return ret
				end	
			end
		end
		return assoc{ "ok" : true }
	end
	
	public function String FillWithZero( Integer number, Integer totalLen )
		
		String ret, sNumber
		Integer len
		
		// Convert number to string
		sNumber = Str.ValueToString( number )
		
		if ( totalLen > 0 )
			
			// Get string length
			len = Str.ByteLength( sNumber )
			if (len < totalLen)
				// Add "0"
				ret = Str.Format("%1%2", Str.Set(totalLen - len, "0"), sNumber)
			else
				ret = sNumber
			end
		else
			ret = sNumber
		end
		
		return ret
	end
	
	public function Assoc GetDocumentTypeValues( \
		Object 		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		keyValue )
		
		String		query
		RecArray	dataRecs
		
		query =		" select [%1] as Code, IsNull([%2], 0) as IsWarehouseDoc "
		query +=	" from " + tableName
		query +=	" where " + primaryKeyName + " = :A1"
		query = str.format( query, 
			$WAREHOUSEDOCS.Constants.fDocTypeFieldName_Code,
			$WAREHOUSEDOCS.Constants.fDocTypeFieldName_IsWarehouseDoc )
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query, keyValue )
		
		if( !IsError( dataRecs ) )
			return assoc{
				"ok" : true,
				"Code" : Length(dataRecs) > 0 ? dataRecs[1].Code : Undefined,
				"IsWarehouseDoc" : Length(dataRecs) > 0 ? ( dataRecs[1].IsWarehouseDoc == 1 ? !!true : !!false ) : Undefined
			}
		end
		return assoc{
			"ok" : false,
			"errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetDocumentTypeValues],
			"ApiError" : dataRecs
		}
	end
	
	public function Assoc GetPOLines( \
		Object 		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		categoryID, \
		Integer		attrID, \
		Integer		dictID, \
		Integer		attrVal )
		
		String		query
		RecArray	dataRecs
		
		query =		" select " + $WAREHOUSEDOCS.Constants.fPoFieldName_Contract + " as PoCon "
		query += 	", " + $WAREHOUSEDOCS.Constants.fFieldName_POLines + " as PoLine"
		query += 	" from " + tableName
		query += 	" where " + primaryKeyName + " = "
		query += 	" ( "
		query += 	" 	select top 1 RecordID 	from KPO_MDicts_Values p "
		query += 	str.format( "	where p.Value = %1 and  RecordID is not null ", attrVal )
		query += 	" )"
		
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query )
		
		if( !IsError( dataRecs ) && Length( dataRecs ) > 0 )
			return assoc{
				"ok": true,
				"PoCon" : Length( dataRecs ) > 0 ? dataRecs[1].PoCon : Undefined,
				"PoLine" : Length( dataRecs ) > 0 ? dataRecs[1].PoLine : Undefined
			}
		else
			return assoc{
				"ok": false,
				"errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetPolinesValues],
				"ApiError" : dataRecs
			}
		end
	end
	
	public function Assoc GetContract( \
		Object 		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		categoryID, \
		Integer		attrID, \
		Integer		dictID, \
		Integer		attrVal )
		
		String		query
		RecArray	dataRecs
		
		query =		" select " + $WAREHOUSEDOCS.Constants.fPoFieldName_Contract + " as PoCon "
		query += 	", " + $WAREHOUSEDOCS.Constants.fPoNumFull_Contract + " as PoNumFull"
		query += 	", " + $WAREHOUSEDOCS.Constants.fPoFieldName_COC + " as Coc"
		query += 	", " + $WAREHOUSEDOCS.Constants.fPoFieldName_VendorName + " as VendName"
		query += 	", " + $WAREHOUSEDOCS.Constants.fPoFieldName_Prefix + " as Prefix"
		query += 	" from " + tableName
		query += 	" where " + primaryKeyName + " = "
		query += 	" ( "
		query += 	" 	select top 1 RecordID 	from KPO_MDicts_Values p "
		query += 	str.format( "	where p.Value = %1 and  RecordID is not null ", attrVal )
		query += 	" )"
		
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query )
		
		if( !IsError( dataRecs ) && length( dataRecs ) > 0 )
			return assoc{
				"ok": true,
				"PoCon" : Length( dataRecs ) > 0 ? dataRecs[1].PoCon : Undefined,
				"PoNumFull" : Length( dataRecs ) > 0 ? dataRecs[1].PoNumFull : Undefined,
				"Coc" : Length( dataRecs ) > 0 ? dataRecs[1].Coc : Undefined,
				"Prefix" : Length( dataRecs ) > 0 ? dataRecs[1].Prefix : Undefined,
				"VendName" : Length( dataRecs ) > 0 ? dataRecs[1].VendName : Undefined
			}
		else
			return assoc{
				"ok": false,
				"errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetContractValues],
				"ApiError" : dataRecs
			}
		end
	end
	
	public function Assoc GetRoomType( \
		Object		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		keyValue )
		
		String		query
		RecArray	dataRecs
		
		query =		" select " + $WAREHOUSEDOCS.Constants.fRoomFieldName_Type + " as RoomType "
		query +=	" from " + tableName
		query +=	" where " + primaryKeyName + " = :A1"
		
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query, keyValue )
		
		if( IsError( dataRecs ) )
			return assoc{
				"ok" : false,
				"errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetRoomType],
				"ApiError" : dataRecs
			}
		end
		return assoc{
			"ok" : true,
			"RoomType" : Length(dataRecs) > 0 ? dataRecs[1].RoomType : 0
		}
	end
	
	public function Assoc GetWO( \
		Object 		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		keyValue )
		
		String		query
		RecArray	dataRecs
		
		query =		" select " + $WAREHOUSEDOCS.Constants.fWoFieldName_WONUM + " as WoNum "
		query +=	" from " + tableName
		query +=	" where " + primaryKeyName + " = :A1"
		
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query, keyValue )
		
		if( IsError( dataRecs ) )
			return assoc{
				"ok" : false,
				"errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetWONUM],
				"ApiError" : dataRecs
			}
		end
		return assoc{
			"ok" : true,
			"WoNum" : Length(dataRecs) > 0 ? dataRecs[1].WoNum : ""
		}
	end
	
	public function Assoc IsUserInGroup( \
		Object		prgCtx, \
		Integer		userID, \
		Integer		groupID )
		
		RecArray	arrayData
		Record		rec
		
		UAPISESSION	ses = prgCtx.Usession().fSession
		
		arrayData = UAPI.MembershipListByID( ses, userID, 1 )
		if IsError( arrayData )
			return assoc{
				"ok" : false,
				"apiError" : arrayData,
				"errMsg" : ""
			}
		end
		
		for rec in recArray
			
			if ( rec.ID == groupID ) 
				return assoc{
					"ok" : true,
					"Found" : true
				}
			end
		end
		
		return assoc{
			"ok" : true,
			"Found" : false
		}
	end
	
	public function Assoc SaveSequenceSettings(\
		Object 		prgCtx, \
		Integer 	attrId, \
		Integer 	objId, \
		Integer		categoryId, \
		Integer		seqNumber )
		
		Assoc		ret
		Integer		sequenceId
		
		ret = $TLDOCNUMBERING.Utils.GetSequenceId( prgCtx, attrId, categoryId, objId )
		if ( !ret.ok )
			return ret 
		end
		
		sequenceId = ret.Data
		
		if ( sequenceId == 0)
			// Insert new sequence
			ret = $TLDOCNUMBERING.Utils.InsertSequence( \
						prgCtx, \
						categoryId, \
						attrId, \
						objId,\	
						seqNumber, \
						0, \
						"" )
			
			if ( !ret.Ok )
				return ret
			end
		else
			// Update sequence
			ret = $TLDOCNUMBERING.Utils.UpdateSequence( \
				prgCtx, \
				sequenceId, \
				seqNumber, \
				0, \
				"" )
			
			if ( !ret.Ok )
				return ret
			end	
		end
		
		return assoc{ "ok" : true, "errMsg" : "" }
	end
	
	public function Assoc UpdateAttributeValue( \
		Object		prgCtx,\
		List		thisCat,\
		Assoc		attrDef,\
		Assoc		attrData,\
		Integer		attrSetID,\
		Assoc		attr,\
		Dynamic		value )
		
		Assoc		retVal, rootDef
		Object		attrObj
		Dynamic		result
		
		rootDef = attrDef.( thisCat )
		rootDef.ValueTemplate = attrData.( thisCat )
		
		attrObj = $LLIApi.LLAttributeSubsystem.GetItem( attr.Type )
		
		if ( attrSetID == 1 )
			result = attrObj.ValueSet( prgCtx, attr, rootDef.ValueTemplate.Values[ 1 ].( attr.ID ), value )
		else
			result = attrObj.ValueSet( prgCtx, attr, rootDef.ValueTemplate.Values[ 1 ].( attrSetID ).Values[ 1 ].( attr.ID ), value )
		end
		
		if ( result.ok )
			if ( attrSetID == 1 )
				rootDef.ValueTemplate.Values[ 1 ].( attr.ID ).Values[ 1 ] = value
			else
				rootDef.ValueTemplate.Values[ 1 ].( attrSetID ).Values[ 1 ].( attr.ID ).Values[ 1 ] = value
			end
			
			retVal.ok = true
		else
		
			retVal.ok = false
		end
		
		return retVal
	end
	
	public function assoc GetMRRCompoundBySequence(Object prgCtx, String sequenceValue )
		
		Dynamic wsettings = $Warehousedocs.SettingsUtils.getConstantsSettings( prgCtx )
		
		if( !( wsettings && isnotError( wsettings ) ) )
			return Assoc{"ok":false, "ErrMsg" : [WAREHOUSEDOCS_ERRMSG.SettingsError] }
		end
		
		String parentNodeID		= wsettings.fMRRRootFolderID
		Integer categoryID		= wsettings.fWarehouseCategoryIdNew
		Integer sequenceAttrId	= wsettings.fSequenceNumberAttributeID
		
		if( IsUndefined( parentNodeID ) || IsUndefined( categoryID ) || IsUndefined( sequenceAttrId ) )
			return Assoc{"ok":false, "ErrMsg" : [WAREHOUSEDOCS_ERRMSG.SettingsError] }
		end
    	
		String stmt = 	" select top 1 ll.ID " + 
						" from DTreeCore dt " + 
						" INNER JOIN " + 
						"	(SELECT l2.ID, MAX(l2.VerNum) AS v FROM LLAttrData l2 GROUP BY l2.ID) mrev ON dt.DataID = mrev.ID " + 
						" INNER JOIN LLAttrData ll on ll.ID = dt.DataID and ll.DefID = %1 and ll.AttrID = %2 and ll.VerNum = mrev.v " +
						" inner join DTreeAncestors a on a.DataID = ll.ID " +
						" where ll.ValInt = %3 and dt.SubType = 136 and a.AncestorID = %4 and isnull(dt.Deleted,0) = 0 "
		
		
		stmt = Str.Format(stmt, categoryID, sequenceAttrID, sequenceValue, parentNodeID)
		
		Dynamic res = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false )
		
		if !res.ok
			return assoc{"ok":false, "errMsg":res.errMsg, "compound":Undefined}
		end
		if length(res.data) == 0
			return assoc{"ok":true, "errMsg":Undefined, "compound":Undefined}
		end
		
		res = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].ID)
		
		if IsError(res)
			return assoc{"ok":false, "errMsg":Str.String(res), "compound":Undefined}
		else		
			return assoc{"ok":true, "errMsg":Undefined, "compound":res}
		end
		
		return assoc{"ok":true, "errMsg":Undefined, "compound":Undefined}
	end

	public function Assoc checkMMRDocCanBeDeleted(object prgCtx, DAPINODE node )
				
		Assoc		rtnVal, res
		rtnVal.OK = TRUE
		rtnVal.ErrMsg = UNDEFINED
		rtnVal.ApiError = UNDEFINED
		rtnVal.reallyDelete = TRUE
		
		Assoc		settingsMRR = $Warehousedocs.SettingsUtils.getMRRSettings( prgCtx )
		assoc 		nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		
		if !(	(settingsMRR.FinanceMRRClassificationsID in nodeClssifications.classids) && \
				isDefined(settingsMRR.MRRCompTmpDirID) && isDefined(nodeClssifications.classids) )
			return rtnVal
		end
		
		DApinode	parentCompound = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.pPARENTID )
		
		if parentCompound.pSubtype != 136
			return rtnVal
		end
		
		String query = 
						" ;with maxVer as " + \
						" (select DocID, max(Version) [Version] from [dbo].[DVersData] where isnull(VerType, '')<>'otthumb' group by DocID) " + \
						" ,children as " + \
						" (select ParentID, count(*) cnt from [dbo].[DTreeCore] where isnull(Deleted,0) = 0 group by ParentID) " + \
						" select t.DataID, t.Name, v.MimeType, c.cnt sibs " + \
						" from [dbo].[DTreeCore] t " + \
						" left join maxVer on maxVer.DocID = t.DataID " + \
						" left join [dbo].[DVersData] v on v.DocID = t.DataID and v.Version = maxVer.Version and isnull(v.VerType, '')<>'otthumb' " + \ 
						" left join children c on c.ParentID = t.ParentID " + \
						" where t.DataID = :A1 "
						
		List params = { node.pID }
						
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false, params )
		
		if( !res.ok || length( res.data ) == 0 )
			return Assoc{"ok":false, "ErrMsg": [SSCOMMON.SQLError], "ApiError": [SSCOMMON.SQLError], "reallyDelete":FALSE }
		end
		
		if ( res.data[1].MimeType == "application/vnd.openxmlformats-officedocument.wordprocessingml.document" )
			rtnVal.OK = false
			rtnVal.reallyDelete = false
			if ( res.data[1].sibs > 1)
				rtnVal.ErrMsg = [WAREHOUSEDOCS_ERRMSG.MRRCompoundIsNotEmpty]
				rtnVal.ApiError = [WAREHOUSEDOCS_ERRMSG.MRRCompoundIsNotEmpty]
			else 
				rtnVal.ErrMsg = [WAREHOUSEDOCS_ERRMSG.MRRWordFileCannotBeDeleted]
				rtnVal.ApiError = [WAREHOUSEDOCS_ERRMSG.MRRWordFileCannotBeDeleted]
			end 
		end
		
		return rtnVal
	end
	
	
	public function Assoc checkMMRCompoundCanBeDeleted(object prgCtx, DAPINODE node )
				
		Assoc		rtnVal, res
		rtnVal.OK = TRUE
		rtnVal.ErrMsg = UNDEFINED
		rtnVal.ApiError = UNDEFINED
		rtnVal.reallyDelete = TRUE
		//Object 	adminCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		
		Assoc		settingsMRR = $Warehousedocs.SettingsUtils.getMRRSettings( prgCtx )
		assoc 		nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		
		if !(	(settingsMRR.FinanceMRRClassificationsID in nodeClssifications.classids) && \
				isDefined(settingsMRR.MRRCompTmpDirID) && isDefined(nodeClssifications.classids) )
			return rtnVal
		end
		
		String query = " select DataID from dbo.DTreeCore where ParentID = :A1 and Deleted = 0 "
						
		List params = { node.pID }
						
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false, params )
		
		if( !res.ok )
			return Assoc{"ok":false, "ErrMsg": [SSCOMMON.SQLError], "ApiError": [SSCOMMON.SQLError], "reallyDelete":FALSE }
		end
		
		if ( length( res.data ) > 0 )
			Dynamic		rec
			//DAPINODE 	node
			Object		llNode 
			
			for rec in res.data
				node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, rec.DataID)
				
				if IsError(node)
					return assoc{"ok":false, "errMsg": [WAREHOUSEDOCS_ERRMSG.CouldNotGetNode]}
				end
				
				llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
				res = 	llNode.CheckDelete( node )		
				if res.ok == false
					return assoc{"ok":false, "errMsg": [WAREHOUSEDOCS_ERRMSG.MRRCompoundCannotBeDeleted]}
				end
			end
		end
		
		return rtnVal
	end
		
	
	script UpdateCategories
		function Assoc UpdateCategories( \
			Object		prgCtx, \
			Integer		nodeID, \
			String		nodeName, \
			Integer		nodeSubType, \
			Integer		nodeVerNum, \
			Integer		nodeParentID, \
			Assoc		attrDef, \
			Assoc		attrData, \
			Boolean		isCreate = false )
			
			Assoc		ret, retVal
			Dynamic		result, wsettings = $Warehousedocs.SettingsUtils.getConstantsSettings( prgCtx )
			Object		attrDataObj
			List		catList, thisCat
			
			retVal.ok = true
			
			if( !( wsettings && isnotError( wsettings ) ) )
				return Assoc{"ok":false, "ErrMsg" : [WAREHOUSEDOCS_ERRMSG.SettingsError] }
			end
			if !( nodeSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes )
				return Assoc{"ok":true, "errMsg" : "" }
			end
			
			attrDataObj = $LLIApi.AttrData.New( prgCtx, nodeID, nodeVerNum )
			result = attrDataObj.DBGet()
			
			if ( result.OK )
				if ( !IsDefined( attrDef ) || !IsDefined( attrData ) )
					
					attrDef = attrDataObj.fDefinitions
					attrData = attrDataObj.fData
				end
			else
				return result
			end
			
			catList = Assoc.Keys( attrDef )

			for thisCat in catList
				
				Integer categoryId = thisCat[1]
				if ( categoryId == wsettings.fWarehouseCategoryIdNew )
					
					ret = CheckDocFolder( \
						prgCtx, \
						nodeID, \
						nodeParentID, \
						attrDef, \
						attrData)
			
					if !( ret.Ok )
						return assoc{ "ok":false, "errMsg":ret.errMsg }
					end
								
					ret = UpdateWarehouseCategory( \
						prgCtx, \
						nodeID, \
						nodeName, \
						nodeSubType, \
						nodeVerNum, \
						attrDef, \
						attrData, \	
						thisCat, \
						isCreate )
					
					if ( !ret.ok )
						return ret
					end
					attrDataObj.DBPut()
					return Assoc{
						"ok":true,
						"UpdateName" : ret.UpdateName,
						"NewNodeName" :ret.NewNodeName,
						"attrDef" : attrDef, \
						"attrData" : attrData \	
						}
				end
			end
			
			return Assoc{"ok":true, "errMsg" : "" }
		end
		
		// Update Warehouse Category
		function Assoc UpdateWarehouseCategory( \
			Object		prgCtx, \
			Integer		nodeID, \
			String		nodeName, \
			Integer		nodeSubType, \
			Integer		nodeVerNum, \
			Assoc		attrDef, \
			Assoc		attrData, \	
			List		thisCat, \
			Boolean		isCreate = false )
			
			Assoc		ret, retVal, catAttrs
			
			RecArray	arrayData
			Boolean		isMigrationProcess
			
			// Check if current user is ServiceUser
			ret = $SSCOMMON.Utils.GetSAPDMParam(prgCtx, "ServiceUserForMigration")
			if ret.ok
				arrayData = UAPI.GetUser( prgCtx.Usession().fSession, ret.data )
				if IsError( arrayData )
					isMigrationProcess = False
				else
					boolean yes = true, no = false
					isMigrationProcess = arrayData[1].ID != prgCtx.DSession().fUserID ? no : yes
				end
			else
				isMigrationProcess = False
			end
			
			retVal.ok = true
			
			// Get category attributes by names
			dynamic attrNames = $WAREHOUSEDOCS.Constants.fAttributeNames
			ret = .GetAttributes( attrDef, attrData, thisCat, attrNames ) 
			if ( !ret.ok )
				
				return ret
			end
			
			catAttrs = ret.Attrs
			
			if ( isMigrationProcess )
				// Save sequence settings into DB - should be uncommented during migration
				ret = SaveMigrationInfo( prgCtx, nodeID, thisCat, catAttrs )
				if ( ret.Ok )
					return assoc{ "ok" : true, "UpdateName" : false, "NewNodeName" : "" }
				end
				
				return ret
			end
			
			if( isCreate && isFeature( catAttrs, "Original document name" ) )
				ret = .UpdateAttributeValue(\
						prgCtx,\
						thisCat,\
						attrDef,\
						attrData,\
						catAttrs.( "Original document name" ).SetID,\
						catAttrs.( "Original document name" ).AttrDef,\
						nodeName )
						
				if ( isFeature( catAttrs, "Old Number" ) && ( IsUndefined( catAttrs.( "Old Number" ).Value[1] ) || Length( catAttrs.( "Old Number" ).Value[1] ) == 0 ) )
					if( isFeature( catAttrs, "Document Type" ) && IsDefined( catAttrs.( "Document Type" ).Value[1]) )
						ret = .GetDocumentTypeValues( \
							prgCtx, \
							catAttrs.( "Document Type" ).AttrDef.DictionaryTableName, \
							catAttrs.( "Document Type" ).AttrDef.CurrentPrimaryKey, \
							catAttrs.( "Document Type" ).Value[1] )
				
						if ( !ret.ok )
							return ret
						end
				
						String docTypeCode = ret.Code
						
						if( docTypeCode in { "PPE WO" } )
							String oldNum =  nodeName
							if oldNum[3] == "_"
								oldNum[3] = "/"
							end
							integer extStartPosition = Str.RChr( oldNum, "." )
							if extStartPosition > 0
								oldNum =  oldNum[1:(extStartPosition-1)]
							end
							
							ret = .UpdateAttributeValue(\
								prgCtx,\
								thisCat,\
								attrDef,\
								attrData,\
								catAttrs.( "Old Number" ).SetID,\
								catAttrs.( "Old Number" ).AttrDef,\
								oldNum )
								end

							if ( !ret.ok )
								return ret
							end
					end
				end
						
				ret = .GetAttributes( attrDef, attrData, thisCat, $WAREHOUSEDOCS.Constants.fAttributeNames )
				if ( !ret.ok )
					return ret
				end
				
				catAttrs = ret.Attrs
			end
			
			ret = .UpdateNodeName( prgCtx, nodeID, nodeName, attrDef, attrData, thisCat, catAttrs )
			string newNodeName
			boolean updateName
			if ( ret.Ok )
				updateName = ret.UpdateName
				newNodeName = ret.NewNodeName
			else
				return ret
			end
			
			return assoc{ "ok" : true, "UpdateName" : updateName, "NewNodeName" : newNodeName }
		end
		
		// Save only migration info direct to DB
		function Assoc SaveMigrationInfo(\
			Object 		prgCtx, \
			Integer 	nodeID, \
			List		thisCat, \
			Assoc		catAttrs )
			
			Assoc		ret
			Integer		categoryId, seqNumber
			String		docTypeCode	
			
			categoryId = thisCat[1]
			seqNumber = IsDefined( catAttrs.( "Sequence Number" ).Value ) ? catAttrs.( "Sequence Number" ).Value[1] : Undefined
			
			// Get current Document Type Code
			ret = .GetDocumentTypeValues( \
					prgCtx, \
					catAttrs.( "Document Type" ).AttrDef.DictionaryTableName, \
					catAttrs.( "Document Type" ).AttrDef.CurrentPrimaryKey, \
					catAttrs.( "Document Type" ).Value[1] )
			
			if ( !ret.Ok )
				
				return ret
			end
			
			docTypeCode = ret.Code
			
			RecArray attrs = RecArray.Create( { "Key", "ID", "Value" } )
			RecArray.AddRecord( attrs, { 1, -1, docTypeCode })
					
			if ( IsDefined( seqNumber ) )
				
				//ret = $TLDOCNUMBERING.Utils.SaveSequenceSettings( prgCtx, -1, categoryId, nodeID, seqNumber, 0, "", attrs )
				ret = $TLDOCNUMBERING.Utils.SaveSequenceSettingsWithoutCheckingUniqueness( prgCtx, -1, categoryId, nodeID, seqNumber, 0, attrs )			
				if ( !ret.ok )
					return ret
				end
			end
			
			return assoc{ "ok" : true}
		end
		
		function Assoc CheckDocFolder( \
			Object		prgCtx, \
			Integer		nodeID, \
			Integer		nodeParentID, \ 	 
			Assoc		fDef, \
			Assoc		fData
			)
			
			Dynamic		settings = $Warehousedocs.SettingsUtils.getConstantsSettings( prgCtx )
			if( !( settings && isnotError( settings ) ) )
				return Assoc{"ok":false, "ErrMsg" : [WAREHOUSEDOCS_ERRMSG.SettingsError] }
			end

			string	sqlStr =	" ;with maxVer as ( " + \
								" select ID, max(VerNum) VerNum from dbo.LLAttrData where DefID = :A1 group by ID " + \
								" ) " + \
								" select	x.CreationFolderId, isnull(docTypeFolder.DataID, 0) DocTypeFolderId, docTypeFolder.Name DocTypeFolderName, " + \
								"			isnull(yearFolder.DataID, 0) YearFolderId, yearFolder.Name YearFolderName, isnull(attrDocType.ValInt, 0) DocTypeId, dictDocumentTypes.Attr_Code DocTypeName " + \
								" from " + \
								"	(select :A2 CreationFolderId) x " + \
								" left join " + \
								"	(select t.DataID, t.Name, t.ParentID " + \
								"	from dbo.DTreeCore t " + \
								"	inner join dbo.DTreeAncestors anc on anc.DataID = :A3 and anc.AncestorID = t.DataID " + \
								"	where t.SubType = 0 and t.Deleted = 0) docTypeFolder on docTypeFolder.ParentID = :A4 " + \ 
								" left join " + \
								"	(select t1.DataID, t1.Name, t1.ParentID " + \
								"	from dbo.DTreeCore t1 " + \ 
								"	inner join dbo.DTreeAncestors anc1 on anc1.DataID = :A5 and anc1.AncestorID = t1.DataID " + \
								"	where t1.SubType = 0 and t1.Deleted = 0 ) yearFolder on yearFolder.ParentID = docTypeFolder.DataID " + \  
								" left join maxVer on maxVer.ID = isnull(docTypeFolder.DataID, 0) " + \
								" left join dbo.LLAttrData attrDocType on attrDocType.ID = maxVer.ID and attrDocType.VerNum = maxVer.VerNum and attrDocType.DefID = :A6 and attrDocType.AttrID = :A7 " + \
								" left join dbo.KPO_Warehouse_DocumentTypes dictDocumentTypes on dictDocumentTypes.Attr_RecordID = attrDocType.ValInt "
			
			List params = {
							settings.fWarehouseCategoryIdNew,	// A1 - Cat Id
							nodeParentID,						// A2 - Parent Id
							nodeParentID,						// A3 - Parent Id
							settings.fWarehouseRootFolderID,	// A4 - Root Id
							nodeParentID,						// A5 - Parent Id
							settings.fWarehouseCategoryIdNew,	// A6 - Cat Id
							settings.fDocumentTypeAttributeID }	// A7 - DocType AttrId
			
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false, params )
			
			if( !res.ok || length( res.data ) == 0 )
				return Assoc{"ok":false, "ErrMsg" : [WAREHOUSEDOCS_ERRMSG.DBError] }
			end
			
			List c, cat
			for c in Assoc.Keys( fDef ) 
				if c[1] == settings.fWarehouseCategoryIdNew
					cat = c
					break
				end
			end
			 
			if(IsUndefined( cat ) || length( cat ) == 0 )
				return Assoc{"ok":false, "ErrMsg" : [WAREHOUSEDOCS_ERRMSG.SettingsError] }
			end		
			 
			Integer docDocTypeVal = fData.( cat ).Values[ 1 ].( settings.fDocumentTypeAttributeID ).Values[ 1 ]
			Integer folderDocTypeVal = res.data[ 1 ].DocTypeId
			Integer folderYearId = res.data[ 1 ].YearFolderId
			
			if docDocTypeVal != folderDocTypeVal
				dynamic attrNames = $WAREHOUSEDOCS.Constants.fAttributeNames
				res = .GetAttributes( fDef, fData, cat, attrNames ) 
				if ( !res.ok )
					return res
				end
				
				Assoc catAttrs = res.Attrs
				res = .GetDocumentTypeValues( \
							prgCtx, \
							catAttrs.( "Document Type" ).AttrDef.DictionaryTableName, \
							catAttrs.( "Document Type" ).AttrDef.CurrentPrimaryKey, \
							docDocTypeVal )
							
				String docDocTypeCodeVal = res.Code
							
				res = .GetDocumentTypeValues( \
							prgCtx, \
							catAttrs.( "Document Type" ).AttrDef.DictionaryTableName, \
							catAttrs.( "Document Type" ).AttrDef.CurrentPrimaryKey, \
							folderDocTypeVal )
							
				String folderDocTypeCodeVal = res.Code
							
				if !( ( docDocTypeCodeVal == "MRR" || docDocTypeCodeVal == "MRRs" ) && ( folderDocTypeCodeVal == "MRR" || folderDocTypeCodeVal == "MRRs" ) )
					return Assoc{"ok":false, "errMsg" : str.Format( [WAREHOUSEDOCS_ERRMSG.CouldNotCreateDocInsideThisFolder], docDocTypeCodeVal, folderDocTypeCodeVal ) }
				end
							
			end 
			
			if folderYearId == 0
				return Assoc{"ok":false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotCreateDocOutsideYear] }
			end
			
			return Assoc{"ok":true, "errMsg" : "" }
		end
	endscript
	
	function Assoc GetAttributes( \
		Assoc		attrDef,\
		Assoc		attrData, \
		List		thisCat,\
		List		attrNames )
		
		assoc		retVal, ret, assocAttrs, attr, childAttr
		integer		i, setID
		
		retVal.Ok = False
		
		assocAttrs = Assoc.CreateAssoc( )
		if( !isFeature( attrDef, thisCat ) )
			list keys = Assoc.Keys( attrDef )
			if( length( keys ) > 0 && thisCat[ 1 ] == keys[ 1 ][ 1 ] )
				thisCat = keys[ 1 ]
			else
				return assoc{ "ok" : false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetCategory] }
			end
		end
		for attr in attrDef.( thisCat ).Children
			
			setID = 1
			if ( attr.Type != $AttrTypeSet )
				
				for i = 1 to Length( attrNames )
					
					if ( attr.DisplayName == attrNames[i] )
						
						assocAttrs.( attrNames[i] ) = Assoc.CreateAssoc( )
						
						assocAttrs.( attrNames[i] ).ID = attr.ID
						assocAttrs.( attrNames[i] ).SetID = setID
						
						//assocAttrs.( attrNames[i] ).AttrDef = Assoc.CreateAssoc( )
						assocAttrs.( attrNames[i] ).AttrDef = attr
						
						ret = .GetAttributeValue( \
								thisCat, \	
								attrDef, \
								attrData, \
								setID, \
								attr.ID )
						
						if ( !ret.ok )
							return ret
						end
						assocAttrs.( attrNames[i] ).Value = ret.Value
					end
				end
			else
				
				setID = attr.ID
				for childAttr in attr.Children	
					
					for i = 1 to Length( attrNames )
					//for attrName in Assoc.Keys( attrNames )
						
						if ( childAttr.DisplayName == attrNames[i] )
							
							assocAttrs.( attrNames[i] ).ID = childAttr.ID
							assocAttrs.( attrNames[i] ).SetID = setID
							
							assocAttrs.( attrNames[i] ).AttrDef = Assoc.CreateAssoc( )
							assocAttrs.( attrNames[i] ).AttrDef = childAttr
							
							ret = .GetAttributeValue( \
								thisCat, \	
								attrDef, \
								attrData, \
								setID, \
								childAttr.ID )
							
							if ( !ret.ok )
								return ret
							end
							if( attrNames[i] == "#" )
								string sqlStr = Str.Format(
									"select distinct ID from [LLAttrData] l where l.DefID=%1 and l.AttrID=%2 and ValStr=N'%3'",
									thisCat[1], attr.ID, ret.Value[1] )
								object prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
								dynamic res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
								if( res.ok && length( res.data ) > 1 )
									string newNN = str.format("N%1", $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber( prgCtx ))
									ret.Value = { newNN }
								end
							end
							assocAttrs.( attrNames[i] ).Value = ret.Value
						end
					end
				end
			end
		end
		
		return assoc{ "ok" : true, "Attrs" : assocAttrs }
	end
	
	// Get values of attribute
	function Assoc GetAttributeValue( \
		List		thisCat, \	
		Assoc		attrDef, \
		Assoc		attrData, \
		Integer		setID, \
		Integer		attrID )
		
		Assoc		retVal
		List		value
		
		retVal.Ok = True
		
		if ( setID == 1 )
			if IsDefined( attrData.( thisCat ).Values[ 1 ].( attrID ).Values )
				value = attrData.( thisCat ).Values[ 1 ].( attrID ).Values
			end
		else
			if IsDefined( attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values )
				value = attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values
			end
		end
		
		return assoc{ "ok" : true, "Value" : value }
	end
	
	public script updateNodeName
		function Assoc updateNodeName( \
			Object		prgCtx, \
			Integer		nodeID, \
			String		nodeName, \
			Assoc		attrDef, \
			Assoc		attrData, \	
			List		thisCat, \
			Assoc		catAttrs )
			
			Assoc 		ret
			Integer		categoryId = thisCat[1], seqNumber
			Integer		oldCategoryId = $Warehousedocs.SettingsUtils.getConstantsSettings( prgCtx ).fWarehouseCategoryId
			String		docTypeCode, docName, 
						wo = "N/A",// con, 
						vendName = "", PoNumFull = "", warehouse = ""
						//,pocon = "",coc = "", poline = ""
						
			dynamic		oldnumber
					
			string currentNickName = catAttrs.( "#" ).Value[1]
			string nickNameError = ""
			dapinode _node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID )
			if( isNotError( _node ) )
				dapinode _pNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, _node.pParentID )
				object llnode = $LLIAPI.LLNodeSubsystem.GetItem( _pNode.pSubType )
				assoc nodeData = llnode.NodeCategoriesGet( _pNode )
				assoc parAttrDef, parAttrData
				if ( nodeData.ok  )
					if ( IsDefined( nodeData.attrData ) )
						
						parAttrDef = nodeData.attrData.fDefinitions
						parAttrData = nodeData.attrData.fData
					end
				end
				boolean thisCatExists = false
				List parentCat
				for parentCat in Assoc.Keys( parAttrDef ) 
					if parentCat[1] == thisCat[1]
						thisCatExists = true
						break
					end
				end
				
				if thisCatExists
					assoc parCatAttrs = .GetAttributes( parAttrDef, parAttrData, thisCat, $WAREHOUSEDOCS.Constants.fAttributeNames )
					if( !parCatAttrs.ok )
						return parCatAttrs
					end
					parCatAttrs = parCatAttrs.attrs
					string parentNickName = parCatAttrs.( "#" ).Value[1]
					if( currentNickName == parentNickName ) 
						
						nickNameError = [WAREHOUSEDOCS_ERRMSG.NickNameError]
					end

				end
				
			end
			
	
			// Get current Document Type properties: Code and IsWarehouseDoc
			ret = .GetDocumentTypeValues( \
						prgCtx, \
						catAttrs.( "Document Type" ).AttrDef.DictionaryTableName, \
						catAttrs.( "Document Type" ).AttrDef.CurrentPrimaryKey, \
						catAttrs.( "Document Type" ).Value[1] )
			
			if ( !ret.ok )
				return ret
			end
			
			docTypeCode = ret.Code

			assoc sequenceData
			if( ( docTypeCode in { "ATSL", "CRT", "DEE", "DR", "MRR" } ) > 0 ) //WO Number
				ret = .GetContract( \
						prgCtx, \
						catAttrs.( "Contract" ).AttrDef.DictionaryTableName, \
						catAttrs.( "Contract" ).AttrDef.CurrentPrimaryKey, \
						categoryId, \
						catAttrs.( "Contract" ).AttrDef.ID, \
						catAttrs.( "Contract" ).AttrDef.DictionaryID, \
						catAttrs.( "Contract" ).Value[1] )
				
				if( docTypeCode == "CRT" && ( !ret.ok ) )
					assoc woRet = .GetWO( \
						prgCtx, \
						catAttrs.( "WO Number" ).AttrDef.DictionaryTableName, \
						catAttrs.( "WO Number" ).AttrDef.CurrentPrimaryKey, \
						catAttrs.( "WO Number" ).Value[1] )
					if ( !woRet.ok || !woRet.WoNum )
						return assoc{ "ok":false, "errMsg":ret.ErrMsg}
					end
				else
					if ( !ret.ok )
						return assoc{ "ok":false, "errMsg":ret.ErrMsg}
					end
				end
				
				PoNumFull = (ret.PoNumFull)?ret.PoNumFull:""
				vendName = ret.vendName
			end
			
			if( ( docTypeCode in { "MRR" } ) > 0 )
				if ( IsFeature(catAttrs, "PO lines") && IsDefined( catAttrs.( "PO lines" ).Value[1] ) )
						
					ret = .GetPOLines( \
								prgCtx, \
								catAttrs.( "PO lines" ).AttrDef.DictionaryTableName, \
								catAttrs.( "PO lines" ).AttrDef.CurrentPrimaryKey, \
								categoryId, \
								catAttrs.( "PO lines" ).AttrDef.ID, \
								catAttrs.( "PO lines" ).AttrDef.DictionaryID, \
								catAttrs.( "PO lines" ).Value[1] )
					
					if ( !ret.ok )
						return assoc{ "ok": false, "errMsg":ret.ErrMsg }
					end
				end
			end
			
			if( ( docTypeCode in { "MRR" } ) > 0 )
				if ( IsFeature(catAttrs, "Warehouse") )
					warehouse = catAttrs.( "Warehouse" ).Value[1]
					if( isUndefined( warehouse ) || warehouse == "" )
						return assoc{ "ok": false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetWarehouse] }
					end
				end
			end
			
			if( ( docTypeCode in { "AHN", "AMH", "ATSL", "DA4", "DEE", "DR", "GRN", "PID", "PPE WO", "SNT", "EDN", "VW" } ) > 0 )
				if ( IsFeature(catAttrs, "Old Number") )
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					oldnumber = ( isDefined( oldnumber ) ) ? oldnumber : ""
					if( !oldnumber )
						return assoc{ "ok": false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetOldNum] }
					end
				end
			end
			
			if( ( docTypeCode in { "AMH", "AMR", "ATSL", "AWM", "BMF", "BRF", "DTF", "MAF", "MDN", "MDN_BW", "MIR", "MMF", "MRF", "MRR", "MSDS", "PPE", "PRF", "REP", "REPS", "VTC", "WOA_WM" } ) > 0 )
				sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, oldCategoryId, nodeID, thisCat )
				if( !sequenceData.ok )
					return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
				end
				
				seqNumber = sequenceData.seqNumber
			end
			
			switch docTypeCode
				case "AFT" //Authorization for transfer
					//AFT-<#>
					if( nickNameError != "" )
						return assoc{ "ok":false, "errMsg":nickNameError } 
					end
					docName = Str.Format( "AFT-%1", currentNickName )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
					
				end
				case "AHN" // Asset Handover Note
					// AHN NNNN-YY
					docName = Str.Format( "AHN %1", oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "AMH" //Act of materials handover for responsible storage
					//AMH-<Sequence Number> <PO> <Old Number>
					//docName = Str.Format( "AMH-%1 %2 %3", .FillWithZero( seqNumber, 6 ),PoNumFull, oldnumber )
					docName = Str.Format( "AMH-%1 %2", .FillWithZero( seqNumber, 6 ), oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "AMR" //Authorization for materials receipt/return
					//AMR-<#>
					docName = Str.Format( "AMR-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "ATSL" //Authorization on Technical Specialist level
					//ATSL-<Sequence Number><PO><Old Number>
					docName = Str.Format( "ATSL-%1 %2 %3", .FillWithZero(seqNumber, 6), PoNumFull, oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "AWM" //Write-off Act of W&M assets
					//AWM-<Sequence Number>
					docName = Str.Format( "AWM-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "BMF" //Batch parameters modification
					//BMF-<Sequence Number>
					docName = Str.Format( "BMF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "BRF" //Balance Redistribution Form
					//BRF-<Sequence Number>
					docName = Str.Format( "BRF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "CRT" //Certificate
					string originalNodeName = ( isFeature( catAttrs, "Original document name" ) ) ? catAttrs.( "Original document name" ).Value[1] : Undefined
					docName = Str.Format( "Certificate_%1_%2", Str.ReplaceAll( PoNumFull, ' ', '_' ), originalNodeName )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "DA4" //NOTE FOR INTERNAL MOVEMENT OF LONG-TERM ASSETS
					//DA4-<Old Number>
					docName = Str.Format( "DA4-%1", oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "DEE" //Monthly report on materials movements stored on premises
					//DEE <PO> <Old Number>
					docName = Str.Format( "DEE %1 %2", PoNumFull, oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "DR" //Overage, Shortage or Discrepancy Report
					//DR <Old Number><PO>
					docName = Str.Format( "DR %1 %2", oldnumber, PoNumFull )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "DTF" //Disposal Transfer Form
					//DTF-<Sequence Number>
					docName = Str.Format( "DTF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "EDN" //Accompanying Delivery Note 
					//SNT-<Old Number><PO>
					if( isUndefined( oldnumber ) || oldnumber == '' )
						return assoc{ "ok":false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetOldNum] }
					end
					docName = Str.Format( "EDN-%1-%2", oldnumber, PoNumFull )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "GRN" // Goods Return Note
					//GRN-<Old Number>
					docName = Str.Format( "GRN-%1", oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "IPF" //Inspection Proposal Form
					// no rename
					return assoc{ "ok" : true, "UpdateName" : false, "NewNodeName" : docName }
				end
				case "MAF" //Maximo Adjustment Form
					//MAF-<Sequence Number>
					docName = Str.Format( "MAF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MDN" //Materials Delivery Note
					//MDN-<Sequence Number>
					docName = Str.Format( "MDN-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MDN_BW" //Materials Delivery Note from Bonded Warehouse
					//MDN_BW-<Sequence Number>
					docName = Str.Format( "MDN_BW-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MEM" //Memo
					// no rename
					return assoc{ "ok" : true, "UpdateName" : false, "NewNodeName" : docName }
				end
				case "MIR" //Materials inspection report
					//MIR-<Sequence Number>
					docName = Str.Format( "MIR-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MMF" //Maximo Material Master Form
					//MMF-<Sequence Number> (old# <Old Number>)
					docName = Str.Format( "MMF-%1(old#%2)", .FillWithZero(seqNumber, 6), oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MMT" //Minute of meeting
					// no rename
					return assoc{ "ok" : true, "UpdateName" : false, "NewNodeName" : docName }
				end
				case "MRF" //Material Relocation Form
					//MRF-<Sequence Number>
					docName = Str.Format( "MRF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MRR" //Materials Receiving Report
					//Assoc settingsMRR = $Warehousedocs.SettingsUtils.getSettingsMRR( prgCtx )
					//if( isUndefined( settingsMRR ) )
						//return assoc{ "ok":false, "errMsg":"MRR settings is undefined." }
					//end
					//MRR-<Sequence Number> <PO> <Old Number>
					//dapinode node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID )
					//assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
					//if(	settingsMRR.FinanceMRRClassificationsID in nodeClssifications.classids) && 
						//isDefined(settingsMRR.MRRCompTmpDirID) && isDefined(nodeClssifications.classids )
						//return assoc{ "ok": true, "UpdateName" : false }
					//end
					
					docName = Str.Format( "MRR-%1 %2 _%3", .FillWithZero( seqNumber, 6 ), PoNumFull, vendName )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName, "VendorName" : vendName}
				end
				case "MSDS" //Material Safety Data Sheet
					//MSDS-<Sequence Number>
					docName = Str.Format( "MSDS-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "PID" //Inventory Cycle Count Form
					//PID-<Old Number>
					docName = Str.Format( "PID-%1", oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "PPE" //Requesition for PPE
					//PPE-<Sequence Number>
					docName = Str.Format( "PPE-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "PPE WO" //PPE Work Order
					//PPE WO-<Old Number>
					docName = Str.Format( "PPE WO-%1", oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "PRF" //PPE relocation form
					//PRF-<Sequence Number>
					docName = Str.Format( "PRF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "PWO" // Preservation Work Order
					//PWO-<WO Number>
					if ( IsDefined( catAttrs.( "WO Number" ).Value[1] ) )
						
						ret = .GetWO( \
									prgCtx, \
									catAttrs.( "WO Number" ).AttrDef.DictionaryTableName, \
									catAttrs.( "WO Number" ).AttrDef.CurrentPrimaryKey, \
									catAttrs.( "WO Number" ).Value[1] )
								
						if ( ret.Ok )
							wo = ret.WoNum
						else
							return assoc{ "ok":false, "errMsg":ret.ErrMsg}
						end
					end
					docName = Str.Format( "PWO-%1", wo )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "REP" //Report
					//REP-<Sequence Number>
					docName = Str.Format( "REP-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "REPS" //Report for SAP
					//REPS-<Sequence Number>
					docName = Str.Format( "REPS-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "RFC" //Request for correction
					//RFC-<Sequence Number>  OLD
					if( nickNameError != "" )
						return assoc{ "ok":false, "errMsg":nickNameError }
					end
					docName = Str.Format( "RFC-%1", currentNickName )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "SNT" //Accompanying Delivery Note 
					//SNT-<Old Number><PO>
					if( isUndefined( oldnumber ) || oldnumber == '' )
						return assoc{ "ok":false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetOldNum] }
					end
					docName = Str.Format( "SNT-%1 %2", oldnumber, PoNumFull )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "VTC" //Valuation type change
					//VTC-<Sequence Number>
					//docName = Str.Format( "VTC-%1", seqNumber )
					docName = Str.Format( "VTC-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "VW" //VW
					//<Old Number>
					docName = Str.Format( "%1", oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "WOA_WM" //Write-off Act of W&M assets
					//WOA_WM-<Sequence Number>
					docName = Str.Format( "WOA_WM-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "WOF" //Work Order Issue Form
					//WOF<WO Number>
					if ( IsDefined( catAttrs.( "WO Number" ).Value[1] ) )
						
						ret = .GetWO( \
							prgCtx, \
							catAttrs.( "WO Number" ).AttrDef.DictionaryTableName, \
							catAttrs.( "WO Number" ).AttrDef.CurrentPrimaryKey, \
							catAttrs.( "WO Number" ).Value[1] )
								
						if ( ret.Ok )
							wo = ret.WoNum
						end
					else
						//return assoc{ "ok":false, "errMsg":"Attribute 'WO Number' was't find."}
					end
					
					docName = Str.Format( "WOF%1", wo )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				
				default
					// no rename
					return assoc{ "ok" : true, "UpdateName" : false, "NewNodeName" : docName }
				end
			end
			return assoc{ "ok" : true, "UpdateName" : false }
		end
		
		function assoc getNickNameNumber( 
			object prgCtx,
			dynamic catAttrs,
			dynamic attrDef,
			dynamic attrData,
			string docTypeCode,
			integer categoryId,
			integer nodeID,
			list thisCat
		)
			
			dynamic nnNumber = IsDefined( catAttrs.( "#" ).Value ) ? catAttrs.( "#" ).Value[1] : Undefined
			
			if( !isDefined( nnNumber ) || nnNumber == "" )
				return assoc{ "ok" : false, "nnNumber" : undefined, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetNickname] }
			end
			
			return assoc{ "ok" : true, "nnNumber" : nnNumber }
		end
		
		function assoc setSequenceNumber( 
			object prgCtx,
			dynamic catAttrs,
			dynamic attrDef,
			dynamic attrData,
			string docTypeCode,
			integer categoryId,
			integer oldCategoryId,
			integer nodeID,
			list thisCat
		)
			
			assoc ret
			dynamic seqNumber = IsDefined( catAttrs.( "Sequence Number" ).Value ) ? catAttrs.( "Sequence Number" ).Value[1] : Undefined
			
			recarray attrs = RecArray.Create( { "Key", "ID", "Value" } )
			RecArray.AddRecord( attrs, { 1, -1, docTypeCode } )
			
			if ( !IsDefined( seqNumber ) || seqNumber == 0 )
				
				ret = $TLDOCNUMBERING.Utils.GenerateSequenceNumberAndSave( prgCtx, -1, categoryId, nodeID, attrs, 0, false, oldCategoryId )
				if ( ret.ok )
					seqNumber = ret.NewSeqNo
				else
					return assoc{ "ok":false, "errMsg":ret.ErrMsg}
				end
				
				// Save Sequence Number attribute value
				ret = .UpdateAttributeValue(\
					prgCtx,\
					thisCat,\
					attrDef,\
					attrData,\
					catAttrs.( "Sequence Number" ).SetID,\
					catAttrs.( "Sequence Number" ).AttrDef,\
					seqNumber )
					
				if ( !ret.ok )
					return ret
				end
			else
				// Check Sequence Number uniqueness and save settings if OK
				ret = $TLDOCNUMBERING.Utils.CheckSequenceNumberUniquenessAndSave( prgCtx, -1, categoryId, nodeID, seqNumber, 0, attrs )
				if ( !ret.ok )
					return assoc{ "ok":false, "errMsg":ret.ErrMsg}
				elseif( ret.Exists )
					return assoc{ "ok":false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.SequenceNumberError] }
				end
			end
			return assoc{ "ok" : true, "seqNumber" : seqNumber }
		end
	endscript


end