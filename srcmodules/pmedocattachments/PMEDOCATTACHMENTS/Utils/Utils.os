package PMEDOCATTACHMENTS::Utils

public object Utils inherits PMEDOCATTACHMENTS::PMEDOCATTACHMENTSRoot
	
	public function integer getCountVersions( Object prgCtx, integer nodeId )
		
		Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, nodeId )
		if( isError( node ) || isUndefined( node ) )
			return 0
		end
		Assoc data = llNode.NodeVersionsPagination( node, 1, 25 )
		if( data.ok )
			return data.totalCount
		end
		return 1
	end
	
	public function integer getCountAttachments( Object prgCtx, integer nodeId )
		
		string sqlStr = "select count( * ) rCount from [RM_DocXRef]  where DataID = %1 and DocXRefTyp = 'ATTACHMENT'"
		sqlStr = str.format( sqlStr, nodeId )
		Assoc	res	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		integer ret = 0
		if( res.ok and Length( res.data ) > 0 )
			ret = res.data[1].rCount
		end
		return ret
	end
	
	public function Assoc getKPOKPOModifiedBy( Object prgCtx = $Doctemplates.Util.getPrgCtx(), integer nodeId = 2169532 )
		
		Assoc ret
		ret.ok = false
		string sqlStr = "select dt.Name, dt.DataID, dt.ModifyDate, dt.ModifiedBy from DTreeCore dt where dt.DataID = %1"
		sqlStr = str.format( sqlStr, nodeId )
		Assoc	res	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( res.ok and Length( res.data ) > 0 )
			ret.data = res.data[1]
			ret.ok = true
		end
		return ret
	end
	
	public function Dynamic getMEUpdateAttachLogData(	Object prgCtx, Integer startRow, Integer endRow, 
																	String typeFilter, String messageFilter, 
																	String dateFrom, String dateTo )
		
		String		typeFilterFilterSql = " and upper( l.[Type] ) like upper(N'%" + typeFilter + "%') "
		String		messageFilterSql = " and upper( l.[Message] ) like upper(N'%" + messageFilter + "%') "
		String		dateFilterSql = " and l.[LogDate] >= '" + dateFrom + "' and l.[LogDate] <='" + dateTo + "' "
		String		sqlStr =	"with AllRecords as " 
					sqlStr +=	"( "
					sqlStr +=	"select row_number() over( order by LogDate desc ) as RowNumber "
					sqlStr +=	",l.[Type] "
					sqlStr +=	",l.[Message] "
					sqlStr +=	",l.[LogDate] "
					sqlStr +=	"from [PMEUpdateAttachLog] as l "
					sqlStr +=	"where (1 = 1) "
					if( typeFilter )
						sqlStr += typeFilterFilterSql
					end
					if( messageFilter )
						sqlStr += messageFilterSql
					end
					if( dateFrom && dateTo )
						sqlStr += dateFilterSql
					end
					
					sqlStr +=	") "
					sqlStr +=	"select * from AllRecords "
					sqlStr +=	"where RowNumber BETWEEN " + Str.String( startRow ) + " AND " + Str.String( endRow ) + " "
					sqlStr +=	"order by LogDate desc "
		String		sqlCount = "select count(*) as totalCount from [PMEUpdateAttachLog] as l "
					sqlCount += "where ( 1 = 1 ) "
					if( typeFilter )
						sqlCount += typeFilterFilterSql
					end
					if( messageFilter )
						sqlCount += messageFilterSql
					end
					if( dateFrom && dateTo )
						sqlCount += dateFilterSql
					end
		Assoc		recordsData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false ), \
					totalCountData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlCount, false )
		return Assoc{ 
			"recordsData": recordsData,
			"totalCountData": totalCountData
		}
	end
	
	public function Dynamic PurRecordToPMEUpdateAttachLog( Object prgCtx, String typ, String message )
		
		Assoc		ret
		message		= Str.ReplaceAll( message, "'", "''")
		typ		= Str.ReplaceAll( typ, "'", "''")
		String		sqlStr = "insert into [PMEUpdateAttachLog]( Type, Message, LogDate ) values ( "
		sqlStr += "N'" 
		sqlStr += ( typ ) ? typ : ""
		sqlStr += "', "
		
		sqlStr += "N'" 
		sqlStr += ( message ) ? message : ""
		sqlStr += "', "
		
		sqlStr += " :A1 )"
		ret	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, {Date.Now() } )
		return ret
	end
	
	public function	assoc updateAttachSubFolderRightsPartial(  Object prgCtx, List row )
		
		Dynamic		checkVal, item
		List 		newCacheContent = {}
		Integer		cacheID, i = 1, count = 0, countUpdated = Length( row )
		Boolean		isFind = false
		
		for item in row
			
			DAPINODE pN = DAPI.GetNodeByID( prgCtx.DSession().fSession, item )
			List els = Str.Elements(pN.pName,"_")
			Integer	pID
			if( Length( els ) > 0 )
				pID = Str.StringToValue( els[ Length( els) ] )
			end  
			if( pID )
				$PMEDOCATTACHMENTS.Utils.setAttachPermission( prgCtx, pID )
			end
		end
		// clear partial cache
		checkVal = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'UPDTERIGHTSCACHEID' )
		if( !checkVal )
			return assoc{'ok':true, 'errMsg':''}
		end
		
		cacheID = checkVal
		checkVal = Assoc{"ok":true}
		i = 1
		while ( i < 5 && checkVal.ok  )
			checkVal = $LLIApi.CacheUtil.Load( prgCtx, cacheID )
			if( checkVal.ok )
				if( Length( checkVal.objectValue ) > 0 )
					isFind = false
					for item in checkVal.objectValue
						if( ( row[1] in item ) <= 0 )
							newCacheContent = List.setAdd( newCacheContent, item )
						else
							isFind = true
						end
					end
					if( isFind )
						checkVal = $LLIApi.CacheUtil.Update( prgCtx, cacheID, newCacheContent )
					else
						countUpdated = 0
					end
					count += countUpdated
				end
			end
			i+=1
		end
		
		return assoc{'ok':true, 'errMsg':'', 'countUpdated': count }
	end
	
	public function	assoc getDataForUpdateSubAttachmentsRights( Object prgCtx, Integer countContentIter = 25 )
		
		Integer		countAttachments = 0, i = 1, cacheID
		Dynamic		checkVal, item, dbResult, settings	=	$PMEDOCATTACHMENTS.Utils.getSettings( prgCtx )
		String		sqlStr
		List		cacheRowContent = {}, cacheContent = {}
		
		if!( settings && settings.attachmentsFolderID )
			return assoc{ "ok": false, "countAttachments" : countAttachments, "errMsg" : "Incorrect settings.", "dataForUpdate":{} }
		end
		
		sqlStr	= "select count( * ) from [DTree] where ParentID = " + Str.String( settings.attachmentsFolderID ) + " and SubType = 0"
		dbResult = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlStr, TRUE )
		if( !dbResult.ok )
			return assoc{ "ok": false, "countAttachments" : countAttachments, "errMsg" : "Can't  get attachments list.", "dataForUpdate":{} }
		end
		
		if( !dbResult.data[1][1] )
			return assoc{ "ok": false, "countAttachments" : countAttachments, "errMsg" : "No attachments.", "dataForUpdate":{} }
		end
		countAttachments = dbResult.data[1][1]
		sqlStr	= "select DataID from [DTree] where ParentID = " + Str.String( settings.attachmentsFolderID ) + " and SubType = 0"
		
		dbResult = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlStr, TRUE )
		if( !dbResult.ok )
			return assoc{ "ok": false,"countAttachments" : countAttachments, "errMsg" : "Can't  get attachments list.", "dataForUpdate":{} }
		end
		
		for item in dbResult.data
			if( i <= countContentIter )
				cacheRowContent = List.SetAdd( cacheRowContent, item.DataID )
			else
				i = 1
				cacheContent = List.setAdd( cacheContent, cacheRowContent )
				cacheRowContent = {}
				cacheRowContent = List.SetAdd( cacheRowContent, item.DataID )
			end
			i+=1
		end
		
		cacheContent = List.setAdd( cacheContent, cacheRowContent )
		checkVal = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'UPDTERIGHTSCACHEID' )
		if( checkVal )
			cacheID = checkVal
			checkVal = $LLIApi.CacheUtil.Load( prgCtx, cacheID )
			if( !checkVal.ok ) 
				checkVal = $LLIApi.CacheUtil.New( prgCtx, cacheContent )
				if( checkVal.ok )
					cacheID = checkVal.objectID
					checkVal = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'UPDTERIGHTSCACHEID', checkVal.objectID )
				end
			end
		else
			checkVal = $LLIApi.CacheUtil.New( prgCtx, cacheContent )
			if( checkVal.ok )
				cacheID = checkVal.objectID
				checkVal = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'UPDTERIGHTSCACHEID', checkVal.objectID )
			end
		end
		checkVal = $LLIApi.CacheUtil.Load( prgCtx, cacheID )
		if( checkVal.ok )
			if( Length( checkVal.objectValue ) > 0 )
				cacheContent = checkVal.objectValue
			else
				// If cache is empty then we start from the beginning 
				checkVal = $LLIApi.CacheUtil.Update( prgCtx, cacheID, cacheContent )
			end
			// 
			countAttachments = 0
			for item in cacheContent
				countAttachments += Length( item )
			end
		end
		return assoc{	"ok": true,
						"countAttachments" : countAttachments, 
						"errMsg" : "", 
						"dataForUpdate": cacheContent }
	end
	
	public function	assoc updateAttachSubFolderRights( Object prgCtx = Undefined, Integer AttachID = 71824 )
		
		prgCtx =( !IsDefined( prgCtx ) ) ? $sscommon.Utils.GetAdminPrgCtx() : prgCtx
		String	sqlStr	= "select DataID from [DTree] where ParentID = " + Str.String( AttachID ) + " and SubType = 0"
		Dynamic item, dbResult1, dbResult = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlStr )
		if( !dbResult.ok )
			return assoc{"ok":true, "errMsg":""}
		end
		for item in dbResult.data
			Dynamic node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, item.DataID )
			String	sql1	= "select DataID from [DTree] where ParentID = " + Str.String( node.pID ) + " and SubType = 144"
			dbResult1 = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sql1 )
			if( dbResult1.ok && Length( dbResult1.data ) > 0 )
				$PMEDOCATTACHMENTS.Utils.CopyPermissions( prgCtx, node.pID, dbResult1.data[1].DataID )
			end
		end
		return assoc{"ok":true, "errMsg":""}
	end
	
	public function Boolean checkDublicateNikName( Object prgCtx, String nickname )
		if( isUndefined( nickname ) || nickname == "" )
			return false
		end
		String	sqlStr = "SELECT distinct ID FROM [LLAttrData] where AttrType = 610 and ValStr = N'"+nickname+"'"
		Dynamic dbResult = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlStr, true )
		if( dbResult.ok && Length( dbResult.data ) > 1 )
			return true
		end
		return false
	end
	
	public function Assoc updateDublicatedNikName( Object prgCtx = Undefined )
		
		String	sqlSearch = "select DISTINCT ID from [Nickname] as t where (select count(*) as Num from [Nickname] as t1 where t.Nickname=t1.Nickname) > 1"
		Dynamic	item, node, webNode, llnode, dNodeData, def, child
		List	categoryList
		Boolean	isFind = false
		Integer	i, AttrID
		String	nickValue
		
		prgCtx =( !IsDefined( prgCtx ) ) ? $sscommon.Utils.GetAdminPrgCtx() : prgCtx
		Dynamic dbResult = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlSearch )
		if( !dbResult.ok )
			return dbResult
		end
		if( Length( dbResult.data ) <= 0 )
			return assoc{"ok":true, "errMsg":"Dublicates was not find."}
		end
		for item in dbResult.data
			node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, item.ID )
			if( IsError( node ) )
				continue
			end
			webNode = $WebNode.WebNodes.GetItem( node.pSubType )
			if( IsError( webNode ) )
				continue
			end
			llnode = webNode.LLNode()
			if( IsError( llnode ) )
				continue
			end
			dNodeData = llnode.NodeCategoriesGet( node )
			categoryList = dNodeData.AttrData.AttrGroupList()
			if( !dNodeData.OK )
				continue
			end
			for ( i = 1; i <= Length( categoryList ); i += 1 )
				def = dNodeData.AttrData.fDefinitions.( categoryList[i] )
				isFind = false
				for child in def.Children
					if( child.Type == 610 )
						AttrID = child.ID
						isFind = true
						break
					end
				end
				if( isFind )
					break
				end
			end
			
			Integer nn = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber()
			if( nn == 1000000000 )
				nickValue = "N"+Str.String( item.ID )
			else
				nickValue = "N"+Str.String( nn )
			end
			
			if( isFind &&  IsFeature( dNodeData.AttrData.fData, categoryList[i] ) && IsFeature( dNodeData.AttrData.fData.( categoryList[i] ).Values[1], AttrID ) )
				dNodeData.AttrData.fData.( categoryList[i] ).Values[1].( AttrID ).Values[1] = nickValue
				llNode.NodeCategoriesUpdate( node, dNodeData.AttrData )
			end
			$Nickname.NicknameUtils.UpdateNickname( prgCtx, node.pID, nickValue )
		end
		return assoc{"ok":true, "errMsg":""}
	end
	
	public function Boolean checkExistsNikName( Object prgCtx = Undefined, String nickname = "N789" )
		
		Boolean ret = false
		Dynamic chNn = Str.StringToInteger( nickname )
		prgCtx =( !IsDefined( prgCtx ) ) ? $sscommon.Utils.GetAdminPrgCtx() : prgCtx
		
		if( chNn )
			return false
		end
		String nn=""
		Integer i
		if( isUndefined( nickname ) || nickname == "" )
			return false
		end
		if( nickname[1] != "N" )
			return false
		end
		for ( i=2; i<=Length( nickname ); i+=1 )
			nn+=nickname[i]
		end
		chNn = Str.StringToInteger( nn )
		if( !chNn )
			return false
		end
		
		String sqlStr = "select * from [PMEUniqueNickName] where NickName = " + nn
		Dynamic dbResult = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlStr )
		if( dbResult.ok && Length( dbResult.data ) > 0 )
			return true
		else
			return false
		end
		return ret
	end
	
	public function GeneraneUniqueNickNameNumber( Object prgCtx = undefined )
		
		integer	retNumber = 1000000000
		prgCtx =( !IsDefined( prgCtx ) ) ? $sscommon.Utils.GetAdminPrgCtx() : prgCtx
		Dynamic dbResult
		
		//String sqlIns = "insert into [PMEUniqueNickName]( NickName ) values( ( select MAX( NickName ) as maxIter from [PMEUniqueNickName] ) + 1 ) select MAX( NickName ) as maxIter from [PMEUniqueNickName]"
		//String sqlIns = " SET LOCK_TIMEOUT 180000 SET TRANSACTION ISOLATION LEVEL REPEATABLE READ BEGIN TRANSACTION insert into [PMEUniqueNickName]( NickName ) values( ( select MAX( NickName ) as maxIter from [PMEUniqueNickName] ) + 1 ) select  NickName as maxIter from [PMEUniqueNickName] where ID = SCOPE_IDENTITY() COMMIT TRANSACTION;"
		//String sqlIns = " SET LOCK_TIMEOUT 180000 SET TRANSACTION ISOLATION LEVEL SERIALIZABLE BEGIN TRANSACTION insert into [PMEUniqueNickName]( NickName ) values( ( select MAX( NickName ) as maxIter from [PMEUniqueNickName] ) + 1 ) select  NickName as maxIter from [PMEUniqueNickName] where ID = SCOPE_IDENTITY() COMMIT TRANSACTION;"
		String sqlIns = "INSERT INTO [PMEUniqueNickName]( [NickName] ) values (  @@IDENTITY + 1 ); SELECT @@IDENTITY AS 'Identity';" 
		dbResult = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlIns, TRUE )
		if( dbResult.ok )
			if( dbResult.data[2][1].Identity )
				retNumber = dbResult.data[2][1].Identity
			end
		end
		return retNumber
	end
	
	public function string getNodeName( Object prgCtx = undefined, Integer nodeId = 0 )
		
		prgCtx =( !IsDefined( prgCtx ) ) ? $sscommon.Utils.GetAdminPrgCtx() : prgCtx
		Dynamic	pNode, rNode = DAPI.GetNodeById( prgCtx.DSession().fSession,  nodeId )
		String	name = ""
		if( IsError( rNode ) )
			return "Error getting node by ID = " + str.string( nodeId )
		end
		
		name = rNode.pName
		pNode = DAPI.GetNodeById( prgCtx.DSession().fSession,  rNode.pPARENTID )
		if( IsNotError( pNode ) )
			name = pNode.pName + " : " + rNode.pName
		end
		
		return name
	end
	
	public	function Assoc getSettings( Object prgCtx )
		
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PMEDOCATTACHMENTS', 'settings' )
		Assoc		ret
		if IsUndefined( settings ) or IsError( settings )
			ret = Assoc{ 'updateRights': false, 'attachmentsFolderID':undefined, 'classifications':{} }
		else
			ret = Str.StringToValue( settings )
		end
		return ret
	end
	
	public function Assoc addXRef( Object prgCtx, Integer objID, Integer refID )
		
		Assoc ret, xRefInfo
		xRefInfo.Node = objID
		xRefInfo.xNode = refID
		xRefInfo.DocXRefTyp = "DOCUMENT"
		ret = $RecMan.RIMSUtils.CreateXReference( prgCtx, xRefInfo )
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, objID )
		DAPINODE refnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, refID )
		if( isNotError( node ) )
			DAPI.TouchNode( node )
		end
		if( isNotError( refnode ) )
			DAPI.TouchNode( refnode )
		end
		return ret
	end
	
	public function Assoc delXRef( Object prgCtx, Integer objID, Integer refID )
		
		Assoc ret, xRefInfo
		xRefInfo.Node = objID
		xRefInfo.xNode = refID
		xRefInfo.DocXRefTyp = "DOCUMENT"
		ret = $RecMan.BulkUtils.RemoveXReference( prgCtx, xRefInfo )
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, objID )
		DAPINODE refnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, refID )
		if( isNotError( node ) )
			DAPI.TouchNode( node )
		end
		if( isNotError( refnode ) )
			DAPI.TouchNode( refnode )
		end 
		return ret
	end
	
	public function Assoc CopyPermissions( object prgCtx, Integer nodeID, Integer inheritNodeID )
		
		Assoc result = Assoc.CreateAssoc()
		
		Dynamic node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID ),
				node1 = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, inheritNodeID ),
				status, llnode, llnode1, webNode, webNode1, dapiCtx, checkVal
		Integer i
		
		if( IsError( node ) || IsError( node1 ) )
			return assoc{ "ok":false, "errMsg":"Can't get nodes."}
		end
		checkVal = $LLIApi.NodeUtil.FindDapiCtx( node )
		if !( checkVal.OK )
			return assoc{ "ok":false, "errMsg":"Can't get dapiCtx"}
		end
		
		dapiCtx = checkVal.DapiCtx
		webNode = $WebNode.WebNodes.GetItem( node.pSubType )
		webNode1 = $WebNode.WebNodes.GetItem( node1.pSubType )
		if( IsError( webNode ) || IsError( webNode1 ) )
			return Assoc{ "ok":false, "errMsg":"Can't get web nodes."}
		end
		
		llnode = webNode.LLNode()
		llnode1 = webNode1.LLNode()
		if( IsError( llnode ) || IsError( llnode1 ) )
			return assoc{ "ok":false, "errMsg":"Can't get ll nodes."}
		end
		result = $LLIApi.NodeUtil.WorldPermIsEnabled( prgCtx, node1 )
		if ( result.IsEnabled )
			$LLIApi.NodeUtil.WorldPermEnable( dapiCtx, node )
		else
			$LLIApi.NodeUtil.WorldPermDisable( dapiCtx, node )
		end
		
		status = llNode1.NodeRightsGet( node1 )
		if( status.ok )
			// update and delete rights destination if required
			Assoc rsettings = Assoc.CreateAssoc()
			rsettings.ClearACLs = TRUE
			
			for ( i = 1; i <= Length( status.Rights ); i += 1 )
				if !IsFeature( status.Rights[i], 'Type' ) 
					status.Rights[i].Type = $LLIApi.UpdateRightAddReplace
				end
			end
			
			$Doctemplates.CopyUtil.AddAssignedAccessCopy( prgCtx, node1, node, true, status.Rights, true )
			$Doctemplates.CopyUtil.CopyOwnerAccess( prgCtx, node1, node )
			
			status = llNode.NodeRightsUpdate( node, status.Rights, rsettings )
		end
		
		return status
	end
	
	public function Assoc getXRef( Object prgCtx, String url, Integer objID )
		
		Assoc tmp, ret, dbResult
		Dynamic item, dNode, nodeURL
		String sqlSelect, nU
		Integer	nDID, nId, i = 1
		List retList
		ret.data = Assoc.CreateAssoc()
		
		sqlSelect = "SELECT RM_DocXRef.DocXRefTyp, DocXRefTyp.DocXRefTyp_Desc_E, RM_DocXRef.DocXRefComment,RM_DocXRef.OrigID, RM_DocXRef.VerNum,"
		sqlSelect +="DTree.DataID,DTree.ParentID,RM_DocXRef.DataID As XDataID "
		sqlSelect +="FROM DTree,RM_DocXRef LEFT JOIN DocXRefTyp ON DocXRefTyp.DocXRefTyp = RM_DocXRef.DocXRefTyp "
		sqlSelect +="WHERE DTree.DataID = RM_DocXRef.XDataID AND RM_DocXRef.DataID =:A1"
		
		dbResult = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlSelect, TRUE, {objID} )
		if ( dbResult.ok )
			for item in dbResult.data
				nId	= item.DataID
				dNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, nId )
				nDID = dNode.pID
				nU = $PMEDOCATTACHMENTS.Utils.htmlspecialchars( dNode.pName )
				nodeURL = Str.Format( "<A HREF=""%1?func=ll&objid=%2&objaction=browse"">%3</A>", url, nDID, nU )
				tmp =  Assoc.CreateAssoc()
				tmp.nodeURL = nodeURL
				tmp.DataID = item.DataID
				tmp.nodeID = item.XDataID
				tmp.DocXRefTyp = item.DocXRefTyp
				tmp.relation = item.DocXRefTyp_Desc_E
				retList = { @retList, tmp }
				i+=1
			end
		end	
		ret.data = retList
		ret.ok = dbResult.ok
		ret.errMsg = dbResult.errMsg
		return ret
	end
	
	public function string htmlspecialchars( Dynamic qhtml )
		
		String html
		if ( IsError( qhtml ) and IsUndefined( qhtml ) )
			html = ''
		else
			if ( Type(html) == Core.StringType )
				html = qhtml
			else
				html = Str.String( qhtml )
			end
			html = Str.ReplaceAll(html,"&","&amp;")
			html = Str.ReplaceAll(html,"<","&lt;")
			html = Str.ReplaceAll(html,">","&gt;")
			html = Str.ReplaceAll(html,"""","&quot;")
		end
		return html
	end
	
	public function Assoc getNodeByName (Object prgCtx, DAPINODE parentNode, Integer nodeType, String nodeName)
		
		Assoc retValue = Assoc.CreateAssoc()
		retValue.ok = true
		DAPINODE	node = DAPI.GetNode( nodeName, parentNode, false)
		if isDefined( node ) and isNotError ( node )
			retValue.value	= node.pID
		else
			retValue.ok	= false
		end
		return retValue
	end
	
	public	function Assoc setAttachPermission( Object prgCtx, Integer nodeID )
		
		Dynamic		rec, settings, parNode, containerNode
		Assoc		exeRes, permAssoc
		
		settings	=	$PMEDOCATTACHMENTS.Utils.getSettings( prgCtx )
		
		if( isError( settings ) )
			return assoc{ "ok": false, "errMsg" : "setAttachPermission: not found settings" }
		end
		parNode = DAPI.GetNodeByID( prgCtx.DapiSess(), settings.attachmentsFolderID)
		containerNode = DAPI.GetNodeByID( prgCtx.DapiSess(), nodeID  )
		if	IsUnDefined ( parNode ) ||
			IsError ( parNode ) ||
			IsUnDefined ( containerNode ) ||
			IsError ( containerNode )
			
			return assoc{ "ok": false, "errMsg" : "setAttachPermission: can not get container node" }
		end
		exeRes = $PMEDOCATTACHMENTS.Utils.getXRef( prgCtx, "", nodeID )
		if( exeRes.ok && Length( exeRes.data ) > 0 )
			List parentFolders = {}
			for rec in exeRes.data
				if rec.DocXRefTyp == 'ATTACHMENT' // update rights for attachments
					permAssoc = $PMEDOCATTACHMENTS.Utils.CopyPermissions( prgCtx, rec.dataID, nodeID )
					if !permAssoc.ok
						return assoc{ "ok": false, "errMsg" : permAssoc.errMsg }
					end
					
					Dynamic thisNode =	DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID , rec.dataID )
					if ( IsDefined( thisNode ) && IsNotError( thisNode ) )
						parentFolders = {@parentFolders, thisNode.pPARENTID}
					else
						return assoc{ "ok": false, "errMsg" : "Attachment node is undefined" }
					end
				end
			end
			
			//update rights for parent folders
			integer parentFolderID
			for parentFolderID in parentFolders
				permAssoc = $PMEDOCATTACHMENTS.Utils.CopyPermissions( prgCtx, parentFolderID, nodeID )
				if !permAssoc.ok
					return assoc{ "ok": false, "errMsg" : permAssoc.errMsg }
				end
			end
		end
		
		return assoc{ "ok": true, "errMsg" : undefined }
	end
end