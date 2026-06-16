package KPOINTEGRATIONS::Utils

public Object SignUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	public function Assoc removePrintForms( object prgCtx = $SSCommon.Utils.getAdminPrgCtx() )
		
		dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		
		if IsUndefined( res ) or IsError( res )
			return assoc{ "ok" : false, "errMsg" : "Error. Incorrect settings."}
		end
		
		string sqlStr = str.format("select DataID from DTree where ParentID = %1 and SubType= 144", res.printFormsFolder_ID )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false)
		if( !res.ok )
			return res
		end
		
		record r
		for r in res.data
			
			Dynamic node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.DataID )
			DAPI.DeleteNode( node ) 
		end
		
		return assoc{ "ok" : true }
	end
	
	public function Assoc getPrintForm( object prgCtx, Integer nodeID )
		
		assoc res
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		if IsUndefined( settings ) or IsError( settings )
			
			return assoc{ "ok" : true, "errMsg" :  "Settings for EDS not set "  + Str.String( settings ) }
		end
		
		String query = "SELECT * FROM RM_DocXRef x where x.DocXRefTyp = 'SIGN_ORIGINAL' and x.DataID = " + Str.String( nodeID ) + \
					   " order by x.XDataID desc"
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false)
		if !res.ok
			
			return assoc{ "ok" : true, "errMsg" :  "Signature not found" }
		end
		if Length(res.data) == 0
			
			return assoc{ "ok" : true, "errMsg" :  "Signature not found" }
		end
		
		String refGuid = res.data[1].DocXRefComment
		
		//original
		res = $KPOINTEGRATIONS.Utils.fetchNodeToFile(prgCtx, nodeID)
		
		if !res.ok 	
			
			return res
		end
		
		String filePath = res.data
		String fileName = res.fileName
		
		String url = settings.host_port + Str.Format("/api/info/%1/print-form", refGuid)
		Assoc headers = assoc{"accept": "*/*", "X-API-KEY": settings.api_key}
		Assoc textFields = assoc{}
		Assoc files = assoc{ "sourceFile" : filePath }
		
		res = $KPOINTEGRATIONS.WebUtils.Request(Undefined, Undefined, Undefined, url, "POST", headers, textFields, files)
		
		if !res.ok
			
			File.Delete(filePath)
			return assoc{ "ok" : false, "errMsg" :  Str.Format( "Print-form service error: %1", res.errMsg ) }
		end
		
		if res.data.code > 200
			File.Delete(filePath)
			return assoc{ "ok" : false, "errMsg" :  Str.Format("Print-form service error: %1 %2: %3", res.data.code, res.data.codeDescr, res.data.body) }
		end
		
		File.Delete( filePath )
		
		res.srcNodeFileName = fileName
		
		return res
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
	
	function Assoc saveInfoToService(object prgCtx, DAPINODE origNode, DAPINODE signNode)
	
		//Assoc files = assoc{"SourceFile":"", "SignatureFile": ""}
		Assoc files = assoc{"SignatureFile": ""}
		Assoc res
		
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		if IsUndefined( settings ) or IsError( settings )
			return assoc{"ok" : false, "errMsg" : "Settings for EDS not set "  + Str.String( settings ) }
		end
		
		//orig not need in new version of service
		/*
		res = $KPOINTEGRATIONS.Utils.fetchNodeToFile(prgCtx, origNode.pID)
		
		if !res.ok 	
			return assoc{"ok" : false, "errMsg" : Str.Format( "Fetching node %1 : %2", origNode.pID,  res.errMsg ) }
		end
		
		files.SourceFile = res.data
		*/
		//signatured 
		res = $KPOINTEGRATIONS.Utils.fetchNodeToFile(prgCtx, signNode.pID)
		
		if !res.ok 	
			return assoc{"ok" : false, "errMsg" : Str.Format( "Fetching node %1 : %2", signNode.pID, res.errMsg ) }
		end
		
		files.SignatureFile = res.data
			
		string docXRefComment
		String url = settings.host_port + "/api/info/save"
		string sqlStr = str.format( "select DocXRefComment from RM_DocXRef where DataID = %1 and XDataID = %2 and DocXRefTyp=N'SIGN_ORIGINAL'", origNode.pID, signNode.pID )
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok && length( res.data ) > 0 )
			docXRefComment = res.data[1].DocXRefComment
			url = str.format( settings.host_port + "/api/info/%1/save", res.data[1].DocXRefComment )
		end
		
		Assoc headers = assoc{"accept": "*/*", "X-API-KEY": settings.api_key}
		Assoc textFields = assoc{"DocumentName": origNode.pName, "FileName": origNode.pName}
		
		res = $KPOINTEGRATIONS.WebUtils.Request(Undefined, Undefined, Undefined, url, "POST", headers, textFields, files)
		
		if !res.ok
			//File.Delete(files.SourceFile)
			File.Delete(files.SignatureFile)
			return assoc{"ok" : false, "errMsg" : res.errMsg }
		end
		
		if res.data.code > 200
			//File.Delete(files.SourceFile)
			File.Delete(files.SignatureFile)
			return assoc{"ok" : false, "errMsg" : Str.Format( "%1 %2: %3", res.data.code, res.data.codeDescr, res.data.body ) }
		end
		
		String result = res.data.body
		
		//File.Delete(files.SourceFile)
		File.Delete(files.SignatureFile)
		
		return assoc{"ok":true, "errMsg":Undefined, "data": ( result ) ? Web.FromJSON(result).documentId : docXRefComment }
	end
	
	function Assoc CreateXReference(Object prgCtx, Integer nodeID, Integer xNodeID, String refType, String comments = '')
		
		Dynamic			dbResults, res
		String			sqlStatement
		DAPISESSION		dSession = prgCtx.DapiSess()
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		DAPINODE 		node= DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, nodeID)
		DAPINODE 		xNode= DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, xNodeID)
		
		if ( IsError( node ) || IsError( xNode ) )
			return assoc{"ok":false, "errMsg" : [RECMAN_ERRORS.CannotGetNode]}
		end
		
		sqlStatement = "SELECT * FROM RM_DocXRef WHERE DataID =:A1 AND DocXRefTyp=:A2 AND XDataID=:A3"
		dbResults = CAPI.Exec( LLConnect, sqlStatement, nodeID, refType, xNodeID )
		
		if ( IsError( dbResults ) )
			return assoc{"ok":false, "errMsg" : [RecMan_Label.CrossReferenceAlreadyExist] }
		end
		
		if ( Length( dbResults ) > 0 )
			return assoc{"ok":true}
		end
		Assoc	xRefInfo
		xRefInfo.Node = node
		xRefInfo.xNode = xNode
		xRefInfo.DocXRefTyp = refType
		xRefInfo.xComments = comments
		
		res = $RecMan.RIMSUtils.CreateXReference( prgCtx, xRefInfo )
		
		if ( !res.ok )
			return assoc{"ok":false, "errMsg" : res.errMsg }
		end	
		
		return assoc{"ok":true }
	end
	
	function Assoc CreateAttachment( Object prgCtx, \
									 Dynamic rootID, \
									 DApiNode orgNode, \
									 Bytes data \
									 )
									 
		Dynamic res
		
		Object	dapiCtx = prgCtx.DSession()
		
		Dynamic parentNode, rootSigNode = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, rootID )
		
		if IsError(rootSigNode)
			return assoc{ "ok":false, "errMsg":"Can`t get parent node" }
		end
		
		assoc pNodeRes = .getParent( prgCtx, rootSigNode, orgNode )
		
		if( !pNodeRes.ok )
			return pNodeRes
		end
		
		parentNode = pNodeRes.node
		dapinode sigNode = .getSigNode( prgCtx, parentNode, orgNode.pID, orgNode.pVersionNum )
		if( isUndefined( sigNode) || isError( sigNode ) )
			// add first version
			sigNode = Dapi.AllocNode( dapiCtx.fSession )
			if IsError( sigNode )
				return assoc{ "ok":false, "errMsg":"Can`t allocate the node" }
			end
			
			sigNode.pSubType = $ApplTypeDocument
			sigNode.pName = Str.Format("%1_%2.sig", orgNode.pVersionNum, orgNode.pID )			
			res = Dapi.CreateNode( sigNode, parentNode, true )
			if ( res != Dapi.ok)
				return assoc{ "ok" : false, "errMsg" : "Can`t create the node: " + Str.String( res ) }
			end
			
			//String mimeType = "application/x-pkcs12"
			String mimeType = "application/pgp-signature"
			res = $LLIAPI.NodeUtil.StreamBytesToNode( sigNode, data, orgNode.pName, mimeType )
			
			if( !res.ok )
				return res
			end
		else
			//add next version
			string LLPath = $Kernel.SystemPreferences.GetPref( 'general', 'OTHOME' )
				
			if ( IsError ( LLPath ) )
				return assoc{ "ok" : false, "errMsg" : [RecMan_Errors.CouldNotFindInstallationDirectory] }
			end
			string tmpDir = LLPath + "temp" + File.Separator()
			if ( !File.IsDir( tmpDir ) )
			
				if ( !File.Create( tmpDir ) )
					return assoc{ "ok" : false, "errMsg" : [RecMan_Errors.CouldNotCreateTheDirectory1] }
				end	
			end
			
			string tmpFile = tmpDir + str.string( orgNode.pID ) + str.format("_%1", Date.Systime() ) + ".sig"
			File.Create( tmpFile )
			object fileHandle = File.Open( tmpFile, File.WriteBinMode )
			if ( IsNotError( fileHandle ) )
				if ( File.WriteBytes( fileHandle, data ) )
					File.Close( fileHandle )
				end
			end
			Assoc versionInfo  = Assoc.CreateAssoc()
			versionInfo.filename = .getNewVersionName( prgCtx, sigNode )
			versionInfo.mimeType = "application/pgp-signature"
			versionInfo.VersionFile =  tmpFile
			versionInfo.platform = DAPI.PLATFORM_WINDOWS
			
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
			
			res = llnode.NodeAddVersion( sigNode, versionInfo )
			File.Delete( tmpFile )
			if (!res.ok)
				
				return assoc{ "ok" : false, "errMsg" : res.errMsg }
			end
		end
		
		.CopyPermissions( $SSCommon.Utils.getAdminPrgCtx(), sigNode.pID, orgNode.pID )
		
		return assoc{ "ok" : true, "data" : sigNode }
	end
	
	function assoc getParent( object prgCtx, dapinode rootSigNode, dapiNode orgNode )
		
		string checkName = str.string( orgNode.pID )
		dapinode	pNode = DAPI.GetNode( checkName, rootSigNode, false)
		if( isDefined( pNode ) && isNotError( pNode ) )
			return assoc{ "ok" : true, "node" : pNode }
		end
		Object	llnode	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder )
		assoc res = llnode.NodeAlloc( rootSigNode, checkName )
		if ( !res.ok )
			return res
		end
		pNode = res.node
		res = llnode.NodeCreate( pNode, rootSigNode )
		if ( !res.ok )
			return res
		end
		
		return assoc{ "ok" : true, "node" : res.node }
	end
	
	function dapinode getSigNode( object prgCtx, dapinode parentNode, integer orgNodeID, integer version )
		string checkName = Str.Format("%1_%2.sig", version, orgNodeID)
		return DAPI.GetNode( checkName, parentNode, false)
	end
	
	function string getNewVersionName( prgCtx, dapinode node )
		return node.pName
	end
	
	public function Assoc delXRef( Object prgCtx, Integer objID, Integer refID )
		
		Assoc ret, xRefInfo
		xRefInfo.Node = objID
		xRefInfo.xNode = refID
		xRefInfo.DocXRefTyp = "SIGN_ORIGINAL"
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
end
