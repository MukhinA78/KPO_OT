package WAREHOUSEDOCS::Utils

public object Utils inherits WAREHOUSEDOCS::warehousedocsRoot
	
	/*public function Assoc getSettings( Object prgCtx = $sscommon.Utils.GetAdminPrgCtx() )
		Dynamic ret = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings' ) 
		return ret
	end*/
	
	public function void emailLog( Dynamic msg )
		
		String		logName = 'MRR_email_log'
		String		message = Str.String( msg )
		
		message = Str.Format( "%1: %2", Date.DateToString( Date.Now(), "%d-%m-%Y %H:%M:%S" ), message )
		
		File logFile = File.Open( logName, File.AppendMode )
		
		if IsNotError( logFile )
			
			File.Write( logFile, message )
			File.Close( logFile )
		end
		
	end
	
	public function void _testGetTasksArray()
		
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Assoc		rtnVal = .getTasksArray( prgCtx )
		
		echo(Str.String(rtnVal))
		
	end
	
	public function Assoc getTasksArray( object prgCtx )
		
		Assoc		rtnVal = Assoc{"ok":true, "errMsg":""}
		RecArray	tasks = RecArray.Create({"TaskID","TaskName"})
		Assoc		settings = $Warehousedocs.SettingsUtils.getMRRSettings( prgCtx )
		List		taskTitle
		Assoc		mapInfo = $WFMain.WFAnalysisPkg.LoadWorkflowMapForAnalysis( prgCtx, settings.MRRMapID )
		Dynamic		task

		for task in mapInfo.mapData.TASKS
			if (task.SUBTYPE == 101)
				taskTitle = Str.Elements(task.TITLE,":")
				RecArray.AddRecord(tasks, {task.TASKID, Str.Trim(taskTitle[1])})
			end
		end
		
		RecArray.Sort(tasks, "TaskName", True)

		rtnVal.tasks = tasks
		
		return rtnVal
		
	end
	
	public script InitiateMRRWF
		function Assoc InitiateMRRWF( Object	prgCtx,\
				Integer	 	MapID, \
				DAPINODE	CompoundNode,\
				String		_type = undefined,\
				String	  	WFName = undefined,\
				Integer		pdfID = undefined,\
				String		pdfName = undefined)
			
			dapinode	mapDapi
			dynamic		result
			integer		WorkID
			object		dapiCtx	= prgCtx.DSession()
			
			Assoc retval = Assoc.CreateAssoc()
			retval.ok = true
			retval.ErrMsg = ''
			
			Assoc settings = $WAREHOUSEDOCS.SettingsUtils.getMRRSettings( prgCtx )
			mapDapi = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, MapID )
			
			Object tmpData = $WFMain.WFMapPkg.SetMapTempStorage( \
					prgCtx, \
					mapDapi, \
					0, \
					Undefined, \
					Undefined, \
					True )
			Record		  mapInfo = tmpData.mapInfo
			
			if !IsDefined(WFName)
				WFName =  CompoundNode.pNAME
			end
			
			//Add docID to CustomData
			
			if IsDefined(CompoundNode)
				Assoc wfinitiation = Assoc.CreateAssoc()
				wfinitiation.DocId = CompoundNode.pID
				wfinitiation.DocVersion = CompoundNode.pVERSIONNUM
				wfinitiation.pdfID = pdfID
				wfinitiation.pdfName = pdfName
				mapInfo.mapInfo.CUSTOMDATA.wfinitiation = wfinitiation
			end
			
			while Str.ByteLength(WFName) > 248
				WFName = WFName[1:length(WFName) - 1]
			end
			Assoc	ret = Assoc.CreateAssoc()
			ret.OK = true
			
			mapInfo.mapInfo.TITLE = WFName
			
			//Add Link on compound to attach WF
			
			Object	attchObj = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
			Object	attrObj = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
			Record p
			
			for p in mapInfo.WORK_PACKAGES
				if ( { p.Type, p.SubType } == { attchObj.fType, attchObj.fSubType } )
					
					if( isUndefined( p.USERDATA ) )
						retval.OK = false
						retval.ErrMsg = [WAREHOUSEDOCS_ERRMSG.WFInitError]
						break
					end
					
					Dynamic attachFolder = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, p.USERDATA, TRUE )
					
					if IsError(attachFolder)
						retval.OK = false
						retval.ErrMsg = Error.ErrorToString(attachFolder)
					else
						ret = CreateAlias( prgCtx, CompoundNode, attachFolder )
					end
					//break
				end
				
				if ( { p.Type, p.SubType } == { attrObj.fType, attrObj.fSubType } )
					
					if( isUndefined( p.USERDATA ) )
						retval.OK = false
						retval.ErrMsg = [WAREHOUSEDOCS_ERRMSG.WFInitError]
						break
					end
					
					Assoc	attrPkg = p.USERDATA.Content.RootSet
					Assoc	attrData = attrPkg.ValueTemplate.Values[1]
					Assoc	attr
					object llnode = $LLIApi.LLNodeSubsystem.GetItem( CompoundNode.pSubType )
					assoc nodeData = llnode.NodeCategoriesGet( CompoundNode )
					Dynamic cat, attrDataN = nodeData.attrData, attrN
					List	categories = Assoc.keys( attrDataN.fDefinitions )
					integer AttrWId//, CatId, AttrTypeId
					for cat in categories
						if( cat[1] == settings.FinanceMRRCategoryID )
							//CatId = settings.FinanceMRRCategoryID
							AttrWId = settings.AttrWarehouseID
							//AttrTypeId = settings.MRRTypeAttrID
							attrN = attrDataN.fData.(cat).Values[1].(AttrWId).Values[1]
						end
						if( cat[1] == settings.FinanceMRRCategoryID_OLD )
							//CatId = settings.FinanceMRRCategoryID_OLD
							AttrWId = settings.AttrWarehouseID_OLD
							//AttrTypeId = settings.MRRTypeAttrID_OLD
							attrN = attrDataN.fData.(cat).Values[1].(AttrWId).Values[1]
						end
					end
					
					for attr in attrPkg.Children
					
						if ( IsFeature( attr, "DisplayName" ) && IsDefined( attr.DisplayName ) )
							
							if ( attr.DisplayName == "DocID" )
								attrData.( attr.ID ).Values[1] = pdfID
							end
							
							if ( attr.DisplayName == "DocName" )
								attrData.( attr.ID ).Values[1] = Str.ReplaceAll(pdfName, '.pdf', '') //pdfName
							end
							
							if ( attr.DisplayName == "MRR Type" )
								attrData.( attr.ID ).Values[1] = _type
							end
							
							if ( attr.DisplayName == "Warehouse" )
								attrData.( attr.ID ).Values[1] = attrN
							end
						end
					end
					
					p.USERDATA.Content.RootSet.ValueTemplate.Values[1] = attrData
					
				end
			end
			
			
			
			result = $WebWork.WFPkg.StartWorkflow( prgCtx, mapInfo, MapID)
			if !IsError(result) && result.ok
				WorkID = result.WorkID
				retval.data = WorkID
			else
				retval.ok = false
				retval.ErrMsg = result.ErrMsg
				return retval
			end
			
			return retval
		end
		
		function Assoc CreateAlias( Object prgCtx, DAPINODE originalNode, Dynamic parentNode )
			
			Integer		result
			Assoc		retval
			DAPINODE	aliasNode
			
			if Isdefined( originalNode ) && Isdefined( parentNode )
				aliasNode = DAPI.AllocNode( prgCtx.DapiSess() )
				
				aliasNode.pName = originalNode.pName
				result = DAPI.AliasNode( originalNode, parentNode, aliasNode )
				
				if IsError( result )
					retval.ok = FALSE
					retval.errMsg = result
				else
					retval.ok = TRUE
				end
			end
			
			return( retval )
		end
	endscript
		
	public function Assoc DeleteSequence ( Object prgCtx, Integer categoryId, Integer nodeId )
		
		Assoc		retVal = Assoc.CreateAssoc()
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
		
		if ( !IsError( result ))
		
			retVal.Ok = True
		else
		
			retVal.Ok = False
			retVal.ErrMsg = ""
			retVal.ApiError = IsError( result ) ? result : Undefined
		end
		
		return retVal
	end
	
	public function Assoc PurgeSequence ( Object prgCtx, Integer nodeId )
		
		Dynamic	result
		String	query
		
		query	=	"delete from CN_Attributes where SequenceId = (select Id from CN_Sequences where DataId=%1);"
		query	+=	"delete from CN_Sequences where DataId=%1"
		query	=	str.format( query, nodeId)
		
		result	= $SSCOMMON.Utils.execSQL( prgCtx, this, query, true )
		return result
	end
	
	public function Assoc DeleteSequenceSettings(Object prgCtx, Integer nodeID, Integer nodeSubType, Integer nodeVerNum )
		Assoc		 ret, retVal, attrDef
		List		catList, thisCat
		Integer		categoryId
		Object		attrDataObj
		Dynamic		result
		RecArray	arrayData
		Boolean		isMigrationProcess
		
		retVal.Ok = True
		Dynamic	wsettings = $Warehousedocs.SettingsUtils.getConstantsSettings( prgCtx )
		if( !( wsettings && isnotError( wsettings ) ) )
			return Assoc{"OK":false, "ErrMsg" : [WAREHOUSEDOCS_ERRMSG.SettingsError] }
		end
		
		if ( nodeSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes )
			attrDataObj = $LLIApi.AttrData.New( prgCtx, nodeID, nodeVerNum )
			result = attrDataObj.DBGet()
			
			if ( result.OK )
				attrDef = attrDataObj.fDefinitions
			else
				retVal = result
			end
				
			if ( retVal.OK )
				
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
					if ( categoryId == wsettings.fWarehouseCategoryId && isMigrationProcess )
					
						//ret = .DeleteSequence ( prgCtx, categoryId, nodeID )
						ret = $TLDOCNUMBERING.Utils.ClearSequenceSettings( prgCtx, -1, categoryId, nodeID )
						if ( !ret.Ok )
							retVal.Ok = False
							retVal.ErrMsg = ret.ErrMsg
						end	
					end
				end
			end	
		end
		
		return retVal 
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
		
		Assoc		retVal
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
			retVal.Ok = True
			retVal.Code = Length(dataRecs) > 0 ? dataRecs[1].Code : Undefined
			retVal.IsWarehouseDoc = Length(dataRecs) > 0 ? ( dataRecs[1].IsWarehouseDoc == 1 ) : Undefined
		else
			retVal.Ok = False
			retVal.ErrMsg = [WAREHOUSEDOCS_ERRMSG.CouldNotGetDocumentTypeValues]
			retVal.ApiError = dataRecs
		end	
		
		return retVal
	end
	
	public function Assoc GetPO( \
		Object 		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		categoryID, \
		Integer		attrID, \
		Integer		dictID, \
		Integer		docID )
		
		Assoc		retVal
		String		query
		RecArray	dataRecs
		
		boolean isOldScheme = $KPODICTIONARIES.ChangeSchemaUtils.isOldSchemaValue( prgCtx, docID )
		if( isOldScheme )
			query =		" select " + $WAREHOUSEDOCS.Constants.fPoFieldName_Prefix + " + " + $WAREHOUSEDOCS.Constants.fPoFieldName_PO + " as Poline "
			query += 	" from " + tableName
			query += 	" where " + primaryKeyName + " = "
			query += 	" ( "
			query += 	" 	select top 1 RecID "
			query += 	" 	from PMEDocDictList p"
			query += 	" 	join " 
			query += 	" 	( "
			query += 	" 		select Max(Version) as maxVerNum, DocID, CatID, AttrID, DictID " 
			query += 	" 		from PMEDocDictList " 
			query += 	" 		group by DocID, CatID, AttrID, DictID " 
			query += 	" 	) q on q.maxVerNum = p.Version and q.DocID = p.DocID and q.CatID = p.CatID and q.AttrID = p.AttrID and q.DictID = p.DictID " 		
			query += 	" 	where p.CatID = " + Str.ValueToString(categoryID)
			query += 	" 	and p.AttrID = " + Str.ValueToString(attrID)
			query += 	" 	and p.DictID = " + Str.ValueToString(dictID)
			query += 	" 	and p.DocID = " + Str.ValueToString(docID)
			query += 	" )"
		else
			query =		" select " + $WAREHOUSEDOCS.Constants.fPoFieldName_Prefix + " + " + $WAREHOUSEDOCS.Constants.fPoFieldName_PO + " as Poline "
			query += 	", " + $WAREHOUSEDOCS.Constants.fPoFieldName_VendorName + " as VendName"
			query += 	" from " + tableName
			query += 	" where " + primaryKeyName + " = "
			query += 	" ( "
			query += 	" 	select top 1 RecordID 	from KPO_MDicts_Values p "
			query += 	str.format( "	where p.Value = %1 and  RecordID is not null ", docID )
			query += 	" )"
		end
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query )
		
		if( !IsError( dataRecs ) )
			retVal.Ok = True
			retVal.Poline = Length(dataRecs) > 0 ? dataRecs[1].Poline : Undefined
			retVal.VendName = Length(dataRecs) > 0 ? dataRecs[1].VendName : Undefined
		else
			retVal.Ok = False
			retVal.ErrMsg = [WAREHOUSEDOCS_ERRMSG.CouldNotGetPoValues]
			retVal.ApiError = dataRecs	
		end
		
		return retVal
	end
	
	public function Assoc GetPolines( \
		Object 		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		categoryID, \
		Integer		attrID, \
		Integer		dictID, \
		Integer		docID )
		
		Assoc		retVal
		String		query
		RecArray	dataRecs
		
		boolean isOldScheme = $KPODICTIONARIES.ChangeSchemaUtils.isOldSchemaValue( prgCtx, docID )
		if( isOldScheme )
			query =		" select " + $WAREHOUSEDOCS.Constants.fPolinesFieldName_PO2 + " + " + $WAREHOUSEDOCS.Constants.fPolinesFieldName_PO + " as Poline "
			query +=	" from " + tableName
			query +=	" where " + primaryKeyName + " = "
			query +=	" ( "
			query +=	" 	select top 1 RecID "
			query +=	" 	from PMEDocDictList p "	
			query +=	" 	join " 
			query +=	" 	( "
			query +=	" 		select Max(Version) as maxVerNum, DocID, CatID, AttrID, DictID " 
			query +=	" 		from PMEDocDictList " 
			query +=	" 		group by DocID, CatID, AttrID, DictID " 
			query +=	" 	) q on q.maxVerNum = p.Version and q.DocID = p.DocID and q.CatID = p.CatID and q.AttrID = p.AttrID and q.DictID = p.DictID " 		
			query +=	" 	where p.CatID = " + Str.ValueToString(categoryID)
			query +=	" 	and p.AttrID = " + Str.ValueToString(attrID)
			query +=	" 	and p.DictID = " + Str.ValueToString(dictID)
			query +=	" 	and p.DocID = " + Str.ValueToString(docID)
			query +=	" ) "
		else
			query =		" select " + $WAREHOUSEDOCS.Constants.fPolinesFieldName_PO2 + " + " + $WAREHOUSEDOCS.Constants.fPolinesFieldName_PO + " as Poline "
			query +=	" from " + tableName
			query +=	" where " + primaryKeyName + " = "
			query +=	" ( "
			query +=	" 	select top 1 RecordID 	from KPO_MDicts_Values p "
			query +=	str.format( "	where p.Value = %1 and  RecordID is not null ", docID )
			query +=	" )"
		end
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query )
	
		if( !IsError( dataRecs ) )
			retVal.Ok = True
			retVal.Poline = Length(dataRecs) > 0 ? dataRecs[1].Poline : Undefined
		else
			retVal.Ok = False
			retVal.ErrMsg = [WAREHOUSEDOCS_ERRMSG.CouldNotGetPolinesValues]
			retVal.ApiError = dataRecs
		end	
		
		return retVal
	end
	
	public function Assoc GetRoomType( \
		Object		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		keyValue )
		
		Assoc		retVal
		String		query
		RecArray	dataRecs
		
		query =		" select " + $WAREHOUSEDOCS.Constants.fRoomFieldName_Type + " as RoomType "
		query +=	" from " + tableName
		query +=	" where " + primaryKeyName + " = :A1"
		
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query, keyValue )
		
		if( !IsError( dataRecs ) )
			retVal.Ok = True
			retVal.RoomType = Length(dataRecs) > 0 ? dataRecs[1].RoomType : 0
		else
			retVal.Ok = False
			retVal.ErrMsg = [WAREHOUSEDOCS_ERRMSG.CouldNotGetRoomType]
			retVal.ApiError = dataRecs	
		end
		
		return retVal
	end
	
	public function Assoc GetWO( \
		Object 		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		keyValue )
		
		Assoc		retVal
		String		query
		RecArray	dataRecs
		
		query =		" select " + $WAREHOUSEDOCS.Constants.fWoFieldName_WONUM + " as WoNum "
		query +=	" from " + tableName
		query +=	" where " + primaryKeyName + " = :A1"
		
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query, keyValue )
		
		if( !IsError( dataRecs ) )
			retVal.Ok = True
			retVal.WoNum = Length(dataRecs) > 0 ? dataRecs[1].WoNum : ""
		else
			retVal.Ok = False
			retVal.ErrMsg = [WAREHOUSEDOCS_ERRMSG.CouldNotGetWONUM]
			retVal.ApiError = dataRecs	
		end
		
		return retVal
	end
	
	public function Assoc GetCON( \
		Object 		prgCtx, \
		String		tableName, \
		String		primaryKeyName, \
		Integer		keyValue )
		
		Assoc		retVal
		String		query
		RecArray	dataRecs
		
		
		query =		" select " + $WAREHOUSEDOCS.Constants.fConFieldName_PO + " as Con "
		query += 	" from " + tableName
		query += 	" where " + primaryKeyName + " = :A1"
		
		dataRecs = CAPI.Exec( prgCtx.fDbConnect.fConnection, query, keyValue )
		
		if( !IsError( dataRecs ) )
			retVal.Ok = True
			retVal.Con = Length(dataRecs) > 0 ? dataRecs[1].Con : ""
		else
			retVal.Ok = False
			retVal.ErrMsg = [WAREHOUSEDOCS_ERRMSG.CouldNotGetCon]
			retVal.ApiError = dataRecs	
		end
		
		return retVal
	end
	
	public function Assoc IsUserInGroup( \
		Object		prgCtx, \
		Integer		userID, \
		Integer		groupID )
		
		Assoc		retVal
		RecArray	arrayData
		Record		rec
		
		UAPISESSION	ses = prgCtx.Usession().fSession
		
		retVal.Found = False
		retVal.Ok = True
		
		arrayData = UAPI.MembershipListByID( ses, userID, 1 )
		
		if IsError( arrayData )
			retVal.Ok = False
			retVal.apiError = arrayData
			retVal.ErrMsg = ""
		else
			
			for rec in recArray
				
				if ( rec.ID == groupID ) 
					retVal.Found = True
					break
				end
			end
			
		end
		
		return retVal
	end
	
	public function Assoc SaveSequenceSettings(\
		Object 		prgCtx, \
		Integer 	attrId, \
		Integer 	objId, \
		Integer		categoryId, \
		Integer		seqNumber )
		
		Assoc		ret, retVal
		Integer		sequenceId	
		
		retVal.Ok = True
		
		ret = $TLDOCNUMBERING.Utils.GetSequenceId( prgCtx, attrId, categoryId, objId )
		if ( !ret.Ok )
			retVal.Ok = False
			retVal.ErrMsg = ret.ErrMsg
			return retVal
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
				retVal.Ok = False
				retVal.ErrMsg = ret.ErrMsg
				return retVal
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
				retVal.Ok = False
				retVal.ErrMsg = ret.ErrMsg
				return retVal
			end	
		end
		
		return retVal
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
		
		if ( result.OK )
			if ( attrSetID == 1 )
				rootDef.ValueTemplate.Values[ 1 ].( attr.ID ).Values[ 1 ] = value
			else
				rootDef.ValueTemplate.Values[ 1 ].( attrSetID ).Values[ 1 ].( attr.ID ).Values[ 1 ] = value
			end
			
			retVal.OK = True
		else
		
			retVal.OK = False
		end
		
		return retVal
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
			if ( nodeSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes )
				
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
					if ( categoryId == wsettings.fWarehouseCategoryId )
					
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
						
						if ( ret.ok )
							retVal.UpdateName = ret.UpdateName
							retVal.NewNodeName = ret.NewNodeName
							attrDataObj.DBPut()
						else
							retVal.ok = false
							retVal.ErrMsg = ret.ErrMsg
						end
						
						break
					end
				end
			end
			
			return retVal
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
			ret = .GetAttributes( attrDef, attrData, thisCat, $WAREHOUSEDOCS.Constants.fAttributeNames )
			if ( !ret.Ok )
				retVal.Ok = False
				retVal.ErrMsg = ret.ErrMsg
				return retVal
			else
				catAttrs = ret.Attrs
			end
			
			if ( !isMigrationProcess )
				if( isCreate && isFeature( catAttrs, "Original document name" ) )
					
					ret = .UpdateAttributeValue(\
							prgCtx,\
							thisCat,\
							attrDef,\
							attrData,\
							catAttrs.( "Original document name" ).SetID,\
							catAttrs.( "Original document name" ).AttrDef,\
							nodeName )
					ret = .GetAttributes( attrDef, attrData, thisCat, $WAREHOUSEDOCS.Constants.fAttributeNames )
					if ( !ret.Ok )
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					else
						catAttrs = ret.Attrs
					end
				end
				// Update node name - should be commented during migration
				ret = .UpdateNodeName( prgCtx, nodeID, nodeName, attrDef, attrData, thisCat, catAttrs )
				if ( ret.Ok )
					retVal.UpdateName = ret.UpdateName
					retVal.NewNodeName = ret.NewNodeName
				else
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
			else
				
				// Save sequence settings into DB - should be uncommented during migration
				ret = SaveMigrationInfo( prgCtx, nodeID, thisCat, catAttrs )
				if ( ret.Ok )
					retVal.UpdateName = False
					retVal.NewNodeName = ""
				else
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
			end
			
			return retVal
		end
		
		// Save only migration info direct to DB
		function Assoc SaveMigrationInfo(\
			Object 		prgCtx, \
			Integer 	nodeID, \
			List		thisCat, \
			Assoc		catAttrs )
			
			Assoc		ret, retVal
			Integer		categoryId, seqNumber
			String		docTypeCode	
			
			retVal.Ok = True
			categoryId = thisCat[1]
			seqNumber = IsDefined( catAttrs.( "Sequence Number" ).Value ) ? catAttrs.( "Sequence Number" ).Value[1] : Undefined
			
			// Get current Document Type Code
			ret = .GetDocumentTypeValues( \
					prgCtx, \
					catAttrs.( "Document Type" ).AttrDef.DictionaryTableName, \
					catAttrs.( "Document Type" ).AttrDef.CurrentPrimaryKey, \
					catAttrs.( "Document Type" ).Value[1] )
			
			if ( ret.Ok )
				docTypeCode = ret.Code
			else
				retVal.Ok = False
				retVal.ErrMsg = ret.ErrMsg
				return retVal
			end
			
			RecArray attrs = RecArray.Create( { "Key", "ID", "Value" } )
			RecArray.AddRecord( attrs, { 1, -1, docTypeCode })
					
			if ( IsDefined( seqNumber ) )
			
				//ret = $TLDOCNUMBERING.Utils.SaveSequenceSettings( prgCtx, -1, categoryId, nodeID, seqNumber, 0, "", attrs )
				ret = $TLDOCNUMBERING.Utils.SaveSequenceSettingsWithoutCheckingUniqueness( prgCtx, -1, categoryId, nodeID, seqNumber, 0, attrs )			
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
				end
			end
			
			return ( retVal )
		end
		
		// Get attributes by defs
		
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
						
						if ( ret.Ok )
							/*
							if( attrNames[i] == "#" )
								string sqlStr = Str.Format(
									"select distinct ID from [LLAttrData] l where l.DefID=%1 and l.AttrID=%2 and ValStr=N'%3'",
									thisCat[1], attr.ID, ret.Value[1] )
								object prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
								dynamic res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
								if( res.ok && length( res.data ) > 1 )
									string newNN = str.format("N%1", $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber( prgCtx ))
									ret.Value = {newNN}
								end
							end
							*/
							assocAttrs.( attrNames[i] ).Value = ret.Value
						else
							retVal.Ok = False
							retVal.ErrMsg = ret.ErrMsg
						end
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
							
							if ( ret.Ok )
								
								if( attrNames[i] == "#" )
									string sqlStr = Str.Format(
										"select distinct ID from [LLAttrData] l where l.DefID=%1 and l.AttrID=%2 and ValStr=N'%3'",
										thisCat[1], attr.ID, ret.Value[1] )
									object prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
									dynamic res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
									if( res.ok && length( res.data ) > 1 )
										string newNN = str.format("N%1", $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber( prgCtx ))
										ret.Value = {newNN}
									end
								end
								assocAttrs.( attrNames[i] ).Value = ret.Value
							else
								retVal.Ok = False
								retVal.ErrMsg = ret.ErrMsg
							end
						end
					end
				end
			end
		end
		
		retVal.Ok = True
		retVal.Attrs = assocAttrs
		
		return ( retVal )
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
		
		retVal.Ok = True
		retVal.Value = value
		
		return retVal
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
			
			Assoc		ret, retVal
			Integer		categoryId, seqNumber
			String		docTypeCode, docName, wo = "N/A", poline, con, vendName
			dynamic		oldnumber
			
			retVal.Ok = true
			retVal.UpdateName = False
			
			categoryId = thisCat[1]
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
				assoc parCatAttrs = .GetAttributes( parAttrDef, parAttrData, thisCat, $WAREHOUSEDOCS.Constants.fAttributeNames )
				if( !parCatAttrs.ok )
					return parCatAttrs 
				end
				parCatAttrs = parCatAttrs.attrs
				string parentNickName = parCatAttrs.( "#" ).Value[1]
				if( currentNickName == parentNickName ) 
					
					nickNameError = [WAREHOUSEDOCS_ERRMSG.NickNameError]
				end
				parCatAttrs = ret.Attrs
			end
			
			// Get current Document Type properties: Code and IsWarehouseDoc
			ret = .GetDocumentTypeValues( \
						prgCtx, \
						catAttrs.( "Document Type" ).AttrDef.DictionaryTableName, \
						catAttrs.( "Document Type" ).AttrDef.CurrentPrimaryKey, \
						catAttrs.( "Document Type" ).Value[1] )
			
			if ( ret.ok )
				retVal.ok = true
				docTypeCode = ret.Code
			else
				return assoc{ "ok":false, "errMsg":ret.ErrMsg}
			end
			assoc sequenceData
			switch docTypeCode
				case "AFT" //Authorization for transfer
					if( nickNameError != "" )
						return assoc{ "ok":false, "errMsg" : nickNameError } 
					end
					docName = Str.Format( "AFT-%1", currentNickName )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
					
				end
				case "AMH" //Act of materials handover for responsible storage
					//AMH-<Sequence Number> <PO> <Old Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					ret = .GetPo( \
						prgCtx, \
						catAttrs.( "PO" ).AttrDef.DictionaryTableName, \
						catAttrs.( "PO" ).AttrDef.CurrentPrimaryKey, \
						categoryId, \
						catAttrs.( "PO" ).AttrDef.ID, \
						catAttrs.( "PO" ).AttrDef.DictionaryID, \
						catAttrs.( "PO" ).Value[1] )
					
					if ( ret.ok )
						poline = ret.Poline
						if( isUndefined( poline ) || poline == '' )
							//return assoc{ "ok":false, "errMsg":"Attribute 'PO' was't fill."}
						end
					else
						//return assoc{ "ok":false, "errMsg":ret.ErrMsg}
					end
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					if( isUndefined( oldnumber ) || oldnumber == '' )
						//return assoc{ "ok":false, "errMsg":"Attribute 'Old Number' was't fill."}
					end
					//docName = Str.Format( "AMH-%1 %2 %3", seqNumber, poline, oldnumber )
					docName = Str.Format( "AMH-%1 %2 %3", .FillWithZero(seqNumber, 6), poline, oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "AMR" //Authorization for materials receipt/return
					//AMR-<#>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "AMR-%1", seqNumber )
					docName = Str.Format( "AMR-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "ATSL" //Authorization on Technical Specialist level
					//ATSL-<Sequence Number><PO><Old Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					ret = .GetPo( \
						prgCtx, \
						catAttrs.( "PO" ).AttrDef.DictionaryTableName, \
						catAttrs.( "PO" ).AttrDef.CurrentPrimaryKey, \
						categoryId, \
						catAttrs.( "PO" ).AttrDef.ID, \
						catAttrs.( "PO" ).AttrDef.DictionaryID, \
						catAttrs.( "PO" ).Value[1] )
					
					if ( ret.ok )
						poline = ret.Poline
						if( isUndefined( poline ) || poline == '' )
							//return assoc{ "ok":false, "errMsg":"Attribute 'PO' was't fill."}
						end
					else
						return assoc{ "ok":false, "errMsg":ret.ErrMsg}
					end
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					if( isUndefined( oldnumber ) || oldnumber == '' )
						//return assoc{ "ok":false, "errMsg":"Attribute 'Old Number' was't fill."}
					end
					//docName = Str.Format( "ATSL-%1 %2 %3", seqNumber, poline, oldnumber )
					docName = Str.Format( "ATSL-%1 %2 %3", .FillWithZero(seqNumber, 6), poline, oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "BMF" //Batch parameters modification
					//BMF-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "BMF-%1", seqNumber )
					docName = Str.Format( "BMF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "BRF" //Balance Redistribution Form
					//BRF-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "BRF-%1", seqNumber )
					docName = Str.Format( "BRF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "CRT" //Certificate
					//Certificate __ <Poline> __ <Call-off> __ <Document Name>
					if ( IsFeature(catAttrs, "Call-off") && IsDefined( catAttrs.( "Call-off" ).Value[1] ) )
						
						ret = .GetCON( \
									prgCtx, \
									catAttrs.( "Call-off" ).AttrDef.DictionaryTableName, \
									catAttrs.( "Call-off" ).AttrDef.CurrentPrimaryKey, \
									catAttrs.( "Call-off" ).Value[1] )
								
						if ( ret.Ok )
							con = ret.Con
						else
							//return assoc{ "ok":false, "errMsg":ret.ErrMsg}
						end
					end
					/*
					ret = .GetPolines( \
						prgCtx, \
						catAttrs.( "Polines" ).AttrDef.DictionaryTableName, \
						catAttrs.( "Polines" ).AttrDef.CurrentPrimaryKey, \
						categoryId, \
						catAttrs.( "Polines" ).AttrDef.ID, \
						catAttrs.( "Polines" ).AttrDef.DictionaryID, \
						catAttrs.( "Polines" ).Value[1] )
					*/
					ret = .GetPo( \
						prgCtx, \
						catAttrs.( "PO" ).AttrDef.DictionaryTableName, \
						catAttrs.( "PO" ).AttrDef.CurrentPrimaryKey, \
						categoryId, \
						catAttrs.( "PO" ).AttrDef.ID, \
						catAttrs.( "PO" ).AttrDef.DictionaryID, \
						catAttrs.( "PO" ).Value[1] )
					if ( ret.ok )
						poline = ret.Poline
					else
						//return assoc{ "ok":false, "errMsg":ret.ErrMsg}
					end
					string originalNodeName = ( isFeature( catAttrs, "Original document name" ) ) ? catAttrs.( "Original document name" ).Value[1] : Undefined
					docName = Str.Format( "Certificate __ %1 __ %2 __ %3", poline, con, originalNodeName )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "DA4" //NOTE FOR INTERNAL MOVEMENT OF LONG-TERM ASSETS
					//DA4-<Old Number>
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					if( isUndefined( oldnumber ) || oldnumber == '' )
						//return assoc{ "ok":false, "errMsg":"Attribute 'Old Number' was't fill."}
					end
					docName = Str.Format( "DA4-%1", oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "DEE" //Monthly report on materials movements stored on premises
					//DEE <PO> <Old Number>
					ret = .GetPo( \
						prgCtx, \
						catAttrs.( "PO" ).AttrDef.DictionaryTableName, \
						catAttrs.( "PO" ).AttrDef.CurrentPrimaryKey, \
						categoryId, \
						catAttrs.( "PO" ).AttrDef.ID, \
						catAttrs.( "PO" ).AttrDef.DictionaryID, \
						catAttrs.( "PO" ).Value[1] )
					
					if ( ret.ok )
						poline = ret.Poline
						if( isUndefined( poline ) || poline == '' )
							//return assoc{ "ok":false, "errMsg":"Attribute 'PO' was't fill."}
						end
					else
						//return assoc{ "ok":false, "errMsg":ret.ErrMsg}
					end
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					if( isUndefined( oldnumber ) || oldnumber == '' )
						//return assoc{ "ok":false, "errMsg":"Attribute 'Old Number' was't fill."}
					end
					docName = Str.Format( "DEE %1 %2", poline, oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "DTF" //Disposal Transfer Form
					//DTF-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "DTF-%1", seqNumber )
					docName = Str.Format( "DTF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "GRN" // Goods Return Note
					//GRN-<Old Number>
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					if( isUndefined( oldnumber ) || oldnumber == '' )
						//return assoc{ "ok":false, "errMsg":"Attribute 'Old Number' was't fill."}
					end
					docName = Str.Format( "GRN-%1", oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "PID" //Inventory Cycle Count Form
					//PID-<Old Number>
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					if( isUndefined( oldnumber ) || oldnumber == '' )
						//return assoc{ "ok":false, "errMsg":"Attribute 'Old Number' was't fill."}
					end
					docName = Str.Format( "PID-%1", oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "IPF" //Inspection Proposal Form
					// no rename
					return assoc{ "ok" : true, "UpdateName" : false, "NewNodeName" : docName }
				end
				case "MAF" //Maximo Adjustment Form
					//MAF-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "MAF-%1", seqNumber )
					docName = Str.Format( "MAF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MDN" //Materials Delivery Note
					//MDN-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "MDN-%1", seqNumber )
					docName = Str.Format( "MDN-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MDN_BW" //Materials Delivery Note from Bonded Warehouse
					//MDN_BW-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "MDN_BW-%1", seqNumber )
					docName = Str.Format( "MDN_BW-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MEM" //Memo
					// no rename
					return assoc{ "ok" : true, "UpdateName" : false, "NewNodeName" : docName }
				end
				case "MIR" //Materials inspection report
					//MIR-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "MIR-%1", seqNumber )
					docName = Str.Format( "MIR-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MMF" //Maximo Material Master Form
					//MMF-<Sequence Number> (old# <Old Number>)
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					//docName = Str.Format( "MMF-%1(old#%2)", seqNumber, oldnumber )
					docName = Str.Format( "MMF-%1(old#%2)", .FillWithZero(seqNumber, 6), oldnumber )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MMT" //Minute of meeting
					// no rename
					return assoc{ "ok" : true, "UpdateName" : false, "NewNodeName" : docName }
				end
				case "MRF" //Material Relocation Form
					//MRF-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "MRF-%1", seqNumber )
					docName = Str.Format( "MRF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "MRR" //Materials Receiving Report
					//MRR-<Sequence Number> <PO> <Old Number>
					ret = .GetPo( \
						prgCtx, \
						catAttrs.( "PO" ).AttrDef.DictionaryTableName, \
						catAttrs.( "PO" ).AttrDef.CurrentPrimaryKey, \
						categoryId, \
						catAttrs.( "PO" ).AttrDef.ID, \
						catAttrs.( "PO" ).AttrDef.DictionaryID, \
						catAttrs.( "PO" ).Value[1] )
					
					if ( ret.ok )
						poline = ret.Poline
						vendName = ret.VendName
						if( isUndefined( poline ) || poline == '' )
							//return assoc{ "ok":false, "errMsg":"Attribute 'PO' was't fill."}
						end
					else
						//return assoc{ "ok":false, "errMsg":ret.ErrMsg}
					end
					if ( IsFeature(catAttrs, "Call-off") && IsDefined( catAttrs.( "Call-off" ).Value[1] ) )
						
						ret = .GetCON( \
									prgCtx, \
									catAttrs.( "Call-off" ).AttrDef.DictionaryTableName, \
									catAttrs.( "Call-off" ).AttrDef.CurrentPrimaryKey, \
									catAttrs.( "Call-off" ).Value[1] )
						
						if ( ret.Ok )
							con = ret.Con
						else
							//return assoc{ "ok":false, "errMsg":ret.ErrMsg}
						end
					end
					
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "MRR-%1 %2 %3", seqNumber, poline, ( oldnumber ) ? oldnumber : "" )
					if isUnDefined( con ) || Str.Trim( con ) == ''
						docName = Str.Format( "MRR-%1 %2 _%3 %4", .FillWithZero(seqNumber, 6), poline, vendName, ( oldnumber ) ? oldnumber : "" )
					else
						docName = Str.Format( "MRR-%1 %2 %3 _%4 %5", .FillWithZero(seqNumber, 6), poline, con, vendName, ( oldnumber ) ? oldnumber : "" )
					end
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName, "VendorName" : vendName}
				end
				case "MSDS" //Material Safety Data Sheet
					//MSDS-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "MSDS-%1", seqNumber )
					docName = Str.Format( "MSDS-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "DR" //Overage, Shortage or Discrepancy Report
					//DR <Old Number><PO>
					ret = .GetPo( \
						prgCtx, \
						catAttrs.( "PO" ).AttrDef.DictionaryTableName, \
						catAttrs.( "PO" ).AttrDef.CurrentPrimaryKey, \
						categoryId, \
						catAttrs.( "PO" ).AttrDef.ID, \
						catAttrs.( "PO" ).AttrDef.DictionaryID, \
						catAttrs.( "PO" ).Value[1] )
					
					if ( ret.ok )
						poline = ret.Poline
						if( isUndefined( poline ) || poline == '' )
							//return assoc{ "ok":false, "errMsg":"Attribute 'PO' was't fill."}
						end
					else
						//return assoc{ "ok":false, "errMsg":ret.ErrMsg}
					end
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					if( isUndefined( oldnumber ) || oldnumber == '' )
						//return assoc{ "ok":false, "errMsg":"Attribute 'Old Number' was't fill."}
					end
					docName = Str.Format( "DR %1 %2", oldnumber, poline )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "PPE" //Requesition for PPE
					//PPE-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "PPE-%1", seqNumber )
					docName = Str.Format( "PPE-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "PRF" //PPE relocation form
					//PRF-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "PRF-%1", seqNumber )
					docName = Str.Format( "PRF-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "REP" //Report
					//REP-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "REP-%1", seqNumber )
					docName = Str.Format( "REP-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "REPS" //Report for SAP
					//REPS-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "REPS-%1", seqNumber )
					docName = Str.Format( "REPS-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "RFC" //Request for correction
					if( nickNameError != "" )
						return assoc{ "ok":false, "errMsg":nickNameError }
					end
					docName = Str.Format( "RFC-%1", currentNickName )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "VTC" //Valuation type change
					//VTC-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "VTC-%1", seqNumber )
					docName = Str.Format( "VTC-%1", .FillWithZero(seqNumber, 6) )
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
							if( isUndefined( wo ) || wo == '' )
								//return assoc{ "ok":false, "errMsg":"Attribute 'WO Number' was't fill."}
							end
						else
							//return assoc{ "ok":false, "errMsg":ret.ErrMsg}
						end
					else
						//return assoc{ "ok":false, "errMsg":"Attribute 'WO Number' was't find."}
					end
					
					docName = Str.Format( "WOF%1", wo )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "WOA_WM" //Write-off Act of W&M assets
					//WOA_WM-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "WOA_WM-%1", seqNumber )
					docName = Str.Format( "WOA_WM-%1", .FillWithZero(seqNumber, 6) )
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
							if( isUndefined( wo ) || wo == '' )
								//return assoc{ "ok":false, "errMsg":"Attribute 'WO Number' was't fill."}
							end
						else//
							return assoc{ "ok":false, "errMsg":ret.ErrMsg}
						end
					else
						//return assoc{ "ok":false, "errMsg":"Attribute 'WO Number' was't find."}
					end
					docName = Str.Format( "PWO-%1", wo )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "SNT" //Accompanying Delivery Note 
					//SNT-<Old Number><PO>
					ret = .GetPo( \
						prgCtx, \
						catAttrs.( "PO" ).AttrDef.DictionaryTableName, \
						catAttrs.( "PO" ).AttrDef.CurrentPrimaryKey, \
						categoryId, \
						catAttrs.( "PO" ).AttrDef.ID, \
						catAttrs.( "PO" ).AttrDef.DictionaryID, \
						catAttrs.( "PO" ).Value[1] )
					
					if ( ret.ok )
						poline = ret.Poline
						if( isUndefined( poline ) || poline == '' )
							//return assoc{ "ok":false, "errMsg":"Attribute 'PO' was't fill."}
						end
					else
						//return assoc{ "ok":false, "errMsg":ret.ErrMsg}
					end
					oldnumber = catAttrs.( "Old Number" ).Value[1]
					if( isUndefined( oldnumber ) || oldnumber == '' )
						return assoc{ "ok":false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetOldNum]}
					end
					docName = Str.Format( "SNT-%1 %2", oldnumber, poline )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				case "AWM" //Write-off Act of W&M assets
					//AWM-<Sequence Number>
					sequenceData = setSequenceNumber( prgCtx, catAttrs, attrDef, attrData, docTypeCode, categoryId, nodeID, thisCat )
					if( !sequenceData.ok )
						return assoc{ "ok":false, "errMsg":sequenceData.errMsg }
					end
					seqNumber = sequenceData.seqNumber
					//docName = Str.Format( "AWM-%1", seqNumber )
					docName = Str.Format( "AWM-%1", .FillWithZero(seqNumber, 6) )
					return assoc{ "ok": true, "UpdateName" : true, "NewNodeName" : docName }
				end
				default
					// no rename
					return assoc{ "ok" : true, "UpdateName" : false, "NewNodeName" : docName }
				end
			end
			return retVal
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
			integer nodeID,
			list thisCat
		)
			
			assoc ret
			dynamic seqNumber = IsDefined( catAttrs.( "Sequence Number" ).Value ) ? catAttrs.( "Sequence Number" ).Value[1] : Undefined
			
			recarray attrs = RecArray.Create( { "Key", "ID", "Value" } )
			RecArray.AddRecord( attrs, { 1, -1, docTypeCode } )
			
			if ( !IsDefined( seqNumber ) || seqNumber == 0 )
				
				ret = $TLDOCNUMBERING.Utils.GenerateSequenceNumberAndSave( prgCtx, -1, categoryId, nodeID, attrs, 0, false )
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
					return assoc{ "ok":false, "errMsg":ret.ErrMsg}
				end
			else
				// Check Sequence Number uniqueness and save settings if OK
				ret = $TLDOCNUMBERING.Utils.CheckSequenceNumberUniquenessAndSave( prgCtx, -1, categoryId, nodeID, seqNumber, 0, attrs )
				if ( !ret.ok )
					return assoc{ "ok":false, "errMsg":ret.ErrMsg}
				elseif( ret.Exists )
					return assoc{ "ok":false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.SequenceNumberError]}
				end
			end
			return assoc{ "ok" : true, "seqNumber" : seqNumber }
		end
	endscript
end