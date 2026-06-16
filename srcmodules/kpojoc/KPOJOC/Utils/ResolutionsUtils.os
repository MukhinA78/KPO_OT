package KPOJOC::Utils

public object ResolutionsUtils inherits KPOJOC::KpojocRoot
	
	public Script sendToAllParticipantsWF
		function assoc sendToAllParticipantsWF( 
			Object 	prgCtx, 
			integer mainDocID,
			assoc	stepsData, 
			list 	eMailsList, 
			string 	title, 
			list cc = {},
			string titleTemplate="%1",
			string messageBody = "")
			
			Object	dapiCtx	= prgCtx.DSession()
			
			DAPINODE mainNode = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if  isUndefined( mainNode ) or isError ( mainNode )
				return assoc{"ok":false, "errMsg":"Can't get mainDoc node: " + Str.String( mainNode ) }
			end 
			string sqlStr = str.format( "select [DataID] from [DTree] where [ParentID] = ( select top 1 [DataID] from [DTree] where [ParentID]=%1 and [SubType]=0 and [Name]=N'%2')", mainNode.pParentID, "Attachment" )
			assoc attachedData = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !attachedData.ok )
				return assoc{"ok":false, "errMsg":"Can't get Attachment folder" }
			end
			RecArray.AddRecord( attachedData.data, { mainDocID } )
			RecArray	attachmentsRecArray = RecArray.Create( {
				'fileName', 
				'displayName', 
				'encodingType', 
				'mimeType', 
				'stringData' 
			} )
			record ar
			for ar in attachedData.data
				integer attachID = ar.DataID
				Dynamic	attachNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, attachID );
				assoc bytesData = getNodeBytes( attachNode )
				if( bytesData.ok )
					
					dynamic filespec = _PutDataInFile( bytesData.data.bytes, "C:\\OPENTEXT\\Temp\\elink\\", true ) 
					
					RecArray.AddRecord( 
					attachmentsRecArray, {
							filespec, 
							attachNode.pName, 
							MailMessage.ENCODING_BASE64, 
							$KPOJOC.ResolutionsUtils.getMimeTypeByFileName( attachNode.pName ), 
							undefined } )
				end
			end
			
			Assoc	config, configAssoc, res
			
			SMTPSession	mailSession
			configAssoc.configMail = $LLAgent.Utils.ConfigLoad( prgCtx.fDBConnect.fConnection, 100 )
			config = configAssoc.configMail
						
			if ( IsDefined( config ) )
				// Create an instance of the SMTP Client
				res = KERNEL::MailUtils.GetSMTPSession( prgCtx, 
														config.smtpServer, 
														config.smtpPort, 
														config.smtpssl, 
														config.smtpauth, 
														config.smtpUsername, 
														config.smtpPassword,
														config.smtpTimeout,
														config.SMTPHELOHostName )
				
				if ( res.ok )
					mailSession = res.mailSession
				else
					return assoc{"ok":false}
				end
			end
			
			$KPONOTIFICATIONS.Utils.sendMessageWithAttachments(  prgCtx,
							mailSession,
							"kpoWFProcessor@kpo.kz", // sender
							eMailsList, // recipients
							eMailsList, // toAddress
							"kpoWFProcessor@kpo.kz", // fromAddress
							"kpoWFProcessor@kpo.kz", // replyTo
							str.format( titleTemplate, title ), // subject
							str.format( messageBody, title ), // message
							Undefined, // bodyFileName
							"text/html", // bodyFileMime
							attachmentsRecArray,
							cc, // CC
							undefined, // Use 'BCC' as 'RCPT TO' field in order to display 'To' field properly.
			 				Undefined, // xHeaders
			 				Undefined, // forward
			 				undefined )
			 				
			for ar in attachmentsRecArray
				File.Delete( ar.fileName ) 
			end
			return assoc{"ok":true}
		end
		
		function String _PutDataInFile(	\
		 	Dynamic		data, \
		 	string		tempPath, \
		 	Boolean		isBin )
		
			File		f
			String		fileSpec, fileName	
			
			if ( isBin )
				fileName = "bin"
			else
				fileName = "msg"
			end
			
			fileSpec = Str.Format(	"%1%2-%3-%4.%5", \
								 	tempPath, \
									System.ThreadID(),\
									Date.Tick(), \	
									Date.DateInteger( Date.Now() ), \
									fileName )
			
			if ( isBin )
				f = File.Open( fileSpec, File.WriteBinMode )
			else
				f = File.Open( fileSpec, File.WriteMode )
			end
		
			if ( IsNotError( f ) )
				if ( isBin )
					File.WriteBytes( f, data )
				else
					File.Write( f, data )
				end
				File.Close( f )
			end
			return fileSpec
		end
		
		function assoc getNodeBytes( dapinode node )
			DAPIVERSION dVers = DAPI.GetVersion(node, 0)
			object llNode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
			dynamic res = llNode.CheckFetchVersion(node, dVers)
			node = res.Node
			dVers = res.Version
			DAPISTREAM dStream = DAPI.OpenReadVerStream(dVers)
			integer size = dVers.pFileDataSize
			Bytes nodeData = DAPI.VerStreamRead(dStream, size)
			DAPI.VerStreamClose( dVers, dStream )
			return assoc{"ok":true,"data":assoc{"size":size, "bytes":nodeData}}
		end
	endscript
	
	function assoc getCrossMalingMap( object prgCtx )
		
		assoc map
		boolean isExist = false
		assoc settings = .getResolutionsSettings( prgCtx ) 
		dynamic item, item1
		if( isFeature( settings, 'crossMailingData' ) )
			
			for item in settings.crossMailingData
				map.( item.stepFrom ) = {}
				for item1 in item.stepToData
					
					isExist = true
					map.( item.stepFrom ) = list.setAdd( map.( item.stepFrom ), item1.stepTo)
				end
			end
			if( !isExist )
				return assoc{"ok":false, "errMsg": "Cross mailing settings is not assign."}
			end
			return assoc{"ok":true, "map":map}
		end
		return assoc{"ok":false, "errMsg":"Incorrect JOC resolutions settings."} 
	end
	
	function assoc getCrossMalingConComMap( object prgCtx )
		
		assoc map
		boolean isExist = false
		assoc settings = .GetConComSettings( prgCtx ) 
		dynamic item, item1
		if( isFeature( settings, 'crossMailingData' ) )
			
			for item in settings.crossMailingData
				map.( item.stepFrom ) = {}
				for item1 in item.stepToData
					
					isExist = true
					map.( item.stepFrom ) = list.setAdd( map.( item.stepFrom ), item1.stepTo)
				end
			end
			if( !isExist )
				return assoc{"ok":false, "errMsg": "Cross mailing settings is not assign."}
			end
			return assoc{"ok":true, "map":map}
		end
		return assoc{"ok":false, "errMsg":"Incorrect JOC resolutions settings."} 
	end
	
	function assoc getCrossMalingOpComMap( object prgCtx )
		
		assoc map
		boolean isExist = false
		assoc settings = .GetOpComSettings( prgCtx ) 
		dynamic item, item1
		if( isFeature( settings, 'crossMailingData' ) )
			
			for item in settings.crossMailingData
				map.( item.stepFrom ) = {}
				for item1 in item.stepToData
					
					isExist = true
					map.( item.stepFrom ) = list.setAdd( map.( item.stepFrom ), item1.stepTo)
				end
			end
			if( !isExist )
				return assoc{"ok":false, "errMsg": "Cross mailing settings is not assign."}
			end
			return assoc{"ok":true, "map":map}
		end
		return assoc{"ok":false, "errMsg":"Incorrect JOC resolutions settings."} 
	end
	
	public function Assoc addApprovedVersion( object prgCtx, DAPINODE mainNode, list approvedIds )
		assoc settings = $KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
		if!( settings.mainResolutionFolderID > 0 &&
			settings.executedAttachClassification > 0 &&
			settings.draftAttachClassification > 0 &&
			settings.classificationAllowingAddingAttachments > 0  )
			return assoc{"ok":false, "errMsg": [KPOJOC.ResolutionsSettingsWasWotFill] }
		end
		
		DAPINODE approvedNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, approvedIds[ 1 ] )
		assoc oldVersionData = .getOldApprovedNode( prgCtx, mainNode.pID )
		integer oldVersionNodeID
		DAPINODE oldVersionNode
		if( oldVersionData.ok && length( oldVersionData.data ) > 0 )
			oldVersionNodeID = oldVersionData.data[ 1 ].DataID
			oldVersionNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, oldVersionNodeID )
		end
		
		if( isError( oldVersionNode ) )
			return assoc{ "ok":true, "errMsg":"Cam't get approved node." }
		end
		
		assoc resAddVer = .addVersion( prgCtx, approvedNode, oldVersionNode )
		
		if( resAddVer.ok )
			DAPI.DeleteNode( approvedNode )
		else
			return resAddVer
		end
		
		return assoc{ "ok":true, "errMsg":"" }
	end
	
	function Assoc addVersion( Object prgCtx, DAPINODE srcNode, DAPINODE dstNode )
			
		Dynamic res
		Assoc ret = Assoc{ "ok":true, "errMsg":undefined }
		
		DAPIVERSION lastversion = DAPI.GetVersion( srcNode, srcNode.pVersionNum )
		DAPIVERSION newVersion
		
		if IsError( lastversion ) || IsUndefined( lastversion )
			return Assoc{ "ok":true, "errMsg":[KPOJOC.GetVersionError] }
		end
		
		newVersion = DAPI.AllocVersion( prgCtx.DapiSess() )
		if IsError( newVersion ) or IsUndefined( newVersion )
			return Assoc{ "ok":true, "errMsg":[KPOJOC.AllocVersionError] }
		end
		
		res = DAPI.CopyVersion( lastversion, dstNode, newVersion, DAPI.VCOPY_ADDVER, lastversion.pProviderName )
			
		if ( res != DAPI.OK )
			return Assoc{ "ok":true, "errMsg":[KPOJOC.CopyVersionError] }
		end
	    return ret
	end
		
	public function Assoc getOldApprovedNode( object prgCtx, integer nodeId )
		
		string sqlStr 	=  "select dt.DataID, dt.Name, x.DocXRefTyp from DTree dt "
		sqlStr += "inner join RM_DocXRef x on x.XDataID = dt.DataID and dt.Deleted = 0 and  x.DataID = %1 and x.DocXRefTyp = N'RESOLUTION_APPROVED_ATTACHMENT' "
		sqlStr = str.format( sqlStr, nodeId )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		return res
	end
	
	public	function Assoc moveToApproved( object prgCtx, DAPINODE mainNode, list approvedIds )
		
		integer i = 1
		assoc settings = $KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
		if!( settings.mainResolutionFolderID > 0 &&
			settings.executedAttachClassification > 0 &&
			settings.draftAttachClassification > 0 &&
			settings.classificationAllowingAddingAttachments > 0  )
			return assoc{"ok":false, "errMsg": [KPOJOC.ResolutionsSettingsWasWotFill] }
		end
		
		string mainNodeName = mainNode.pName
		assoc approvedFolderData = .getApprovedResolutionFolderID( prgCtx, settings, mainNode.pID )
		integer approvedFolderID
		
		if( approvedFolderData.ok )
			approvedFolderID = approvedFolderData.data
		else
			return assoc{"ok":false, "errMsg": approvedFolderData.errMsg }
		end
		
		DAPINODE parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, approvedFolderID )
		assoc checkExist = .getNodeByName ( prgCtx, parentNode, $TypeFolder, mainNodeName )
		
		if( !checkExist.ok )
			object llfolder	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder )
			assoc createRes = llfolder.NodeAlloc( parentNode, mainNodeName )
			if ( createRes.ok == true )
				DAPINODE newFolderNode = createRes.Node
				createRes = llfolder.NodeCreate( newFolderNode, parentNode )
				parentNode =createRes.node
				.copyPermissions( prgCtx, parentNode.pID, mainNode.pID )
			else
				return assoc{"ok":false, "errMsg": [KPOJOC.CannotAllocateNode] + " " + Str.String(createRes.errMsg) }
			end
		else
			parentNode = checkExist.value;
		end
		
		for( i = 1; i<=Length( approvedIds ); i+=1 )
			DAPINODE approvedNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, approvedIds[ i ] )
			DAPINODE newNode = DAPI.CopyNode( approvedNode, parentNode,  DAPI.COPY_A_NODE, approvedNode.pName )
			if( isError( newNode ) )
				continue
			end
			DAPI.DeleteNode( approvedNode )
			.CreateXReference(prgCtx, mainNode.pID, newNode.pID, str.format( "RESOLUTION_%1_ATTACHMENT", 'APPROVED' ), '')
		end
		
		return assoc{"ok":true, "errMsg":""}
	end
	
	public function getSubfolder( Object prgCtx1, DAPINODE parentNode, DAPINODE originalNode )
		
		object uPrgCtx = $SSCOMMON.Utils.getAdminPrgCtx() 
		object admPrgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
			
		
		parentNode = DAPI.GetNodeByID( uPrgCtx.DSession().fSession, DAPI.BY_DATAID, parentNode.pID )
		originalNode = DAPI.GetNodeByID( uPrgCtx.DSession().fSession, DAPI.BY_DATAID, originalNode.pID )

		assoc checkExist = .getNodeByName ( uPrgCtx, parentNode, $TypeFolder, originalNode.pName )
		
		if( !checkExist.ok )
			object llfolder	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder )
			assoc createRes = llfolder.NodeAlloc( parentNode, originalNode.pName )	
			if ( createRes.ok == true )
				DAPINODE newFolderNode = createRes.Node
				createRes = llfolder.NodeCreate( newFolderNode, parentNode )
				parentNode =createRes.node
				.copyPermissions( admPrgCtx, parentNode.pID, originalNode.pID )
				return assoc{"ok":true, "errMsg":"", "node": parentNode}
			else
				return assoc{"ok":false, "errMsg":[KPOJOC.CannotAllocateNode] + " " + Str.String(createRes.errMsg)}
			end
		else
			parentNode = checkExist.value;
		end
		return assoc{"ok":true, "errMsg":"", "node": parentNode}
	end
	
	public	function Assoc moveFromDraftToExecuted( object prgCtx, DAPINODE mainNode, DAPINODE exResolutionNode ) 
		
		assoc xData = .GetXReferenses( prgCtx, mainNode.pID )
		if !( xData.ok )
			return xData
		end
		integer i = 1
		DAPINODE newNode, deleteNode
		assoc settings = .getResolutionsSettings( prgCtx )
		assoc exeAttachRes = .getExecutedAttachFolderID( prgCtx, settings, mainNode.pID )//IS CORRECT
		assoc exeMaterialRes = .getExecutedMaterialsFolderID( prgCtx, settings, mainNode.pID )// IS CORRECT
		
		if( !exeAttachRes.ok )
			return exeAttachRes
		end
		if( !exeMaterialRes.ok )
			return exeMaterialRes
		end
		DAPINODE executedAttachFolder = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, exeAttachRes.data )
		DAPINODE executedMaterialsFolder = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, exeMaterialRes.data )
		
		// !! Only parents nodes is create
		DAPINODE draftAttachFolder = undefined
		DAPINODE draftMaterialsFolder = undefined
		for( i =1; i<=Length( xData.value ); i+=1 )
			
			dynamic r = xData.value[ i ]
			switch r.DocXRefTyp
				case "RESOLUTION_DRAFT_ATTACHMENT" 
					
					if( !isDefined( draftAttachFolder ) )
						draftAttachFolder = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.ParentID )
					end
				end
				case "RESOLUTION_DRMATERIAL_ATTACHMENT"
					if( !isDefined( draftMaterialsFolder ) ) 
						draftMaterialsFolder = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.ParentID )
					end
				end
				case "RESOLUTION_APPROVED_ATTACHMENT"
					//delete
					deleteNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.DataID )
					DAPINODE approvedParentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, deleteNode.pPARENTID )
					if( isNotError( deleteNode ) )
						DAPI.DeleteNode( deleteNode )
					end
					
					if ( isNotError( approvedParentNode ) )
						DAPI.DeleteNode( approvedParentNode )
					end
				end
			end
		end
		string sqlStr
		assoc res
		if ( isNotError( draftAttachFolder ) )
			newNode = DAPI.CopyNode( draftAttachFolder, executedAttachFolder,  DAPI.COPY_NODE, draftAttachFolder.pName )
			if( isNotError( newNode ) )
				DAPI.DeleteNode( draftAttachFolder ) 
			end
			sqlStr = str.format( "select [DataID] from [DTree] where [ParentID]=%1", newNode.pID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( res.ok && Length( res.data ) > 0 )
				for( i =1; i<=Length( res.data ); i+=1 )
					integer nodeID = res.data[ i ].DataID
					// create xRef executed resolution to attachment
					.CreateXReference(prgCtx, exResolutionNode.pID, nodeID, str.format( "RESOLUTION_%1_ATTACHMENT", 'EXECUTED' ), '')
				end
			end
		end 
		
		if ( isNotError( draftMaterialsFolder ) )
			newNode = DAPI.CopyNode( draftMaterialsFolder, executedMaterialsFolder,  DAPI.COPY_NODE, draftMaterialsFolder.pName )
			if( isNotError( newNode ) )
				DAPI.DeleteNode( draftMaterialsFolder ) 
			end
			sqlStr = str.format( "select [DataID] from [DTree] where [ParentID]=%1", newNode.pID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( res.ok && Length( res.data ) > 0 )
				for( i =1; i<=Length( res.data ); i+=1 )
					integer nodeID = res.data[ i ].DataID
					// create xRef executed resolution to materials
					.CreateXReference(prgCtx, exResolutionNode.pID, nodeID, str.format( "RESOLUTION_%1_ATTACHMENT", 'EXMATERIAL' ), '')
				end
			end
		end
		
		// delete draft resolution
		/*
		DAPINODE draftParentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, mainNode.pID )
		if ( isNotError( draftParentNode ) )
			DAPI.DeleteNode( draftParentNode ) 
		end
		*/
		return assoc{"ok":true, "errMsg":""}
	end 
	
	function Assoc GetXReferenses(Object prgCtx, Integer dataID, String XRefType = undefined )
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		Dynamic			dbResults
		String			fieldsStr, sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		fieldsStr += "  dt.DataID, dt.Name, dt.ParentID, r.DocXRefTyp "
		sqlStatement = 	str.format( "select %1 from RM_DocXRef r ", fieldsStr ) 
		sqlStatement += " inner join DTreeCore dt on dt.DataID = r.XDataID " //check existing node
		sqlStatement += str.format( " where r.DataID = %1 ", dataID ) 
		if( isDefined( XRefType ) && XRefType != '' )
 			sqlStatement += str.format( " and UPPER(r.DocXRefTyp) = UPPER(N'%1') ", XRefType )
 		end
 		sqlStatement += " and dt.Deleted != 1 "
 		
		dbResults = CAPI.Exec( LLConnect, sqlStatement)
				
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end	
		
		retVal.value = dbResults
		retVal.ok = true
		return retVal
	end
	
	public	function Assoc copyToExecuted( object prgCtx, DAPINODE mainNode )
		
		assoc settings = $KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
		if!( settings.mainResolutionFolderID > 0 &&
			settings.executedAttachClassification > 0 &&
			settings.draftAttachClassification > 0 &&
			settings.classificationAllowingAddingAttachments > 0  )
			return assoc{"ok":false, "errMsg": [KPOJOC.ResolutionsSettingsWasWotFill] }
		end
		
		string mainNodeName = mainNode.pName
		assoc executedFolderData = .getExecutedResolutionFolderID( prgCtx, settings, mainNode.pID )
		integer executedFolderID
		
		if( executedFolderData.ok )
			executedFolderID = executedFolderData.data
		else
			return assoc{"ok":false, "errMsg": executedFolderData.errMsg }
		end
		
		assoc approvedFolderData = .getApprovedResolutionFolderID( prgCtx, settings, mainNode.pID )
		integer approvedFolderID
		
		if( approvedFolderData.ok )
			approvedFolderID = approvedFolderData.data
		else
			return assoc{"ok":false, "errMsg": approvedFolderData.errMsg }
		end
		
		DAPINODE parentApprovedNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, approvedFolderID )
		assoc checkApprovedExist = .getNodeByName ( prgCtx, parentApprovedNode, $TypeFolder, mainNodeName )
		
		if( !checkApprovedExist.ok )
			return assoc{"ok":false, "errMsg": checkApprovedExist.errMsg }
		else
			parentApprovedNode = checkApprovedExist.value
		end
		
		DAPINODE parentExecutedNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, executedFolderID )
		assoc checkExecutedExist = .getNodeByName ( prgCtx, parentExecutedNode, $TypeFolder, mainNodeName )
		
		if( !checkExecutedExist.ok )
			object llfolder	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder )
			assoc createRes = llfolder.NodeAlloc( parentExecutedNode, mainNodeName )
			if ( createRes.ok == true )
				DAPINODE newFolderNode = createRes.Node
				createRes = llfolder.NodeCreate( newFolderNode, parentExecutedNode )
				parentExecutedNode = createRes.node
				.copyPermissions( prgCtx, parentExecutedNode.pID, mainNode.pID )
			else
				return assoc{"ok":false, "errMsg": [KPOJOC.CannotAllocateNode] + " " + Str.String(createRes.errMsg) }
			end
		else
			parentExecutedNode = checkExecutedExist.value;
		end
		
		assoc approvedNodeData = .getFirstInContainer( prgCtx, parentApprovedNode.pID )
		
		if( !approvedNodeData.ok )
			return approvedNodeData
		end
		
		DAPINODE approvedNode = approvedNodeData.data
		DAPINODE newNode = DAPI.CopyNode( approvedNode, parentExecutedNode,  DAPI.COPY_A_NODE, approvedNode.pName )
		
		if( isError( newNode ) )
			return assoc{"ok":false, "errMsg": "Can't copy from approved to executed" }
		end
		object admPrgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		.copyPermissions( admPrgCtx, newNode.pID, mainNode.pID )
		
		return assoc{"ok":true, "errMsg":"", "node": newNode }
	end
	
	public function Assoc getFirstInContainer( object prgCtx, integer containerID )
		string sqlStr = "select top 1 [DataID] from [DTree] where [ParentID] = %1"
		sqlStr = str.format( sqlStr, containerID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			return res
		end
		
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[1].DataID )
		
		if( isError( node ) )
			return assoc{"ok":true, "errMsg":"Can't get approved node"}
		end
		
		return assoc{"ok":true, "data": node }
	end
	
	public function Assoc getApprovedResolutionFolderID( Object prgCtx, assoc settings, integer nodeID )
		
		assoc res = .getYearFolder( prgCtx, settings, nodeID )
		
		if( !res.ok )
			return res
		end
		integer yearFolderID = res.data
		string sqlStr = ""
		
		sqlStr += "select d.[DataID], d.[Name] from [DTreeAncestors] t "
		sqlStr += "inner join [DTree] d on d.[DataID] = t.[DataID] and d.[SubType] = 0 and t.[AncestorID] = %1 /* Year Folder ID*/ "
		sqlStr += "inner join [LLClassify] c on c.[ID] = t.[DataID]  and c.[CID] = %2 and c.[Status]='accepted' "
		sqlStr = str.format( sqlStr, yearFolderID, settings.approvedResolutionClassification )
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			return assoc{ "ok": false, "errMsg": res.errMsg }
		end
		if( length( res.data ) <= 0 )
			return assoc{ "ok": false, "errMsg": "Attachment folder for draft JOC resolution was not getting." }
		end
		
		return assoc{ "ok": true, "errMsg": "", "data": res.data[1].DataID }
	end
	
	public	function Assoc getExecutedResolutionFolderID( Object prgCtx, assoc settings, integer nodeID )
		
		assoc res = .getYearFolder( prgCtx, settings, nodeID )
		
		if( !res.ok )
			return res
		end
		
		integer yearFolderID = res.data
		string sqlStr = ""
		
		sqlStr += "select d.[DataID], d.[Name] from [DTreeAncestors] t "
		sqlStr += "inner join [DTree] d on d.[DataID] = t.[DataID] and d.[SubType] = 0 and t.[AncestorID] = %1 /* Year Folder ID*/ "
		sqlStr += "inner join [LLClassify] c on c.[ID] = t.[DataID]  and c.[CID] = %2 and c.[Status]='accepted' "
		sqlStr = str.format( sqlStr, yearFolderID, settings.executedResolutionClassification )
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			return assoc{ "ok": false, "errMsg": res.errMsg }
		end
		
		if( length( res.data ) <= 0 )
			return assoc{ "ok": false, "errMsg": "Attachment folder for draft JOC resolution was not getting." }
		end
		
		return assoc{ "ok": true, "errMsg": "", "data": res.data[1].DataID }
	end
	
	public	function Assoc getSupportingMaterialsFolderID( Object prgCtx, assoc settings, integer nodeID )
		
		assoc res = .getYearFolder( prgCtx, settings, nodeID )
		
			if( !res.ok )
			return res
		end
		
		integer yearFolderID = res.data
		string sqlStr = ""
		
		sqlStr += "select d.[DataID], d.[Name] from [DTreeAncestors] t "
		sqlStr += "inner join [DTree] d on d.[DataID] = t.[DataID] and d.[SubType] = 0 and t.[AncestorID] = %1 /* Year Folder ID*/ "
		sqlStr += "inner join [LLClassify] c on c.[ID] = t.[DataID]  and c.[CID] = %2 and c.[Status]='accepted' "
		sqlStr = str.format( sqlStr, yearFolderID, settings.classificationDraftSupportingMaterials )
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return assoc{ "ok": false, "errMsg": res.errMsg }
		end
		if( length( res.data ) <= 0 )
			return assoc{ "ok": false, "errMsg": "Attachment folder for draft JOC resolution was not getting." }
		end
		
		return assoc{ "ok": true, "errMsg": "", "data": res.data[1].DataID }
	end
	
	public	function Assoc getExecutedMaterialsFolderID( Object prgCtx, assoc settings, integer nodeID )
		
		assoc res = .getYearFolder( prgCtx, settings, nodeID )
		
		if( !res.ok )
			return res
		end
		
		integer yearFolderID = res.data
		string sqlStr = ""
		
		sqlStr += "select d.[DataID], d.[Name] from [DTreeAncestors] t "
		sqlStr += "inner join [DTree] d on d.[DataID] = t.[DataID] and d.[SubType] = 0 and t.[AncestorID] = %1 /* Year Folder ID*/ "
		sqlStr += "inner join [LLClassify] c on c.[ID] = t.[DataID]  and c.[CID] = %2 and c.[Status]='accepted' "
		sqlStr = str.format( sqlStr, yearFolderID, settings.executedMaterialClassification )
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			return assoc{ "ok": false, "errMsg": res.errMsg }
		end
		if( length( res.data ) <= 0 )
			return assoc{ "ok": false, "errMsg": "Attachment folder for materials JOC resolution was not getting." }
		end
		
		return assoc{ "ok": true, "errMsg": "", "data": res.data[1].DataID }
	end
	
	public	function Assoc getExecutedAttachFolderID( Object prgCtx, assoc settings, integer nodeID )
		
		assoc res = .getYearFolder( prgCtx, settings, nodeID )
		
		if( !res.ok )
			return res
		end
		
		integer yearFolderID = res.data
		string sqlStr = ""
		
		sqlStr += "select d.[DataID], d.[Name] from [DTreeAncestors] t "
		sqlStr += "inner join [DTree] d on d.[DataID] = t.[DataID] and d.[SubType] = 0 and t.[AncestorID] = %1 /* Year Folder ID*/ "
		sqlStr += "inner join [LLClassify] c on c.[ID] = t.[DataID]  and c.[CID] = %2 and c.[Status]='accepted' "
		sqlStr = str.format( sqlStr, yearFolderID, settings.executedAttachClassification )
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			return assoc{ "ok": false, "errMsg": res.errMsg }
		end
		if( length( res.data ) <= 0 )
			return assoc{ "ok": false, "errMsg": "Attachment folder for draft JOC resolution was not getting." }
		end
		
		return assoc{ "ok": true, "errMsg": "", "data": res.data[1].DataID }
	end
	
	public	function Assoc getDraftAttachFolderID( Object prgCtx, assoc settings, integer nodeID )
		
		assoc res = .getYearFolder( prgCtx, settings, nodeID )
		
		if( !res.ok )
			return res
		end
		
		integer yearFolderID = res.data
		string sqlStr = ""
		
		sqlStr += "select d.DataID, d.Name from DTreeAncestors t "
		sqlStr += "inner join DTree d on d.DataID = t.DataID and d.SubType = 0 and t.AncestorID = %1 /* Year Folder ID*/ "
		sqlStr += "inner join LLClassify c on c.ID = t.DataID  and c.CID= %2 "
		sqlStr = str.format( sqlStr, yearFolderID, settings.draftAttachClassification )
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			return assoc{ "ok": false, "errMsg": res.errMsg }
		end
		
		if( length( res.data ) <= 0 )
			return assoc{ "ok": false, "errMsg": "Attachment folder for draft JOC resolution." }
		end
		
		return assoc{ "ok": true, "errMsg": "", "data": res.data[1].DataID }
	end
	
	public	function Assoc getYearFolder( Object prgCtx, assoc settings, integer nodeID )
		
		string sqlStr = ""
		sqlStr += "WITH Recursive (DataID, ParentID, Name) "
		sqlStr += "AS "
		sqlStr += "( "
		sqlStr += "    SELECT DataID, ParentID, Name "
		sqlStr += "    FROM DTree t "
		sqlStr += "    WHERE t.DataID = %1 /*OriginID*/ "
		sqlStr += "    UNION ALL "
		sqlStr += "    SELECT  t.DataID, t.ParentID, t.Name "
		sqlStr += "    FROM DTree t "
		sqlStr += "        JOIN Recursive r ON t.DataID = r.ParentID "
		sqlStr += "        WHERE t.DataID <> t.ParentID "
		sqlStr += ") "
		sqlStr += "SELECT DataID, ParentID, Name "
		sqlStr += "FROM Recursive r "
		sqlStr += "where r.ParentID = %2 /* Main resolutions folder ID */ "
		sqlStr = str.format( sqlStr, nodeID, settings.mainResolutionFolderID )
		
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			return assoc{ "ok": false, "errMsg": res.errMsg }
		end
		
		if( length( res.data ) <= 0 )
			return assoc{ "ok": false, "errMsg": "Assigned node is not from JOC resolution." }
		end
		
		return assoc{ "ok": true, "errMsg": "", "data": res.data[1].DataID }
	end
	
	public	function Assoc GetConComSettings( Object prgCtx )
		
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'JOCResolutions', 'ConComSettings' )
		Assoc		ret
		if IsUndefined( settings ) or IsError( settings )
			ret = Assoc{ 
			'mainConComFolderID': undefined,
			'tempForDraftFolderID':undefined,
			'tempForApprovedFolderID':undefined,
			'tempForRejectedFolderID':undefined,
			'approvalTemplateFolderID':undefined
		}
		else
			ret = Str.StringToValue( settings )
		end
		
		return ret
	end
	
	public	function Assoc GetOpComSettings( Object prgCtx )
		
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'JOCResolutions', 'OpComSettings' )
		Assoc		ret
		if IsUndefined( settings ) or IsError( settings )
			ret = Assoc{ 
			'mainOpComFolderID': undefined,
			'tempForDraftFolderID':undefined,
			'tempForApprovedFolderID':undefined,
			'tempForRejectedFolderID':undefined,
			'approvalTemplateFolderID':undefined
		}
		else
			ret = Str.StringToValue( settings )
		end
		
		return ret
	end
	
	public	function Assoc getResolutionsSettings( Object prgCtx )
		
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'JOCResolutions', 'settings' )
		Assoc		ret
		if IsUndefined( settings ) or IsError( settings )
			ret = Assoc{ 
			'mainResolutionFolderID': undefined,
			'executedAttachClassification':undefined,
			'executedResolutionClassification':undefined,
			'approvedResolutionClassification':undefined,
			'draftAttachClassification':undefined,
			'classificationAllowingAddingAttachments':undefined,
			'classificationDraftSupportingMaterials':undefined,
			'executedMaterialClassification':undefined,
			'yearTemplateFolderID':undefined
		}
		else
			ret = Str.StringToValue( settings )
		end
		
		return ret
	end
	
	public	function Assoc getCommonSettings( Object prgCtx )
		
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'JOCResolutions', 'commonSettings' )
		Assoc		ret
		if IsUndefined( settings ) or IsError( settings )
			ret = Assoc{ 
			'availableEmails': undefined,
			'proxyGroups':{},
			'executedResolutionClassification':{}
		}
		else
			ret = Str.StringToValue( settings )
		end
		
		return ret
	end
	
	function Assoc CheckConComInFolder(object prgCtx, Integer nodeID, Assoc settings = Undefined)
		if IsUndefined(settings)
			settings	=	$KPOJOC.ResolutionsUtils.GetConComSettings( prgCtx )
		end
			
		if IsUndefined( settings ) or IsError( settings )
			return assoc{ "ok":false, "errMsg":"Cannot read Resolutions Settings"}
		end			
		
		string sqlCheck = "select * from DTreeAncestors a  where a.DataID = %1 and a.AncestorID = %2"
		sqlCheck = Str.Format(sqlCheck, nodeID, settings.mainConComFolderID)
		Dynamic dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck, false )
		if( !dbRes.ok )
			return assoc{ "ok":false, "errMsg":"Cannot check is document in Resolution folder'"}
		end
		
		if length( dbRes.data ) == 0 
			// not resolution document
			return assoc{ "ok":false, "errMsg":"" }
		else
			// resolution document
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		
	end
	
	function Assoc CheckInOpComFolder(object prgCtx, Integer nodeID, Assoc settings = Undefined)
		if IsUndefined(settings)
			settings	=	$KPOJOC.ResolutionsUtils.GetOpComSettings( prgCtx )
		end
			
		if IsUndefined( settings ) or IsError( settings )
			return assoc{ "ok":false, "errMsg":"Cannot read Resolutions Settings"}
		end			
		
		string sqlCheck = "select * from DTreeAncestors a  where a.DataID = %1 and a.AncestorID = %2"
		sqlCheck = Str.Format(sqlCheck, nodeID, settings.mainOpComFolderID)
		Dynamic dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck, false )
		if( !dbRes.ok )
			return assoc{ "ok":false, "errMsg":"Cannot check is document in Resolution folder'"}
		end
		
		if length( dbRes.data ) == 0 
			// not resolution document
			return assoc{ "ok":false, "errMsg":"" }
		else
			// resolution document
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		
	end
	
	function Assoc CheckInResolutionFolder(object prgCtx, Integer nodeID, Assoc settings = Undefined)
		if IsUndefined(settings)
			settings	=	$KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
		end
			
		if IsUndefined( settings ) or IsError( settings )
			return assoc{ "ok":false, "errMsg":"Cannot read Resolutions Settings"}
		end			
		
		string sqlCheck = "select * from DTreeAncestors a  where a.DataID = %1 and a.AncestorID = %2"
		sqlCheck = Str.Format(sqlCheck, nodeID, settings.mainResolutionFolderID)
		Dynamic dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck, false )
		if( !dbRes.ok )
			return assoc{ "ok":false, "errMsg":"Cannot check is document in Resolution folder'"}
		end
		
		if length( dbRes.data ) == 0 
			// not resolution document
			return assoc{ "ok":false, "errMsg":"" }
		else
			// resolution document
			return assoc{ "ok":true, "errMsg":"" }
		end
		
		
	end
	script CreateAttachment
		function Assoc CreateAttachment(Object prgCtx, DAPINODE originalNode, integer parentID, String creationType, Assoc fileInfo )
			
			Assoc retVal = Assoc.CreateAssoc()
			retVal.ok = false
			retVal.errMsg = 'Not implemended create util'
			
			//Use Admin context
			object admPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
			
			Dynamic res, AttrData
			DAPINODE newNode
			Object WebNode
			
			switch fileInfo.fileSelect_content_type
				case 'application/vnd.ms-outlook'
					WebNode = $WebNode.WebNodes.GetItem( 749 ) 
				end
				default
					WebNode = $WebNode.WebNodes.GetItem( 144 )
				end
			end
			
			Object llnode = WebNode.LLNode()
			
			//Get parent folder
			DAPINODE parentNode = DAPI.GetNodeByID(admPrgCtx.DapiSess(), DAPI.BY_DATAID, parentID )
			if IsError( parentNode )
				retVal.errMsg = [KPOJOC.CannotGetParentNode] + " " + Str.String(parentNode)
				return retVal
			end
			
			assoc checkExist = .getSubfolder( prgCtx, parentNode, originalNode )
			if( checkExist.ok )
				parentNode = checkExist.node
			else
				return 	checkExist
			end
			
			DAPINODE	inheritNode = parentNode
			Assoc createInfo
			
			// Allocate the node
			Assoc allocInfo = Assoc.CreateAssoc()
			allocInfo.inheritNode = parentNode
			
			String tempName = originalNode.pName + "_" + fileInfo.fileSelect_filename
			res = llnode.NodeAlloc( parentNode, tempName, allocInfo, undefined )
			
			if (res.ok)
				newNode = res.node
				inheritNode = res.inheritNode
			else
				retVal.errMsg = [KPOJOC.CannotAllocateNode] + " " + Str.String(res.errMsg)
				return retVal
			end
			createInfo.InheritNode = inheritNode
			
			// Get AttrData of original
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( admPrgCtx, originalNode, TRUE )
			If !res.OK
				retVal.errMsg = [KPOJOC.CannotGetOriginalCategories] + " " + Str.String(res.errMsg)
				return retVal
			end
			AttrData = res.AttrData	
			createInfo.AttrDataObj = AttrData
			
			// Create the node (finally!)
			res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
			if (!res.ok)
				retVal.errMsg = [KPOJOC.CannotCreateNode] + " " + Str.String(res.errMsg)
				return retVal
			end
			retVal.value = newNode
			
			//Add version
			Assoc versionInfo  = Assoc.CreateAssoc()
			versionInfo.filename = fileInfo.fileSelect_filename
			//versionInfo.fileType = fileInfo.pFileType //determined automatically
			versionInfo.mimeType = fileInfo.fileSelect_content_type
			versionInfo.VersionFile = fileInfo.fileSelect
			versionInfo.platform = DAPI.PLATFORM_WINDOWS
			
			res = llNode.NodeAddVersion( newNode, versionInfo )
			if (!res.ok)
				DAPI.DeleteNode(newNode) 
				retVal.errMsg = [KPOJOC.CannotCreateVersion] + " " + Str.String(res.errMsg)
				return retVal
			end
			Record parRec = RecArray.CreateRecord( {'DataID', 'SubType'}, { originalNode.pParentID, originalNode.pSubType } )
			$Classification.ClassificationUtils.CopyItemClassifications(	admPrgCtx, \
																			originalNode.pID, \
																			newNode.pID,
																			parRec )
			//Create xReference
			res = .CreateXReference(prgCtx, originalNode.pID, newNode.pID, str.format( "RESOLUTION_%1_ATTACHMENT", Str.Upper( creationType ) ), '')
			if !res.OK
				DAPI.DeleteNode(newNode) 
				retVal.errMsg = [KPOJOC.CreateXReferense] + Str.String(res.errMsg)
				return retVal
			end
	
			//Copy Permissions
			res = $PMEDOCATTACHMENTS.Utils.CopyPermissions( admPrgCtx, newNode.pID, originalNode.pID )
			If !res.OK
				DAPI.DeleteNode(newNode) 
				retVal.errMsg = [KPOJOC.CopyPermissions] + " " + Str.String(res.errMsg)
				return retVal
			end
			
			retVal.ok = true
			return retVal
		end
	endscript
	
	function Assoc getNodeByName (Object prgCtx, DAPINODE parentNode, Integer nodeType, String nodeName)
		
		Assoc retValue = Assoc.CreateAssoc()
		retValue.ok = true
		DAPINODE	node = DAPI.GetNode( nodeName, parentNode, false)
		if isDefined( node ) and isNotError ( node )
			retValue.value	= node
		else
			retValue.ok	= false
		end
		return retValue
	end
		
	function Assoc CopyPermissions( object prgCtx, Integer nodeID, Integer inheritNodeID )
	
		Assoc result = Assoc.CreateAssoc()
		
		Dynamic node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		Dynamic	node1 = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, inheritNodeID )
		
		Dynamic	status, llnode, llnode1, webNode, webNode1, dapiCtx, checkVal
		Integer i
		
		if( IsNotError( node ) && IsNotError( node1 ) )
		
			checkVal = $LLIApi.NodeUtil.FindDapiCtx( node )
			if ( checkVal.OK == TRUE )		
				dapiCtx = checkVal.DapiCtx
				webNode = $WebNode.WebNodes.GetItem( node.pSubType )
				webNode1 = $WebNode.WebNodes.GetItem( node1.pSubType )
				if( IsNotError( webNode ) && IsNotError( webNode1 ) )
					llnode = webNode.LLNode();
					llnode1 = webNode1.LLNode();
					if( IsNotError( llnode ) && IsNotError( llnode1 ) )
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
						result = status
					else
						result = Assoc{ "ok":false, "errMsg":"Can't get ll nodes."}
					end
				else
					result = Assoc{ "ok":false, "errMsg":"Can't get web nodes."}
				end
			else
				result = Assoc{ "ok":false, "errMsg":"Can't get dapiCtx"}	
			end		
		else
			result = Assoc{ "ok":false, "errMsg":"Can't get nodes."}
		end
		
		return result
	end
	
	function Assoc CreateXReference(Object prgCtx, Integer nodeID, Integer xNodeID, String refType, String comments = '')
		
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		
		Dynamic			dbResults, res
		String			sqlStatement
		DAPISESSION		dSession = prgCtx.DapiSess()
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		DAPINODE 		node= DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, nodeID)
		DAPINODE 		xNode= DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, xNodeID)
		
		if ( IsError( node ) || IsError( xNode ) )
			retVal.ok = FALSE
			retVal.errMsg = [RECMAN_ERRORS.CannotGetNode]
			return retVal
		end
		
		sqlStatement = "SELECT * FROM RM_DocXRef WHERE DataID =:A1 AND DocXRefTyp=:A2 AND XDataID=:A3"
		dbResults = CAPI.Exec( LLConnect, sqlStatement, nodeID, refType, xNodeID )
		
		if ( !IsError( dbResults ) && Length( dbResults ) > 0 )
			retVal.ok = FALSE
			retVal.errMsg = [RecMan_Label.CrossReferenceAlreadyExist]
			return retVal
		end	
		
		Assoc 	xRefInfo
		xRefInfo.Node = node
		xRefInfo.xNode = xNode
		xRefInfo.DocXRefTyp = refType
		xRefInfo.xComments = comments
		
		res = $RecMan.RIMSUtils.CreateXReference( prgCtx, xRefInfo )
			
		if ( !res.ok )
			retVal.ok = FALSE
			retVal.errMsg = res.errMsg
			return retVal
		end	
		
		retVal.ok = true
		return retVal
	end
	
	public function string getfileExt( string name )
		list nameparts = str.elements( name, '.')
		if( length( nameparts ) > 0 )
			return nameparts[ length( nameparts ) ]
		end
		return ''
	end
	
	public function void renameNode(Object prgCtx, DAPINODE node, String newNodeName)
	
			if( newNodeName && node.pNAME != newNodeName )
				
				Object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
				Assoc extendedData, nodeRetInfo
				Dynamic l
				assoc _name = assoc{ 
				"fullname" : node.pNAME,
				"mlNames" : assoc{ 
					//"en" : "tmpName",
					//"ru_RU" : "tmpName" 
				},
				"name" : node.pNAME,
				"nameFormat" : ":name:",
				"ok":true 
			}
				nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
				Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
				if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
					
					Assoc newNames
					for l in Assoc.Keys( multilingualName.names )
						newNames.( l ) = newNodeName
					end
					
					llnode.NodeRename( node, newNames ) 
				else
				
					llnode.NodeRename( node, newNodeName )
				end	
				// update the node for restoring "extendedData"
				// other wise we have some problems (extendedData.name.name is undefined )
				extendedData = node.pExtendedData 
				nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
				
				if( extendedData )
					extendedData.name = _name
					multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
					if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
						for l in Assoc.Keys( multilingualName.names )
							extendedData.name.mlNames.( l ) = newNodeName
						end	
					else
						extendedData.name.mlNames.( "en" ) = newNodeName 
					end
				end
				node.pExtendedData = extendedData 
				DAPI.UpdateNode( node )
			end
	
	
	end
	
	public function string getMimeTypeByFileName( string filename )
		string fileExt = .getfileExt( filename )
		string mimeType = 'application/octet-stream'
		//Alternative:
		//mimeType = $WebDsp.MimeTypePkg.GetFileExtMIMEType(fileExt)
		switch fileExt
			case 'pdf'
				mimeType = 'application/pdf'
			end
			case 'jpg'
				mimeType = 'image/jpg'
			end
			case 'jpeg'
				mimeType = 'image/jpeg'
			end
			case 'png'
				mimeType = 'image/png'
			end
			case 'tip'
				mimeType = 'image/tip'
			end
			case 'tif', 'tiff'
				mimeType = 'image/tiff'
			end
			case 'bmp'
				mimeType = 'image/bmp'
			end
			case 'xls'
				mimeType = 'application/vnd.ms-excel'
			end
			case 'xlsx'
				mimeType = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'
			end
			case 'xhtml'
				mimeType = 'application/xhtml+xml'
			end
			case 'docx'
				mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
			end
			case 'dotx'
				mimeType = 'application/vnd.openxmlformats-officedocument.wordprocessingml.template'
			end
			case 'doc', 'dot'
				mimeType = 'application/msword'
			end
			case 'pptx'
				mimeType = 'application/vnd.openxmlformats-officedocument.presentationml.presentation'
			end
			case 'ppt'
				mimeType = 'application/vnd.ms-powerpoint'
			end
			case 'msg'
				mimeType = 'application/vnd.ms-outlook'
			end
			case 'zip'
				mimeType = 'application/zip'
			end
			case 'rar'
				mimeType = 'application/vnd.rar'
			end
			default
				mimeType = 'application/octet-stream'
			end
		end
		return mimeType
	end
	
	public function String getIntroSpeach(Record event, Dynamic obj, Assoc taskData)
		integer		workid, subworkid, taskid
		String 		retVal = ''
		
		if( isFeature( obj, 'taskStatus' ) && isDefined( obj.taskStatus ) &&
			isDefined( obj.taskStatus.subwork_subworkid ) &&
			isDefined( obj.taskStatus.subworktask_taskid ) &&
			isDefined( obj.taskStatus.work_workid )
		)
			workid = obj.taskStatus.SubWorkTask_WorkID
			subworkid = obj.taskStatus.SubWorkTask_SubWorkID
			taskid = obj.taskStatus.SubWorkTask_TaskID
			string performerName = ( isFeature(obj, 'Performer') )?obj.Performer.Name:''
			object performerPrgCtx
			if( performerName )
				assoc resPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( performerName )
				if( resPrgCtx.ok )
					performerPrgCtx = resPrgCtx.pSession
					assoc packagesData = $KPOJOC.WFUtils.GetWorkPackages( performerPrgCtx, workid, subworkid, taskid )
					if( packagesData.ok ) 
						dynamic r, values, child
						boolean attrsPacckageIsFind = false
						integer i =1
						for ( i = 1; i<=Length( packagesData.data ); i+=1 )
							r = packagesData.data[ i ]
							Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
							if ( IsDefined( dataType ) && dataType.OSName == 'WFAttributes' )
								attrsPacckageIsFind = true
								break
							end 
						end
						if( attrsPacckageIsFind )
							dynamic uData = r.USERDATA
							values = uData.Content.RootSet.ValueTemplate.Values[ 1 ]
							for child in uData.Content.RootSet.Children
								if ( child.Type == 11 && child.Name == "Introductory_speech" )
									retVal = values.( child.ID ).Values[1]
									break
								end
							end
						end
					end
				end
			end
		end
		if Length(retVal) > 0
			retVal = Str.ReplaceAll(retVal, Str.CRLF, '<br/>')
			retVal = Str.ReplaceAll(retVal, Str.CR, '<br/>')
		end
		return retVal
	end
	
	public function Assoc MoveResolutionTo(	Object prgCtx, \
								WAPIWORK	work, \
								Integer		workID, \
								Integer		subWorkID, \
								Integer		taskID, \
								String 		targetStatus) 
		//use admin context to move nodes
		prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		Object		dapiCtx	= prgCtx.DSession()
		//RecArray	array = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		Object		wapiCtx = prgCtx.WSession()
		
		
		Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
		Assoc rtnVal = assoc{"ok":true, "errMsg":''}
		Dynamic res
		
		if IsError(taskInfo)
			return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
		end
		Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
		
		DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
		if  isUndefined( mainDoc ) or isError ( mainDoc )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get mainDoc node: " + Str.String(mainDoc)
			return rtnVal
		end
		DAPINODE resolutionFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDoc.pPARENTID)
		if  isUndefined( resolutionFolder ) or isError ( resolutionFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get resolutionFolder node: " + Str.String(resolutionFolder)
			return rtnVal
		end
		DAPINODE currentStatusFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, resolutionFolder.pPARENTID)
		if  isUndefined( currentStatusFolder ) or isError ( currentStatusFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get currentStatusFolder node: " + Str.String(currentStatusFolder)
			return rtnVal
		end
		
		if currentStatusFolder.pNAME == targetStatus
			// we already in the target folder
			return rtnVal
		end
		
		DAPINODE yearFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, currentStatusFolder.pPARENTID)
		if  isUndefined( yearFolder ) or isError ( yearFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get yearFolder node: " + Str.String(yearFolder)
			return rtnVal
		end
		DAPINODE targetFolder =  DAPI.GetNode( targetStatus, yearFolder)
		if isUndefined( targetFolder ) or isError ( targetFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get targetFolder: " + Str.String(targetFolder)
			return rtnVal
		end
		
		Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( resolutionFolder.pSUBTYPE )
		if isDefined( llNode ) && isNotError( llNode )
			Assoc moveInfo
			moveInfo.ForcePermInherit = true
			// ******** MOVE **********
			res = llNode.NodeMove(resolutionFolder, targetFolder, Undefined, moveInfo)
			if ( IsError( res ) )
				rtnVal.ok = FALSE
				rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], resolutionFolder.pName, targetFolder.pName )
				return rtnVal
			end
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = res.errMsg
				return rtnVal
			end
		else
			rtnVal.ok = FALSE
			rtnVal.errMsg = "Can't get llnode object"
			return rtnVal
		end  
		
		// ****** SET STATUS TO ATTR *********
		Assoc settings	=	$KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
		List resolutionChildren = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, resolutionFolder.pID)
		
		Dynamic item
		for item in resolutionChildren
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, item, TRUE )
			If !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant get categories for node " + item.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
			Dynamic itemAttrData = res.AttrData
			Integer targetStatusID
			
			switch targetStatus
				case "Draft"
					targetStatusID = settings.status_draft
				end
				case "Approved"
					targetStatusID = settings.status_approved
				end
				case "Executed"
					targetStatusID = settings.status_executed
				end
				case "Rejected"
					targetStatusID = settings.status_rejected
				end
				case "Withdrawn"
					targetStatusID = settings.status_withdrawn
				end
				default
					rtnVal.ok = false
					rtnVal.errMsg = "Cant get document status for category"
					return rtnVal
				end
			end
			
			$SSCOMMON.Utils.SetAttrValue(itemAttrData, settings.statusCategory, settings.statusAttr, targetStatusID)
			
			//update category
			llNode = $LLIAPI.LLNodeSubSystem.getItem( item.pSubType )
			res = llNode.NodeCategoriesUpdate( item, itemAttrData )
						
			if !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant update categories for node " + item.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
			
		end
		
		return rtnVal
	end
	
	public function Assoc MoveConComApprovalTo(	Object prgCtx, \
								WAPIWORK	work, \
								Integer		workID, \
								Integer		subWorkID, \
								Integer		taskID, \
								String 		targetStatus) 
		//use admin context to move nodes
		prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		Object		dapiCtx	= prgCtx.DSession()
		//RecArray	array = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		Object		wapiCtx = prgCtx.WSession()
		
		
		Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
		Assoc rtnVal = assoc{"ok":true, "errMsg":''}
		Dynamic res
		
		if IsError(taskInfo)
			return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
		end
		Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
		
		DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
		if  isUndefined( mainDoc ) or isError ( mainDoc )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get mainDoc node: " + Str.String(mainDoc)
			return rtnVal
		end
		DAPINODE resolutionFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDoc.pPARENTID)
		if  isUndefined( resolutionFolder ) or isError ( resolutionFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get resolutionFolder node: " + Str.String(resolutionFolder)
			return rtnVal
		end
		DAPINODE currentStatusFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, resolutionFolder.pPARENTID)
		if  isUndefined( currentStatusFolder ) or isError ( currentStatusFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get currentStatusFolder node: " + Str.String(currentStatusFolder)
			return rtnVal
		end
		
		if currentStatusFolder.pNAME == targetStatus
			// we already in the target folder
			return rtnVal
		end
		
		DAPINODE yearFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, currentStatusFolder.pPARENTID)
		if  isUndefined( yearFolder ) or isError ( yearFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get yearFolder node: " + Str.String(yearFolder)
			return rtnVal
		end
		DAPINODE targetFolder =  DAPI.GetNode( targetStatus, yearFolder)
		if isUndefined( targetFolder ) or isError ( targetFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get targetFolder: " + Str.String(targetFolder)
			return rtnVal
		end
		
		Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( resolutionFolder.pSUBTYPE )
		if isDefined( llNode ) && isNotError( llNode )
			Assoc moveInfo
			moveInfo.ForcePermInherit = true
			// ******** MOVE **********
			res = llNode.NodeMove(resolutionFolder, targetFolder, Undefined, moveInfo)
			if ( IsError( res ) )
				rtnVal.ok = FALSE
				rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], resolutionFolder.pName, targetFolder.pName )
				return rtnVal
			end
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = res.errMsg
				return rtnVal
			end
		else
			rtnVal.ok = FALSE
			rtnVal.errMsg = "Can't get llnode object"
			return rtnVal
		end  
		
		// ****** SET STATUS TO ATTR *********
		Assoc settings	=	$KPOJOC.ResolutionsUtils.GetConComSettings( prgCtx )
		List resolutionChildren = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, resolutionFolder.pID)
		
		Dynamic item
		for item in resolutionChildren
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, item, TRUE )
			If !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant get categories for node " + item.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
			Dynamic itemAttrData = res.AttrData
			Integer targetStatusID
			
			switch targetStatus
				case "Draft"
					targetStatusID = settings.status_draft
				end
				case "Approved"
					targetStatusID = settings.status_approved
				end
				case "Rejected"
					targetStatusID = settings.status_rejected
				end
				default
					rtnVal.ok = false
					rtnVal.errMsg = "Cant get document status for category"
					return rtnVal
				end
			end
			
			$SSCOMMON.Utils.SetAttrValue(itemAttrData, settings.statusCategory, settings.statusAttr, targetStatusID)
			
			//update category
			llNode = $LLIAPI.LLNodeSubSystem.getItem( item.pSubType )
			res = llNode.NodeCategoriesUpdate( item, itemAttrData )
						
			if !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant update categories for node " + item.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
			
		end
		
		return rtnVal
	end
	
	public function Assoc MoveOpComApprovalTo(	Object prgCtx, \
								WAPIWORK	work, \
								Integer		workID, \
								Integer		subWorkID, \
								Integer		taskID, \
								String 		targetStatus) 
		//use admin context to move nodes
		prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		Object		dapiCtx	= prgCtx.DSession()
		//RecArray	array = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		Object		wapiCtx = prgCtx.WSession()
		
		
		Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
		Assoc rtnVal = assoc{"ok":true, "errMsg":''}
		Dynamic res
		
		if IsError(taskInfo)
			return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
		end
		Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
		
		DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
		if  isUndefined( mainDoc ) or isError ( mainDoc )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get mainDoc node: " + Str.String(mainDoc)
			return rtnVal
		end
		DAPINODE resolutionFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDoc.pPARENTID)
		if  isUndefined( resolutionFolder ) or isError ( resolutionFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get resolutionFolder node: " + Str.String(resolutionFolder)
			return rtnVal
		end
		DAPINODE currentStatusFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, resolutionFolder.pPARENTID)
		if  isUndefined( currentStatusFolder ) or isError ( currentStatusFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get currentStatusFolder node: " + Str.String(currentStatusFolder)
			return rtnVal
		end
		
		if currentStatusFolder.pNAME == targetStatus
			// we already in the target folder
			return rtnVal
		end
		
		DAPINODE yearFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, currentStatusFolder.pPARENTID)
		if  isUndefined( yearFolder ) or isError ( yearFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get yearFolder node: " + Str.String(yearFolder)
			return rtnVal
		end
		DAPINODE targetFolder =  DAPI.GetNode( targetStatus, yearFolder)
		if isUndefined( targetFolder ) or isError ( targetFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get targetFolder: " + Str.String(targetFolder)
			return rtnVal
		end
		
		Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( resolutionFolder.pSUBTYPE )
		if isDefined( llNode ) && isNotError( llNode )
			Assoc moveInfo
			moveInfo.ForcePermInherit = true
			// ******** MOVE **********
			res = llNode.NodeMove(resolutionFolder, targetFolder, Undefined, moveInfo)
			if ( IsError( res ) )
				rtnVal.ok = FALSE
				rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], resolutionFolder.pName, targetFolder.pName )
				return rtnVal
			end
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = res.errMsg
				return rtnVal
			end
		else
			rtnVal.ok = FALSE
			rtnVal.errMsg = "Can't get llnode object"
			return rtnVal
		end  
		
		// ****** SET STATUS TO ATTR *********
		Assoc settings	=	$KPOJOC.ResolutionsUtils.GetOpComSettings( prgCtx )
		List resolutionChildren = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, resolutionFolder.pID)
		
		Dynamic item
		for item in resolutionChildren
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, item, TRUE )
			If !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant get categories for node " + item.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
			Dynamic itemAttrData = res.AttrData
			Integer targetStatusID
			
			switch targetStatus
				case "Draft"
					targetStatusID = settings.status_draft
				end
				case "Approved"
					targetStatusID = settings.status_approved
				end
				case "Rejected"
					targetStatusID = settings.status_rejected
				end
				default
					rtnVal.ok = false
					rtnVal.errMsg = "Cant get document status for category"
					return rtnVal
				end
			end
			
			$SSCOMMON.Utils.SetAttrValue(itemAttrData, settings.statusCategory, settings.statusAttr, targetStatusID)
			
			//update category
			llNode = $LLIAPI.LLNodeSubSystem.getItem( item.pSubType )
			res = llNode.NodeCategoriesUpdate( item, itemAttrData )
						
			if !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant update categories for node " + item.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
			
		end
		
		return rtnVal
	end
	public function Assoc getMapObjectNameByWorkID(	Object prgCtx, Integer	workID )
		string sqlStm = "select DTree.Name from WSubWork " +
						"left join WMap on  WSubWork.SubWork_MapID = WMap.Map_MapID " +
						"left join DTree on DTree.DataID=WMap.Map_MapObjID " +
						"where WSubWork.SubWork_WorkID = %1"
		sqlStm = str.format( sqlStm, workID )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		return res
	end
	
	function Assoc getAttrStringValue(Object prgCtx, Dynamic attrData, Integer catID, Integer attrID)
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined, "value":Undefined}
		Dynamic res
			
		String retValue, stmt

		Dynamic rawValue
		
		retValue = Undefined
		//categoryValues = $SSCOMMON.Utils.GetAttrValues(attrData, catID)
		Assoc attrs = $SSCOMMON.Utils.GetAttrDefAndValues(attrData, catID)
		Assoc attr = attrs.(attrID)
		
		rawValue = attr.values[1]
		if( !isDefined( rawValue ) )
			retVal.ok = false
			retVal.errMsg = "One or more attributes of 'Folder organize' settings was't filling."
			return RetVal
		end
		if attr.Type == 600 //dictionary
			
			stmt = "select " + attr.DictionaryDisplayFieldName + \
					" from " + attr.DictionaryTableName + \
					" where " + attr.CurrentPrimaryKey + " = " + Str.String(rawValue)
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
			
			if !res.ok
				retVal.ok = false
				retVal.errMsg = res.errMsg
				return RetVal
			end	
			if Length(res.data) == 0
				retVal.ok = false
				retVal.errMsg = "Cant find dictionary value"
				return RetVal
			end
			retValue = Str.String(res.data[1].(attr.DictionaryDisplayFieldName))
			 
		elseif attr.Type in {10058, 630} //Date, PAWD Date
			retValue = Date.DateToString(rawValue, "%Y%m%d")
		else
			retValue = Str.String(rawValue)
		end
		If IsUndefined(retValue)
			retVal.ok = false
			retVal.errMsg = "Cant find value for attribute " + attr.DisplayName
			return RetVal
		end
		retVal.value = retValue
				
		return retVal
	end
end
