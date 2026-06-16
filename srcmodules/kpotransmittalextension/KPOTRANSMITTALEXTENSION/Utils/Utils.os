package KPOTRANSMITTALEXTENSION::Utils

public object Utils inherits KPOTRANSMITTALEXTENSION::KPOTransmittalExtensionRoot
	
	function void fixEmptyUsers()
		
		Object			prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT		LLConnect = dbConnect.fConnection
		UAPISESSION		uSession = prgCtx.USession().fSession
		String			query = "select * from DTreeCore where SubType = 31402 and Status >= 0 and ExtendedData like '%''llusers''={A<1,?>}%'"
		String			queryPerf = "select AssignedTo from Assignees where DataID = "
		Dynamic			dbResults, item, dbPerfRes, perf, dbRes
		Assoc			extData
		Object			llnode = $LLIAPI.LLNodeSubsystem.GetItem(31402)
		RecArray		user
		List			llusers
		
		echo('start')
		
		dbResults = CAPI.Exec( LLConnect, query )
		
		if ( IsNotError( dbResults ) && Length( dbResults ) > 0 )
			for item in dbResults
				/*extData = Str.StringToValue(item.ExtendedData)*/
				
				DAPINODE	node = DAPI.GetNodeByID( prgCtx.fDSession.fSession, item.DataID )
				extData = node.pExtendedData
				llusers = {}
				dbPerfRes = CAPI.Exec( LLConnect, queryPerf + Str.ValueToString(item.DataID) )
				if ( IsNotError( dbPerfRes ) && Length( dbPerfRes ) > 0 )
					for perf in dbPerfRes
						user = UAPI.GetUserByID(uSession, perf.AssignedTo)
						llusers = List.SetAdd(llusers, Assoc.FromRecord(user[1]))
					end
					extData.Discipline.llusers = llusers
					node.pExtendedData = extData
					dbRes = llnode.NodeUpdate(node)
							if !(dbRes.ok)
								echo('error 3')
							end	
				else
					echo('error 2')
				end
				
			end
		else
			echo('error 1')
		end
		echo('finish')
	end
	
	public function void _testVerifyPDFSignature()
		Dynamic d = JavaObject.InvokeStaticMethod(
						"ru.kpopackage.PDFCheck",
						"sayMeow",
						{3})
		if IsError(d)
			String s
			Dynamic errStack = JavaObject.GetErrorStack()
			String stackTrace = ""
			for s in errStack
				stackTrace += s + Str.CR
				echo( s )
			end
		end
		
		Integer docID = 11609945
		Object admPrgCtx = $CMBASE.Utils.GetAdminPrgCtx()
		DAPINODE docNode = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, docId)
		if IsError(docNode)
				echo(Str.String(docNode))
				return
		end
		
		Assoc res = .checkPDFSignatures(admPrgCtx, {'KuzenE@kpo.kz'}, docID)
		echo(res)
		/*
		DAPIVERSION docVer = DAPI.GetVersion(docNode, DAPI.VERSION_GET_CURRENT)
		if isError(docVer)
			echo(Str.String(docVer))
			return 
		end
		
		string uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		string fmpath =  $FileUtils.GetTempDirWithName( "edpm" ) + uuid
		Dynamic status = DAPI.FetchVersion(docVer, fmpath)
		if isError(status)
			echo(Str.String(status))
			return 
		end
		
		d = JavaObject.InvokeStaticMethod(
						"ru.kpopackage.PDFCheck",
						"getStampsInfo",
						{fmpath, true}) // file path, debug (default false)
		if IsError(d)
			String s				
			Dynamic errStack = JavaObject.GetErrorStack()
			String stackTrace = ""
			for s in errStack
				stackTrace += s + Str.CR
				echo( s )
			end
		end
		
		echo("Deleted temp file: ", File.Delete(fmpath))
		* */
		 
	end
	
	public function Assoc checkPDFSignatures(object prgCtx, List userEmails, Dynamic doc)
		// doc - may be Integer (documentID) or DAPINODE or String path to file
		
		Assoc settings = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
		// func=kpotransext.generalsettings
		if !(IsFeature(settings, "CheckPDFsignatures") && settings.CheckPDFsignatures)
			return assoc{"ok":true, "errMsg":Undefined}
		end
				
		// debugMode - additional info in console about signature from java
		Boolean debugMode = false
		if IsFeature(settings, "PDFSignDebugMode") && settings.PDFSignDebugMode
			debugMode = true
		end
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
				retVal.errMsg = "File " + doc.pNAME + " is not a PDF type"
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
		
		Assoc res = .getPDFSignatures(prgCtx, filepath, debugMode)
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
			retVal.errMsg = "Digital signature was not found"
		end
		
		if needToDeleteTempFile
			echo("Deleted temp file: ", File.Delete(filepath))
		end
		return retVal
	end 
	
	public function Assoc getPDFSignatures(Object prgCtx, String filepath, boolean debugMode = false)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":{}}
		
		Dynamic jRes = JavaObject.InvokeStaticMethod(
						"ru.kpopackage.PDFCheck",
						"getStampsInfo",
						{filepath, debugMode}) // file path, debug (default false)
		if IsError(jRes)
			String s				
			Dynamic errStack = JavaObject.GetErrorStack()
			String stackTrace = ""
			for s in errStack
				stackTrace += s + Str.CR
				echo( s )
				
			end
			retVal.ok = false
			retVal.errMsg = s
			return retVal
		end
		
		if !jRes.ok
			retVal.ok = false
			retVal.errMsg = jRes.errMsg
			return retVal
		end
		
		retVal.data = jRes.data
		return retVal
	end
	
	public function Assoc UploadFile(Object prgCtx, String FilePath, String name, DAPINODE parentNode, String fileExt) 
		
		Assoc retval
		
		List checkList = DAPI.ListSubNodes( parentNode, Str.Format(" Name = N'%1'", name + '.' + fileExt)) 
		if IsNotError(checkList) && Length(checkList) == 1
			retval.ok = true
			retval.node = checkList[1]	
		else
			 retval = $KPOTRANSMITTALEXTENSION.Utils.CreateNewNode(prgCtx, FilePath, name, parentNode, fileExt)
		end
		
		if retval.ok
    		retval = $KPOTRANSMITTALEXTENSION.Utils.AddVersion (prgCtx, FilePath, name, retval.Node, fileExt , TRUE, TRUE)         
   		end
	
		return retval
	end
	
	public function  CheckCommens(Object dapiCtx, Dynamic request) 
		//Object	dapiCtx	= .PrgSession().DSession()
		dynamic row, dbResult
		String  query
		integer count = 1
		RecArray.AddField( request, { 'Editted' })
		
		for row in request
			if IsFeature(row, 'id')
				query = "select top 1 * from trans_recip_response_hist trh where trh.id = :A1 order by trh.receipt_time DESC"
				dbResult = CAPI.Exec( dapiCtx.fDbConnect.fConnection, query, row.id)
					if Length(dbResult)== 1
						request[count].response = dbResult[1].response
						request[count].response_ip = dbResult[1].response_ip
						request[count].reference = dbResult[1].reference
						request[count].comments_originator_id = dbResult[1].comment_originator_id
						request[count].receipt_time = dbResult[1].receipt_time
						request[count].Editted = true
					end
					count = count+1
			end
		end
		return request
	end
	
	public function Assoc  CreateNewNode(Object prgCtx, String FilePath, String name, DAPINODE parentNode, String fileExt)
    
	    Assoc ret = Assoc.CreateAssoc()  
	    ret.OK = true
	    ret.errMsg = ""   
	    
	    Object llNode 
			
     	Dynamic mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType(fileExt)               
        Assoc createInfo = Assoc.CreateAssoc()  
      	createInfo.fileType = fileExt
      	createInfo.mimeType = mimeType
      	createInfo.attrCacheID = Undefined
      	createInfo.filename = name + '.' + fileExt 
      	Dynamic exeRes, allocNode
      	  
     
      	llNode = $LLIAPI.LLNodeSubSystem.GetItem( 144 )
        if IsError( llNode )  or  IsUndefined( llNode )  
        	ret.OK = FALSE
     	end    
     
	     if ret.OK
	     	allocNode = llNode.NodeAlloc( parentNode, name + '.' + fileExt )
	      	if  !allocNode.OK 
	        	ret.OK = FALSE
	        end
	     end             
	     
	     if ret.OK   
	     	exeRes = llNode.NodeCreate( allocNode.Node, parentNode, createInfo )
	        if !exeRes.OK
	        	ret.OK = FALSE
	        else
	        	ret.Node = allocNode.Node
	        	ret.llNode = llNode                       
	       	end
	     end  
	     
	     if !ret.OK && (ret.errMsg == '')
	     	ret.errMsg = Str.Format([TRANSMITTALEXTENSION_MESSAGE.CreatingNewNodeError], Str.String( name ) + fileExt, parentNode.pName) 
	     end
	   
	     return ret
	end
			    
	public function AddVersion(Object prgCtx, String FilePath, String name, DAPINODE node, String fileExt, DeleteAfterAttach = FALSE, RenameIfAlreadyExist = TRUE)
		  
		Assoc ret = Assoc.CreateAssoc()
		ret.OK = true
		ret.errMsg = ""
		ret.node = node
		Assoc  createInfo
		Dynamic  exeRes
		String extension = fileExt
		       
		 	        
		Dynamic mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( extension )
	    createInfo = Assoc.CreateAssoc()
	    Str.ReplaceAll(FilePath, '\\\\', '\')
	    createInfo.versionFile = WEB.decodeForURL( FilePath )
	    createInfo.fileType = extension
	    createInfo.mimeType = mimeType
	    Object llNode  
	   
	    llNode = $LLIAPI.LLNodeSubSystem.GetItem( 144 )
	          
	    if IsError( llNode )  or  IsUndefined( llNode )  
	    	ret.OK = FALSE
	    else            
		    exeRes = llNode.NodeAddVersion( node , createInfo )                
		    if !exeRes.OK
		    	ret.OK = FALSE
		    else
		    	ret.versionId = exeRes.Version.pNUMBER
		      	ret.llNode = llNode   
		    end 
	 	end 
		    
		if !ret.OK && (ret.errMsg == "")
		 	ret.errMsg = Str.Format([TRANSMITTALEXTENSION_MESSAGE.AddVersionError], FilePath, node.pName)
		end 
					     
		return ret
	end
	
	function Assoc unmarkReleaseNode(Object prgCtx, Integer nodeId) 
		
		Assoc ret
		ret.ok = true
		
		String sqlStr = 'update DTreeCore set ExAtt1 = null where DataID = :A1'
		Dynamic status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, nodeId)
		if IsError(status)
			ret.ok = false
			ret.errMsg = Str.Format('SQL ERROR: Could not change revision mark [%1, :A1 = %2]', sqlStr, nodeId)
		end
		
		return ret
	end
	
	function Assoc markReleaseNode(Object prgCtx, Integer nodeId)
		
		Assoc ret
		ret.ok = true
		
		String sqlStr = "update DTreeCore set ExAtt1 = 'R' where DataID = :A1"
		Dynamic status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, nodeId)
		if IsError(status)
			ret.ok = false
			ret.errMsg = Str.Format('SQL ERROR: Could not change revision mark [%1, :A1 = %2]', sqlStr, nodeId)
		end
		
		return ret
	end
	
	public function Integer GetCategoryIDByDocID(Object prgCtx, Integer objId) 
		
		CAPICONNECT	cconn = prgCtx.fDbConnect.fConnection
		String query = "SELECT DefID FROM LLAttrData WHERE ID = :A1"
		RecArray recordset = CAPI.Exec( cconn, query, objId )
		
		return recordset[1].DefID
	end
	
	public function setReviewMark(Integer taskId, String docName, Integer userID)
	
		Assoc ret
		Object admPrgCtx = $CMBASE.Utils.GetAdminPrgCtx()
		Dynamic status
		DAPINODE taskNode
		Object lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask )
		Integer i	
		Dynamic extData	
		
		ret.ok = true
		
		if ret.ok
			status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, taskId) 
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Task Node' 
			else
				taskNode = status 
				extData = taskNode.pExtendedData
			end 
		end
		
		
		if ret.ok
			for i = 1 to Length(extData.reviewDocs)
				if extData.reviewDocs[i].Name == docName
					extData.reviewDocs[i].isReviewed = true
					extData.reviewDocs[i].reviewedBy = userID
					break
				end
			end
			
			taskNode.pExtendedData = extData 
			status = lltranstask.NodeUpdate(taskNode)
			ret = status 
		end
		
		return ret
	
	end
	
	public function setConsolidateMark (Integer taskId, String docName, Integer userID)
	
		Assoc ret
		Object admPrgCtx = $CMBASE.Utils.GetAdminPrgCtx()
		Dynamic status
		DAPINODE taskNode
		DAPINODE taskListNode
		List tasks
		Object lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask )
		Integer i, j	
		Dynamic extData	
		
		ret.ok = true
		
		if ret.ok
			status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, taskId) 
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Task Node' 
			else
				taskNode = status 
			end
		end
		
		if ret.ok
			status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, taskNode.pParentID) 
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Task List Node' 
			else
				taskListNode = status 
			end 
		end
		
		if ret.ok
			status = DAPI.ListSubNodes(taskListNode, '', '', '', false, 0)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Tasks from Task List Node' 
			else
				tasks = status 
			end 
		end		
		
		if ret.ok
			for i = 1 to Length(tasks)
				extData = tasks[i].pExtendedData
				if extData.RoleKey == 'R'
					for j = 1 to Length(extData.reviewDocs)
						if extData.reviewDocs[j].Name == docName
							extData.reviewDocs[j].isReviewed = true
							extData.reviewDocs[j].reviewedBy = userID
							break
						end	
					end
					tasks[i].pExtendedData = extData 
					status = lltranstask.NodeUpdate(tasks[i])
					if !status.ok
						ret = status
						break
					end
				end
			end
		end
		
		if ret.ok
			extData = taskNode.pExtendedData
			for i = 1 to Length(extData.reviewDocs)
				if extData.reviewDocs[i].Name == docName
					extData.reviewDocs[i].isConsolidated = true
					extData.reviewDocs[i].consolidatedBy =	userID
					break
				end
			end
			
			taskNode.pExtendedData = extData 
			status = lltranstask.NodeUpdate(taskNode)
			ret = status 
		end
		
		return ret
	
	end
	
	public function Assoc setApproveMark(Integer taskId, String docName, Integer userID)
	
		Assoc ret
		Object admPrgCtx = $CMBASE.Utils.GetAdminPrgCtx()
		Dynamic status
		DAPINODE taskNode, transmittalNode, originalNode, revisionDocument, masterDocument, revisionMasterDocument
		Object lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask )
		Object lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittal )
		Integer i	
		Dynamic extData	
		List transmittalDocuments
		String sqlStr
		Integer revisionObjId, revisionDocumentId
		DAPIVERSION masterDocumentVersion
		String uuid, fmpath 
		
		ret.ok = true
		
		if ret.ok
			status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, taskId) 
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Task Node' 
			else
				taskNode = status 
				extData = taskNode.pExtendedData
			end 
		end
		
		if ret.ok
			status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, extData.TransmittalID) 
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Transmittal Node' 
			else
				transmittalNode = status 
			end 		
		end
		
		if ret.ok 
			status = lltransmittal.GetDocuments(transmittalNode)
			if status.ok
				transmittalDocuments = status.Documents
			else
				ret = status
			end
		end
		
		if ret.ok
			for i = 1 to Length(transmittalDocuments)
				status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, transmittalDocuments[i].pOriginalID) 
				if IsError(status)
					ret.ok = false
					ret.errMsg = 'Could not get Document Original Node' 
					break
				else
					originalNode = status 
					if originalNode.pName == docName
						sqlStr = 'select * from DTree where OwnerID = :A1 and ParentID = :A2 and Major = :A3 and Minor = :A4'
						status = CAPI.Exec(admPrgCtx.fDbConnect.fConnection, sqlStr, originalNode.pID, -originalNode.pID, transmittalDocuments[i].pMajor, transmittalDocuments[i].pMinor)
						if (!IsError(status) && Length(status) == 1) 
							revisionObjId = status[1].DataID
							sqlStr = 'select * from DTreeCore where ParentID = :A1'
							status = CAPI.Exec(admPrgCtx.fDbConnect.fConnection, sqlStr, revisionObjId)
							if (IsError(status) || Length(status) == 0) 
								ret.ok = false
								ret.errMsg = Str.Format('SQL ERROR: Could not retrieve revision document [%1, :A1 = %2]', sqlStr, revisionObjId)
								break
							end							
							revisionDocumentId = status[1].DataID
						else
							ret.ok = false
							ret.errMsg = Str.Format('SQL ERROR: Could not retrieve revision name [%1, :A1 = %2, :A2 = %3, :A3 = %4, :A4 = %5]', sqlStr, originalNode.pID, -originalNode.pID, transmittalDocuments[i].pMajor, transmittalDocuments[i].pMinor)
							break
						end
						status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, revisionDocumentId) 
						if IsError(status)
							ret.ok = false
							ret.errMsg = 'Could not get Revision Documentd Node' 
							break
						end
						revisionDocument = status 
						status = DAPI.ListSubNodes(originalNode, 'Ordering = 0')
						if IsError(status)
							ret.ok = false
							ret.errMsg = 'Could not get Master document' 
							break
						end
						if Length(status) < 1
							ret.ok = false
							ret.errMsg = 'Could not get Master document' 
							break
						end
						masterDocument = status[1]
						status = DAPI.ListSubNodes(revisionDocument, 'Ordering = 0')
						if IsError(status)
							ret.ok = false
							ret.errMsg = 'Could not get revision Master document' 
							break
						end
						if Length(status) < 1
							ret.ok = false
							ret.errMsg = 'Could not get revision Master document' 
							break
						end
						revisionMasterDocument = status[1]
						status = DAPI.GetVersion(masterDocument, DAPI.VERSION_GET_CURRENT)
						if isError(status)
							ret.ok = false
							ret.errMsg = 'Could not get Master document version'
							break
						end
						masterDocumentVersion = status
						uuid = KPOEXCELUTILS::Root::Utils.newUUID()
						fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
						status = DAPI.FetchVersion(masterDocumentVersion, fmpath)
						if isError(status)
							ret.ok = false
							ret.errMsg = 'Could not download Master document version'
							break
						end
						
						List userEmails = {}
						Assoc user
						for user in extData.Discipline.llusers
							userEmails = {@userEmails, user.MailAddress}
						end
						
						status = .checkPDFSignatures(admPrgCtx, userEmails, fmpath)
						if !status.ok
							ret.ok = status.ok
							ret.errMsg = Str.Format("Check master document %1: %2.", masterDocument.pName, status.errMsg) 
							File.Delete(fmpath)
							return ret
						end
						
												
						status = $KPOTRANSMITTALEXTENSION.Utils.unmarkReleaseNode(admPrgCtx, revisionMasterDocument.pID)
						//status = DAPI.AddVersion(revisionMasterDocument, masterDocumentVersion, '', fmpath)	
						List fileNameParts = Str.Elements(revisionMasterDocument.pName, '.')
						String ext = fileNameParts[Length(fileNameParts)]
						fileNameParts = List.SetRemove(fileNameParts, ext) 
						//String Name = Str.Join(fileNameParts, '.')
						//status = $KPOTRANSMITTALEXTENSION.Utils.UploadFile(admPrgCtx, fmpath, Name, revisionDocument, ext)
						if !status.ok
							ret = status
							status = $KPOTRANSMITTALEXTENSION.Utils.markReleaseNode(admPrgCtx, revisionMasterDocument.pID)
							File.Delete(File.StringToFile(fmpath))
							break
						end
						File.Delete(File.StringToFile(fmpath))
						status = $KPOTRANSMITTALEXTENSION.Utils.markReleaseNode(admPrgCtx, revisionMasterDocument.pID)	
					end
				end 
			end			
		end
		
		if ret.ok
			for i = 1 to Length(extData.reviewDocs)
				if extData.reviewDocs[i].Name == docName
					extData.reviewDocs[i].isApproved = true 
					extData.reviewDocs[i].approvedBy = userID 
					break
				end
			end
			
			taskNode.pExtendedData = extData 
			status = lltranstask.NodeUpdate(taskNode)
			ret = status 
		end
		 
		return ret
	
	end
	
	public function Assoc createFolder (Object prgCtx, String folderName, Integer parentID)

		DAPISESSION dsession = prgCtx.DapiSess()
		DAPINODE parentFolder = DAPI.GetNodeByID( dSession, 0, parentID ) 
		
		Object LLNode = $LLIAPI.LLNodeSubsystem.GetItem ( $TypeFolder )
		Assoc retVal = $LLIAPI.NodeUtil.IsNameUnique( folderName, parentFolder )
		if ( retVal.OK ) 
	    	Dynamic storingFolder = LLNode.NodeAlloc( parentFolder, folderName ) 
	    	if ( storingFolder.OK ) 
	        	storingFolder = storingFolder.node 
	    	else 
	    		retVal.OK = False
	    		retVal.ErrMsg = storingFolder.errMsg
				return retVal 
			end 
			Assoc fileData
	     	fileData.comment = '' 
		    fileData.fileName = $WebDocUtils.GetName( folderName ) 
		    fileData.provider = 'EXTSHARED' 
	     	
	     	Dynamic nodeStatus = LLnode.NodeCreate( storingFolder, parentFolder, fileData ) 
			
			if ( !nodeStatus.OK ) 
		        retVal.OK = False 
		    else
		    	retVal.node = nodeStatus.node
	        end 
	    end
	    
		return retVal
		
	end
	
	public function Assoc findIncomingFolder (Object prgCtx, String folderName, String rootNickname)
		
		Assoc ret
		Dynamic status
		String sqlStr
		Integer contractorsFolderID
		DAPINODE contractorsFolder
		DAPINODE contractorFolder
		
		ret.ok = true
		
		if ret.ok
			sqlStr = 'select * from Nickname where Nickname = :A1'
			status = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr, rootNickname)
			if IsError(status) || Length(status) == 0
				ret.ok = false
				ret.errMsg = 'SQL Error: Could not get Contractors folder ID'
			else 
				contractorsFolderID = status[1].ID
			end
		end
		
		if ret.ok
			status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, contractorsFolderID)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Contractors folder'
			else
				contractorsFolder = status
			end
		end
		
		if ret.ok
			status = DAPI.ListSubNodes(contractorsFolder, Str.Format(" Name = '%1'", folderName)) 
			if IsError(status) || Length(status) == 0
				ret.ok = false
				ret.errMsg = 'Could not get Contractor folder for ''' + folderName + '''' 
			else 
				contractorFolder = status[1]
			end
		end
		
		if ret.ok
			status = DAPI.ListSubNodes(contractorFolder, Str.Format(" Name = '%1'", 'Incoming'))
			if IsError(status) || Length(status) == 0
				ret.ok = false
				ret.errMsg = 'Could not get Incoming folder'
			else 
				ret.incomingFolder = status[1]
			end
		end
		
		return ret
		
	end
	
	function void addTaskToUserTasksTab (Object prgCtx, Integer userId, Integer taskId, String tabName)
		
		Assoc tabs		
		Integer i
		Dynamic status
		Assoc newTab, newContent, tab
		Boolean isFound
		List tabKeys
		Dynamic tabKey
		String sqlStr
		Record r
		
		tabs = UAPI.PrefsGet(prgCtx.fUSession.fSession, userId, 'PersonalTaskTabs')	
		if IsUndefined(tabs)
			tabs = Assoc.CreateAssoc()
			newTab = Assoc.CreateAssoc()
			newTab.ButtonBar = false
			newTab.Contents = Assoc.CreateAssoc()
			newTab.Dft = true
			newTab.Label = 'All'
			newTab.Select = true
			newTab.System = true
			tabs.(1) = newTab
		end
		
		tabKeys = Assoc.Keys(tabs) 
		
		isFound = false
		for i = 1 to Length(tabKeys)
			if (tabs.(tabKeys[i]).Label == tabName)
				isFound = true
				tab = tabs.(tabKeys[i])
				tabKey = tabKeys[i]
				break
			end
		end
		
		if isFound 
			sqlStr = 'select DataID from DTreeCore where DataID in (' + Str.Join(Assoc.Keys(tab.Contents), ',') + ') and Status = -1'
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsNotError(status)
				for r in status
					Assoc.Delete(tab.Contents, r.DataID)
				end
			end
			tab.Contents.(taskId) = 1
			tabs.(tabKey) = tab
		else
			newTab = Assoc.CreateAssoc()
			newContent.(taskId) = 1
			newTab.ButtonBar = false
			newTab.Contents = newContent
			newTab.Dft = false
			newTab.Label = tabName
			newTab.Select = false
			newTab.System = false
			tabs.(Length(tabKeys) + 1) = newTab
		end
		 
		status = UAPI.PrefsPut(prgCtx.fUSession.fSession, userId, 'PersonalTaskTabs', tabs)
		
	end
	
	
	public function Assoc CheckAdditionalButtons(Object prgCtx, Object	lltasklist, Object	lltranstask, DAPINODE node) 
	
	RecArray tasks
	Record r
	String currentTaskRole
	Dynamic		status
	List focalPointTasksExtData
	Assoc taskExtData, retval
	Integer i, k, l
	List docs
	
	if isDefined(node)	
		currentTaskRole = node.pExtendedData.RoleKey	
		if currentTaskRole == 'F' 
			retval.showConsolidateButton = true
		elseif currentTaskRole == 'A'
			DAPINODE taskList = DAPI.GetNodeByID(prgCtx.fDSession.fSession, node.pParentID)
			if IsNotError(taskList)
				status = lltasklist.nodeListContents(taskList, 'DTree')
				if status.ok
					tasks = status.contents
					for r in tasks
						taskExtData = Str.StringToValue(r.ExtendedData)
						if taskExtData.RoleKey == 'F'
							focalPointTasksExtData = List.SetAdd(focalPointTasksExtData, taskExtData)
						end
					end
					if Length(focalPointTasksExtData) == 0
						retval.showConsolidateButton = true
					else
						for i = 1 to Length(node.pExtendedData.reviewDocs)
							for k = 1 to Length(focalPointTasksExtData)
								for l = 1 to Length(focalPointTasksExtData[k].reviewDocs) 
									if (focalPointTasksExtData[k].reviewDocs[l].Name == node.pExtendedData.reviewDocs[i].Name )
										docs = List.SetAdd(docs, focalPointTasksExtData[k].reviewDocs[l].Name)
									end
								end
							end 
						end
						if Length(docs) == Length(node.pExtendedData.reviewDocs)
							retval.hideRespondButton = true 
						else
							retval.showConsolidateButton = true
						end
					end
				end
			end
			retval.showStatusCodesButtons = true
		end
	else
		retval.showConsolidateButton = false
		retval.showStatusCodesButtons = false
	end

		return retval
	end
	
	public function Assoc CheckUserOnEDPMAdmin(Object prgCtx) 
	
	
	Assoc  retval
	retval.ok = false
	Dynamic user
	//get users in PED : EDPM Administrators group
	String sqlStr = "with groups as ( " +
								"select kf.ID from KUAF kf where kf.Name = 'PED : EDPM Administrators' " +
								"union all " +
								"select kc.ChildID from KUAFChildren kc " +
								"join KUAF kf on kf.ID = kc.ChildID and kf.Type = 1 " +
								"join groups gr on gr.ID = kc.ID ), " +
							"Data(id,name) as ( " +
								"select distinct kf.ID as id, ' ' + IsNull(kf.LastName,'') + ' ' + IsNull(kf.FirstName,'') + ' (' + IsNull(kf.Name,'') + ')' as text from KUAF kf " +    
								"join KUAFChildren kc on kf.ID = kc.ChildID " +
						"where kf.Type = 0 and kc.ID in (select ID from groups)) select * from Data  order by name asc"
		
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if res.ok
			for user in res.data
				if user.id == prgCtx.fUserID
					retval.ok = true
					break
				end
			end
		end
	
	
		return retval
	end
	
	public function Assoc GetCompletedDate (Object prgCtx, integer taskDataId) 
	
	
	Assoc  retval
	retval.ok = false
	
	String sqlStr = Str.Format("Select d.DateCompleted from DTree d where d.DataID = %1", taskDataId)
		
	Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if res.ok
			if  res.data[1].DateCompleted
				retval.ok = true
				retval.completeDate = res.data[1].DateCompleted
			end
		end
	
		return retval
	end
	
	public function Assoc GetEDPMUsersList(Object prgCtx) 
	
		Assoc	retval
		Dynamic	user
		retval.ok = false
		retval.err = ''
		retval.userslist = {}
	
		//get users in PED : EDPM Approvers and PED : EDPM Reviewers groups
		String sqlStr = "select U.ID from KUAF U " + \
						"inner join KUAFChildren GU on GU.ChildID = U.ID and GU.ID in (select G.ID from KUAF G where G.Name in ('PED : EDPM Approvers','PED : EDPM Reviewers') and G.Type = 1 ) " + \
						"where U.Deleted = 0 group by U.ID" 
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		if res.ok
			retval.ok = true
			for user in res.data
				retval.userslist = List.SetAdd( retval.userslist, user.id )
			end
		else
			retval.err = res.errMsg
		end

		return retval
	end
	
	public function Assoc CheckCompoundVers(Object prgCtx, Record row) 
	
	String 		sqlStr
	Dynamic		status
	Assoc 		retval
	Integer 	idRevInTask

	sqlStr =  Str.Format(
			"select d.DataID, d.SubType, ll.ValStr  from DTreeCore d "  + 
			 "join LLAttrData ll ON ll.ID= d.DataID where d.OwnerID = %1 "  + 
			 "and d.SubType = %2 and ll.ValStr = '%3' and d.Deleted = 0", row.DataID, row.SubType, row.DisplayVersion)
	
	status = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr)
		if Length(status)> 0
			idRevInTask = status[1].DataID
			sqlStr =  Str.Format(
				"select top 1 DataID from DTree where OwnerID = %1 and SubType = %2 order by ModifyDate DESC", row.DataID, row.SubType)
		
			status = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr)
			
			if Length(status)> 0
				if status[1].DataID != idRevInTask
					row.DataID = idRevInTask
				end
			end
			retval.ok = true
		else
			retval.ok = true
			retval.err = ''
		end
	
		return retval
	end
	
	function dynamic getSettings( Object prgCtx )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'edpm', 'settings' )
		return settings
	end
	
	
	public function Assoc CheckReturnedDoc (Object prgCtx, integer transID, integer docId) 
	
	
	Assoc  retval
	retval.ok = false
	
	
	String sqlStr = Str.Format("select * from KPO_EDPM_DCCReturnedDocuments dr where dr.transId = %1 and dr.docid = %2",
																										transID, docId)
		
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if res.ok && Length(res.data)>0 && res.data[1].isreturned == 1
			retval.ok = true
		end

		return retval
	end
	
	
	public function Assoc SendEmailToApprover (Object prgCtx
											 , Record request
											 , List recipiens
											 , DAPINODE transmittal
											 , List finedReturnDocs) 
	
	
	Assoc  retval
	retval.ok = true
	Assoc 			sessionSMTP, template, settings, transAuditRec, result
	CAPICONNECT		capiConn	= prgCtx.fDBConnect.fConnection
	String 			sender, subject, body
	Dynamic			status, docLink, nodeDoc, taskLink
	Assoc 			config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )

///ADD DCC MAILBOX TO RECEPIENTS ///
				
	status = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
	
	if ( isNotError( status ) && isDefined( status ) ) 
		settings = status
	else
		retval.ok = false
		retval.errMsg = 'Could not get settings from Administration Panel'
	end
	
	recipiens = List.SetAdd(recipiens, settings.DCCMailBox)
				
	//sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT)
	sessionSMTP = KERNEL::MailUtils.GetSMTPSession( prgCtx, 
													config.smtpServer, 
													config.smtpPort, 
													config.smtpssl, 
													config.smtpauth, 
													config.smtpUsername, 
													config.smtpPassword,
													config.smtpTimeout,
													config.SMTPHELOHostName )
	
	if( sessionSMTP.ok )
		//sender = config.DftMsgFromAddress
		sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
		status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'EDPMReturnDocs'")
		
		if IsNotError(status) && Length (status) > 0
			template = Assoc.FromRecord(status[1])
		else
			retval.ok = false
			retval.errMsg = 'Could not get Notification template'
		end	
		
		subject = Str.Replace(template.Subject, '%transmittal%', transmittal.pName)

		String docsHTML = \
			'<table style="border-collapse:collapse" border=0 cellspacing=0 cellpadding=0>' + Str.CRLF + \
			'<tr>' + Str.CRLF + \
			'<td style="font-weight:bold;border:solid black 1.0pt;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document No.</td>' + Str.CRLF + \
			'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Task Name</td>' + Str.CRLF + \
			'</tr>' + Str.CRLF
		
		for nodeDoc in finedReturnDocs

			/*docLink = Str.Format('<a href="%1/open/%2">%3</a><br/>', Str.Elements(request.HTTP_REFERER, '?')[1], nodeDoc.pID, nodeDoc.pName)
			taskLink = Str.Format('<a href="%1/open/%2">%3</a><br/>', Str.Elements(request.HTTP_REFERER, '?')[1], nodeDoc.taskID, nodeDoc.taskName)*/
			docLink = Str.Format('<a href="%1/open/%2">%3</a><br/>', config.URL, nodeDoc.pID, nodeDoc.pName)
			taskLink = Str.Format('<a href="%1/open/%2">%3</a><br/>', config.URL, nodeDoc.taskID, nodeDoc.taskName)
						
			docsHTML += \
				'<tr>' + Str.CRLF + \
				'<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + docLink + '</td>' + Str.CRLF + \
				'<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + taskLink + '</td>' + Str.CRLF + \
				'</tr>' + Str.CRLF							
		end								
			
		docsHTML += '</table>' 
		String transmittalUrl = transmittal.pName
		body = Str.Replace(Str.Replace(Str.Replace(template.Message, '%documents%', docsHTML), '%transmittal%', transmittalUrl), '%comment%', request.comment)
	end	
		
	if ( retval.ok )
		result = KERNEL::MailUtils.SendMail(
			prgCtx,
			sessionSMTP.mailSession,\
			recipiens,\
			sender,\
			subject,\
			body,\
			undefined,\
			'text/html',\ 
			undefined,\
			undefined,\
			undefined,\
			undefined )

		transAuditRec = assoc{ \
			"NodeID" : transmittal.pID, \
			"NodeName" : transmittal.pName, \
			"Discipline": 'Returned', \
			"To" : recipiens,//( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
			"From" : sender, \
			"Performer" : prgCtx.fUSession.fUserName, \
			"Status": "successfully sent" \
		}
		string errMsg
		transAuditRec.Status = "successfully sent"
		if (!result.ok)
			errMsg = result.errmsg
			transAuditRec.Status = errMsg
		end
		$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
	end
	
	
		return retval
	end
	
	
	public function Assoc getTransmittalDocuments( DAPINODE transmittal ) 
	
		Assoc		retval
		Dynamic		status
		
		retval.ok = false
		
		status = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType ).GetDocuments( transmittal )
		if ( status.OK )
			retval.ok = true
			retval.documents = status.documents
		end	
	
		return retval
	end
	
	public function Assoc CreateExtTrans (Object	prgCtx
										, DAPINODE	VDR
										, List		Documents)
		
		Assoc		ret = Assoc.CreateAssoc()
					ret.OK = true
					ret.errMsg = ""
		Assoc		params
		DAPISESSION	dSession = prgCtx.Dsession().fSession
		Assoc		createInfo = Assoc.CreateAssoc()
		DAPINODE	RTVNODE, RTVheaderForm, VDRheaderForm, ParentNode
		Dynamic		status, doc, key, dbRes, template, rec
		Object		llnode1
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		Assoc 		VDRScheme, RTVScheme, updateinfo
		String		query
		Object		dbConnect = prgCtx.fDBConnect
		Object		dapiCtx = prgCtx.DSession()
		String		nameSupplier = ""
		Record		transListData
		
		createInfo.newName = "AutoRTV For " + VDR.pName
		
		llnode1 = $LLIAPI.LLNodeSubsystem.GetItem( VDR.pSubType )
		
		if !(settings.RTVListID)
			ret.OK 		= false
			ret.errMsg 	= "External list is not specified in settings"
			return ret
		end
		
		ParentNode = DAPI.GetNodeByID(dSession, Str.StringToInteger(settings.RTVListID))
		
		query = "Select * from DTree d where d.Name = '%1' and d.ParentID = %2 and d.Deleted = 0"
		query = Str.Format(query, createInfo.newName, ParentNode.pID)
		dbRes = CAPI.Exec(dbConnect.fConnection, query)
		
		if Length(dbRes)== 0
			
			Assoc	newNode = llnode1.NodeAlloc( ParentNode, createInfo.newName )
			status = llnode1.NodeCreate(newNode.Node, ParentNode, createInfo, false, undefined)
			
			if !(status.ok )
				ret.OK 		= false
				ret.errMsg 	= "Failed to create RTV draft"
				return ret
			end
			
			RTVNODE = status.node
			Object	WebNode = $WebNode.WebNodes.GetItem( RTVNODE.pSubType )
			
	//Get Header of RTV
			status = WebNode.LLNode().GetHeaderForm( RTVNODE )
			
			if !(status.ok )
				ret.OK 		= false
				ret.errMsg 	= "Error receiving header data RTV"
				return ret
			end
			
			RTVheaderForm = status.form
			
			
			status = $FormAPI.FormTemplatePkg.GetTemplateFieldInfo( RTVheaderForm )
			
			if !(status.ok )
				ret.OK 		= false
				ret.errMsg 	= "Error receiving field schema RTV"
				return ret
			end
			
			RTVScheme = status.Schema
			
	//GEt header of VDR
			status = WebNode.LLNode().GetHeaderForm( VDR )
			//status = $LLIAPI.LLNodeSubsystem.GetItem( VDR.pSubtype ).GetHeaderForm( VDR )
			
			if !(status.ok )
				ret.OK 		= false
				ret.errMsg 	= "Error receiving header data VDR"
				return ret
			end
			
			VDRheaderForm = status.form
			
			status = $FormAPI.FormTemplatePkg.GetTemplateFieldInfo( VDRheaderForm )
			
			if !(status.ok )
				ret.OK 		= false
				ret.errMsg 	= "Error receiving field schema VDR"
				return ret
			end
			
			VDRScheme = status.Schema
			
	//to-do future: table with attr mapping
			
			for key in Assoc.keys(RTVScheme.dataAssoc.Values[1])
				if (key != 13)
					if (key == 9)
						RTVScheme.dataAssoc.Values[1].(key).Values[1] = Date.Now()
					elseif (key == 10)
						RTVScheme.dataAssoc.Values[1].(key).Values[1] = "IFI"
					elseif (key == 11)
						RTVScheme.dataAssoc.Values[1].(key).Values[1] = "Issued for Information"
					else
						RTVScheme.dataAssoc.Values[1].(key).Values[1] = VDRScheme.DataAssoc.Values[1].(key).Values[1]
						if (key == 3)
							nameSupplier = VDRScheme.DataAssoc.Values[1].(key).Values[1]
						end
					end
					
				end
				
			end
			
			updateinfo.HeaderFormData = RTVScheme
			status = llnode1.NodeUpdate(RTVNODE, updateinfo)
			
			if !(status.ok )
				ret.OK		= false
				ret.errMsg	= "Error updating header data"
				return ret
			end
			
			
			status = .AddDocsToTrans(prgCtx, Documents, RTVNODE)
			if !(status.ok )
					ret.OK 		= false
					ret.errMsg 	= status.errMsg
					return ret
			end	
			
			
			/*for doc in Documents
				
				params.dapiCtx 		= prgCtx.fDSession
				params.docNode		= doc
				params.dataID		= doc.pID
				params.versionNum	= doc.pVERSIONNUM
				params.major		= doc.pMAJOR
				params.minor		= doc.pMINOR
				params.Node			= RTVNODE
				params.checkRequired= false
				params.formData		= Assoc.CreateAssoc()  
				
				status = $TRANSMITTAL.Utils.AddDocument (params)
				
				if !(status.ok )
					ret.OK 		= false
					ret.errMsg 	= "Failed to adding a document's to RTV"
					return ret
				end	
			end
			*/
			// get recipients from dictionary
			// const
			String	nameTableRecipients = "KPO_EDPM_SupplierContacts",
					nameTableSupplier = "KPO_EDPM_SupplierNames",
					nameAttrSupplier = "Attr_Description",
					nameAttrContact = "Attr_Contact",
					queryContacts
			
			queryContacts = "select %1 from %2 where %3 = (select top 1 Attr_RecordID from %4 where %3 = '%5') and showInAttr = 1 and showInSearch = 1"
			queryContacts = Str.Format( queryContacts, nameAttrContact, nameTableRecipients, nameAttrSupplier, nameTableSupplier, nameSupplier)
			dbRes = CAPI.Exec(dbConnect.fConnection, queryContacts)
			
			// fill recipients in RTV
			if Length(dbRes) > 0
				
				Dynamic		formRecipTemplate, contactInfo, recipRes
				Integer		primary = 1, keyRecipEmail = 3
				
				status = $LLIAPI.LLNodeSubsystem.GetItem( ParentNode.pSubType ).GetMetadata( ParentNode )
				
				if status.OK
					
					transListData = status.metadata
					
					status = DAPI.GetNodeByID( dapiCtx.fSession, transListData.recip_template_id )
					
					if ( IsNotError( status ) )
						
						formRecipTemplate = status
						status = $FormAPI.FormTemplatePkg.GetTemplateFieldInfo( formRecipTemplate )
						
						if ( IsNotError( status ) )
						
							for rec in dbRes
								params = Assoc.CreateAssoc()
								params.ackType = undefined
								params.configID = undefined
								params.dataID = rec.(nameAttrContact)
								params.deliveryMethod = 10
								params.node = RTVNODE
								params.primary = primary
								params.role = 'I'
								params.formData = Assoc.CreateAssoc()
								params.formData.LL_TemplateVersion = formRecipTemplate.pVersionNum
								params.formData.DataAssoc = $Kernel.DataTools.DeepCopy( status.Schema.ValueTemplate )
								contactInfo = $Recipients.Utils.GetContact( prgCtx, rec.(nameAttrContact) )
								
								if contactInfo.ok
									params.formData.DataAssoc.Values[1].(keyRecipEmail).Values[1] = contactInfo.contact.email
									recipRes = $Transmittal.Utils.AddRecipient( dapiCtx, params )
									if recipRes.ok
										primary = 0
									end
								end
							end
						
						end
						
					end
					
				end
			end
			
		end
		
		return ret
	end
	
	public function Assoc AddDocsToTrans (Object	prgCtx
										, List		DocsDAPI
										, DAPINODE	transNode)
		
				
		Assoc		ret = Assoc.CreateAssoc()
					ret.OK = true
					ret.errMsg = ""
		Assoc		params
		Dynamic		status, doc
		String		docsName
		
			for doc in DocsDAPI
				
				params.dapiCtx 		= prgCtx.fDSession
				params.docNode		= doc
				params.dataID		= doc.pID
				params.versionNum	= doc.pVERSIONNUM
				params.major		= doc.pMAJOR
				params.minor		= doc.pMINOR
				params.Node			= transNode
				params.checkRequired= false
				params.formData		= Assoc.CreateAssoc()  
				
				status = $TRANSMITTAL.Utils.AddDocument (params)
				docsName += doc.pNAME + "; "
				if !(status.ok )
					ret.OK 		= false
					ret.errMsg 	= "Failed to adding a document's to RTV"
					return ret
				end	
			end	
			docsName = docsName[:length(docsName)-2]
			ret.docsName = docsName
		return ret
	end
	
	
	public function Assoc CreateVDRTrans (Object	prgCtx
										, List		Documents
										, List		DocsDAPI)
		
										
										
		Assoc		ret = Assoc.CreateAssoc()
					ret.OK = true
					ret.errMsg = ""
		Assoc		params, VDRScheme, find, updateinfo
		DAPISESSION	dSession = prgCtx.Dsession().fSession
		Assoc		createInfo = Assoc.CreateAssoc()
		DAPINODE	VDRNODE, ParentNode, VDRheaderForm
		Dynamic		status,  dbRes , rec, schemeRow, dataRow
		Object		llnode
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		String		query
		Object		dbConnect = prgCtx.fDBConnect
		Object		dapiCtx = prgCtx.DSession()
		Record		transListData
		String		docsName
		
		createInfo.newName = "AutoVDR For " + Documents[1].transmittal
		llnode = $LLIAPI.LLNodeSubsystem.GetItem( 31401 )
		
		ParentNode = DAPI.GetNodeByID(dSession, Str.StringToInteger(settings.VDRListID))
		
		query = "Select * from DTree d where d.Name = '%1' and d.ParentID = %2 and d.Deleted = 0"
		query = Str.Format(query, createInfo.newName, ParentNode.pID)
		dbRes = CAPI.Exec(dbConnect.fConnection, query)
		
		if Length(dbRes)== 0
			
			Assoc	newNode = llnode.NodeAlloc( ParentNode, createInfo.newName )
			status = llnode.NodeCreate(newNode.Node, ParentNode, createInfo, false, undefined)
			
			if !(status.ok )
				ret.OK 		= false
				ret.errMsg 	= "Failed to create VDR draft"
				return ret
			end
			
			VDRNODE = status.node
			Object	WebNode = $WebNode.WebNodes.GetItem( VDRNODE.pSubType )
			
		//Get Header of new VDR
			status = WebNode.LLNode().GetHeaderForm( VDRNODE )
			
			if !(status.ok )
				ret.OK 		= false
				ret.errMsg 	= "Error receiving header data RTV"
				return ret
			end
			
			VDRheaderForm = status.form
			
			
			status = $FormAPI.FormTemplatePkg.GetTemplateFieldInfo( VDRheaderForm )
			
			if !(status.ok )
				ret.OK 		= false
				ret.errMsg 	= "Error receiving field schema RTV"
				return ret
			end
			
			VDRScheme = status.Schema
			
			for schemeRow in VDRScheme.Content.RootSet.Children
				for dataRow in VDRScheme.dataAssoc.Values[1]
					if schemeRow.ID == dataRow.ID
					  switch schemeRow.DisplayName
					  	case "DDM"
					  		find = KPODOCEXTENSION::Utils::BulkUtils.getDDMFile(prgCtx, Documents[1].ProjectName)
					  		if (find.ok)
					  			VDRScheme.dataAssoc.Values[1].(schemeRow.ID).Values[1] = find.DDMID		
					  		end
					  	end
					  	case "From"
					  		VDRScheme.dataAssoc.Values[1].(schemeRow.ID).Values[1] = Documents[1].Contractor		
					  	end
					  	case "PO"
					  		VDRScheme.dataAssoc.Values[1].(schemeRow.ID).Values[1] = Documents[1].ContractNumber
					  	end
					  	case "Project Name"
					  		VDRScheme.dataAssoc.Values[1].(schemeRow.ID).Values[1] = Documents[1].ProjectName		
					  	end
					  	case "Issue Date"
					  		VDRScheme.dataAssoc.Values[1].(schemeRow.ID).Values[1] = Date.Now()
					  	end
					  	case "Issue Reason"
					  		VDRScheme.dataAssoc.Values[1].(schemeRow.ID).Values[1] = "IFRC"
					  	end
				  		case "Issue Reason Description"
					  		VDRScheme.dataAssoc.Values[1].(schemeRow.ID).Values[1] = "Issued for Review and Commenting"
					  	end
					  end	
					end
				end
			end
			//insert data
	
			updateinfo.HeaderFormData = VDRScheme
			status = llnode.NodeUpdate(VDRNODE, updateinfo)
			
			if !(status.ok )
				ret.OK		= false
				ret.errMsg	= "Error updating header data"
				return ret
			end
	
			status = .AddDocsToTrans(prgCtx, DocsDAPI, VDRNODE)
			if !(status.ok )
					ret.OK 		= false
					ret.errMsg 	= status.errMsg
					return ret
			end	
			docsName = status.docsName
			// fill DDM distribution
			String	queryContacts
			
			queryContacts = "select * from recip_contacts rc where rc.firstname = 'DDM' and rc.lastname = 'Distribution'"
			dbRes = CAPI.Exec(dbConnect.fConnection, queryContacts)

		
			if Length(dbRes) > 0
				
				Dynamic		formRecipTemplate, recipRes
				Integer		primary = 1, keyRecipEmail = 2
				
				status = $LLIAPI.LLNodeSubsystem.GetItem( ParentNode.pSubType ).GetMetadata( ParentNode )
				
				if status.OK
					
					transListData = status.metadata
					
					status = DAPI.GetNodeByID( dapiCtx.fSession, transListData.recip_template_id )
					
					if ( IsNotError( status ) )
						
						formRecipTemplate = status
						status = $FormAPI.FormTemplatePkg.GetTemplateFieldInfo( formRecipTemplate )
						
						if ( IsNotError( status ) )
						
							for rec in dbRes
								params = Assoc.CreateAssoc()
								params.ackType = undefined
								params.configID = undefined
								params.dataID = rec.dataid
								params.deliveryMethod = 0
								params.node = VDRNODE
								params.primary = primary
								params.role = 'D'
								params.formData = Assoc.CreateAssoc()
								params.formData.LL_TemplateVersion = formRecipTemplate.pVersionNum
								params.formData.DataAssoc = $Kernel.DataTools.DeepCopy( status.Schema.ValueTemplate )
								params.formData.DataAssoc.Values[1].(keyRecipEmail).Values[1] = docsName
								
								recipRes = $Transmittal.Utils.AddRecipient( dapiCtx, params )
								if recipRes.ok
									primary = 0
								end
							end
						
						end
						
					end
					
				end
			end
			
		
		else
				ret.OK		= false
				ret.errMsg	= dbRes[1].Name + " Already exist in ECM"
				return ret
		end
		
		ret.VDRNODE = VDRNODE
		
		return ret
	end
	
	function void _testCreateRTV()
		
		DAPINODE		transmittal
		Object			prgCtxAdm	 = $sscommon.Utils.GetAdminPrgCtx()
		Object			lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem($TypeTransmittal)
		List			OrigDocsAss
		Dynamic			result, status
		Assoc			createRes
		Integer			i
		
		Integer			transmittalID = 11597952
		
		transmittal = DAPI.GetNodeByID(prgCtxAdm.fDSession.fSession, transmittalID)
		
		result = lltransmittal.GetDocuments(transmittal)
		for i = 1 to Length(result.Documents)
			status = DAPI.GetNodeByID(prgCtxAdm.fDSession.fSession, result.Documents[i].pOriginalID)
			OrigDocsAss = List.SetAdd(OrigDocsAss, status)
		end
		
		createRes = $KPOTRANSMITTALEXTENSION.Utils.CreateExtTrans(
										prgCtxAdm
										, transmittal
										, OrigDocsAss)
		echo(11)
	end
	
	public function Assoc bravaLicCheck( Object prgCtx, Integer userID)
		
		Assoc		rtnVal
		Dynamic		res
		String		supportEmail = "ecmsupport@kpo.kz"
		Boolean		isBravaUser = false
		String		licName = 'REDACT-CAD'
		Dynamic		allLic = $Brava.CBRegistryLicense.GetItems()
		Dynamic		lic, rec, emailresult
		
		Assoc		config = $LLAgent.Utils.ConfigLoad( prgCtx.fDBConnect.fConnection, 100 )
		String		sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
		Assoc		sessionSMTP = KERNEL::MailUtils.GetSMTPSession( prgCtx, 
																	config.smtpServer, 
																	config.smtpPort, 
																	config.smtpssl, 
																	config.smtpauth, 
																	config.smtpUsername, 
																	config.smtpPassword,
																	config.smtpTimeout,
																	config.SMTPHELOHostName )
		
		rtnVal.ok = true
		rtnVal.errMsg = ''
		
		for rec in allLic
			
			if (rec.fName == licName)
				lic = rec
				break
			end
			
		end
		
		if isUndefined(lic)
			
			rtnVal.ok = false
			rtnVal.errMsg = 'Cannot find "View/Print/Annotate/Publish/Redact - All Formats" brava licenses item'
			$KPOTRANSMITTALEXTENSION.Log(rtnVal.errMsg)
			emailresult = KERNEL::MailUtils.SendMail( prgCtx, sessionSMTP.mailSession, {supportEmail}, sender, "Brava licenses reassignment issue", rtnVal.errMsg, undefined,	"text/html" )
			return rtnVal
		end
		
		//check if user has license
		isBravaUser = lic.IsMember( userID )
		
		if !( isBravaUser )
			
			//checking free licenses
			Integer		seatsAvailable
			seatsAvailable = lic.GetSeatsAvailable()
		
			//if there are free licenses
			if seatsAvailable > 0
				//add license for user
				
				res = lic.AddUser(userID)
				
				if !(res)
					
					rtnVal.ok = false
					rtnVal.errMsg = 'Cannot add brava license for user ID: ' + Str.ValueToString( userID )
					$KPOTRANSMITTALEXTENSION.Log(rtnVal.errMsg)
					emailresult = KERNEL::MailUtils.SendMail( prgCtx, sessionSMTP.mailSession, {supportEmail}, sender, "Brava licenses reassignment issue", rtnVal.errMsg, undefined,	"text/html" )
					return rtnVal
				else
					$KPOTRANSMITTALEXTENSION.Log( 'Added free brava license for user ID: ' + Str.ValueToString( userID ) )
				end
			
			//if there are no free licenses
			else
				//get user without active tasks and the latest using brava
				String		strSQL
				Dynamic		resSQL
				CAPICONNECT	con = prgCtx.fDbConnect.fConnection
				
				strSQL = "select BH.UserID, BH.LastDate from KPO_BravaExt_UseHistory BH " + \
						"where BH.NoDeleted <> 1 and BH.UserID not in " + \
						"(select distinct AuR.UserID " + \
						"from KPO_EDPM_Transmittal_Audit Aud " + \
						"inner join DTreeCore DT on DT.DataID = Aud.TaskID and DT.Deleted = 0 and DT.SubType = 31402 and DT.Status in (0,1,2) " + \
						"left join KPO_EDPM_Transmittal_Audit_Recipients AuR on Aud.ID = AuR.AuditID " + \
						"where Aud.isActual=1 and Aud.TaskID <> 0 and Aud.TaskID is not Null and AuR.UserID is not null) " + \
						"order by BH.LastDate asc"
				
				resSQL = CAPI.Exec(con,strSQL)
				
				if !( isError(resSQL) ) && ( Length( resSQL ) > 0 )
					
					CAPI.StartTransaction( con )
					
					//remove license for old user
					res = lic.RemoveUser( resSQL[1].UserID )
					
					if !(res) //removing failed
						
						CAPI.EndTransaction( con, CAPI.rollback )
						
						rtnVal.ok = false
						rtnVal.errMsg = 'Cannot remove brava license for user ID: ' + Str.ValueToString( resSQL[1].UserID )
						$KPOTRANSMITTALEXTENSION.Log(rtnVal.errMsg)
						emailresult = KERNEL::MailUtils.SendMail( prgCtx, sessionSMTP.mailSession, {supportEmail}, sender, "Brava licenses reassignment issue", rtnVal.errMsg, undefined,	"text/html" )
						return rtnVal
					else	
						$KPOTRANSMITTALEXTENSION.Log( 'Removed brava license for user ID: ' + Str.ValueToString( resSQL[1].UserID ) )
					end
					
					//add license for new user
					res = lic.AddUser(userID)
					
					if !(res) //adding failed
						
						CAPI.EndTransaction( con, CAPI.rollback )
						
						rtnVal.ok = false
						rtnVal.errMsg = 'Cannot add brava license for user ID: ' + Str.ValueToString( userID )
						$KPOTRANSMITTALEXTENSION.Log(rtnVal.errMsg)
						emailresult = KERNEL::MailUtils.SendMail( prgCtx, sessionSMTP.mailSession, {supportEmail}, sender, "Brava licenses reassignment issue", rtnVal.errMsg, undefined,	"text/html" )
						return rtnVal
					else
						$KPOTRANSMITTALEXTENSION.Log( 'Added brava license from other user for user ID: ' + Str.ValueToString( userID ) )
					end
					
					//successful reassignment
					CAPI.EndTransaction( con, CAPI.COMMIT )
				else
					//if there are no users without active tasks
					
					$KPOTRANSMITTALEXTENSION.Log( 'Cannot find removable brava license for user ID: ' + Str.ValueToString( userID ) )
					emailresult = KERNEL::MailUtils.SendMail( prgCtx, sessionSMTP.mailSession, {supportEmail}, sender, "Brava licenses reassignment issue", ( 'Cannot find removable brava license for user ID: ' + Str.ValueToString( userID ) ), undefined,	"text/html" )
				end
			end
		
		end
		
		return rtnVal
		
	end
	
	
	function void _testBravaCheck()
		
		Integer		userID = 2767312
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		
		Dynamic		rtnVal = .bravaLicCheck( prgCtx, userID )
		
		echo(rtnVal)
		
	end
	
	function void _testCopyCategory()
		
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Integer		revID = 10229735, compID = 10229731
		DAPINODE	rev = DAPI.GetNodeByID( prgCtx.fDSession.fSession, revID )
		DAPINODE	comp = DAPI.GetNodeByID( prgCtx.fDSession.fSession, compID )
		Object		llNodeComp = $LLIApi.LLNodeSubsystem.GetItem( comp.pSubtype )
		Object		llNodeRev = $LLIApi.LLNodeSubsystem.GetItem( rev.pSubtype )
		Object		attrDataComp = $LLIApi.AttrData.New( prgCtx, comp.pID, comp.pVersionNum )
		Object		attrDataRev = $LLIApi.AttrData.New( prgCtx, rev.pID, rev.pVersionNum )
		Dynamic		resComp = attrDataComp.DBGet()
		Dynamic		resRev = attrDataRev.DBGet()
		
		attrDataRev.fDefinitions = attrDataComp.fDefinitions
		attrDataRev.fData = $KPODICTIONARIES.MultyUtils.copyAttrData(prgCtx, attrDataComp.fData, attrDataComp.fDefinitions).data
		attrDataRev.DBPut()
		
		Dynamic		res 
		
		/*res = DAPI.CopyCategory( comp, rev )
		echo(res)
		DAPI.CopyNodeUserAttrs( comp, rev )	
		
		if IsNotError( res )
			res = DAPI.UpdateNode( rev, false )
		end
		echo(res)*/
		
	end
	
	function Assoc getEmpReportData(Object prgCtx, Assoc filters = Undefined)
		
		Assoc		rtnVal = Assoc{"ok":true, "errMsg":""}
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		RecArray	data
		String		strSQL
		Dynamic		resSQL, row
		
		strSQL = "select T.DataID as TaskID " + \
		", T.Name as TaskName " + \
		", T.CreateDate as TaskCreateDate " + \
		", T.DateAssigned as TaskDateAssigned " + \
		", T.DateDue as TaskDateDue " + \
		", T.DateStarted as TaskDateStarted " + \
		", T.DateCompleted as TaskDateCompleted " + \
		", T.Status as TaskStatus " + \
		", case when T.Status=-2 then 'Cancelled' " + \
			"when T.Status=-1 then 'Completed' " + \
			"when T.Status=0 then 'Pending' " + \
			"when T.Status=1 then 'In Process' " + \
			"when T.Status=2 then 'Issue' " + \
			"when T.Status=3 then 'On Hold' " + \
		"else 'Undefined' end as TaskStatusText " + \
		", T.ExtendedData as TaskExtendedData " + \
		", A.AssignedTo as TaskPerformerID " + \
		", (ISNULL(U.LastName,'') + ' ' + ISNULL(U.FirstName,'')) as TaskPerformerFullName " + \
		", U.Name as TaskPerformerLogin " + \
		", case when (select count(T1.DataID) from DTreeCore T1 where T1.ParentID=-TL.DataID) = (select count(T2.DataID) from DTreeCore T2 where T2.ParentID=-TL.DataID and T2.Status < 0) " + \
		"then 'Completed' else 'In Progress' end as TaskListStatus " + \
		", TL.DataID as TaskListID " + \
		", TL.Name as TaskListName " + \
		", VDR.DataID as VDRID " + \
		", VDR.Name as VDRName " + \
		', case when T.DateCompleted is not null then DATEDIFF("D",T.CreateDate,T.DateCompleted) ' + \
		'when (select count(T3.DataID) from DTreeCore T3 where T3.ParentID=-TL.DataID) = (select count(T4.DataID) from DTreeCore T4 where T4.ParentID=-TL.DataID and T4.Status < 0) ' + \
		'then DATEDIFF("D",T.CreateDate,(select max(T5.DateCompleted) from DTreeCore T5 where T5.ParentID=-TL.DataID and T5.Status < 0 and T5.DateCompleted is not null)) ' + \
		'else DATEDIFF("D",T.CreateDate,GETDATE()) end as TaskDuration ' + \
		",FORMAT(T.CreateDate, 'd', 'en-gb') as TaskStartDate " + \
		",FORMAT(T.DateCompleted, 'd', 'en-gb') as TaskEndDate " + \
		"from DTreeCore T " + \
		"left join Assignees A on A.DataID = T.DataID " + \
		"left join KUAF U on U.ID = A.AssignedTo " + \
		"inner join DTreeCore TL on TL.DataID = -T.ParentID and TL.Deleted = 0 " + \
		"inner join DTreeCore VDR on VDR.DataID = TL.ParentID and VDR.Deleted = 0 " + \
		"where T.Deleted=0 and T.SubType = 31402 and T.CreateDate > '2023-12-31' " + \
		"order by TL.Name"
		
		if isDefined(filters)
			//add conditions
		end
		
		resSQL = CAPI.Exec(con,strSQL)
				
		if !( isError(resSQL) )
			
			Assoc		extData
			Assoc		transData = Assoc.CreateAssoc()
			List		colList = RecArray.FieldNames(resSQL)
			Dynamic		transHeaderData, doc
			Record		rec
			
			data = RecArray.Create(colList)
			RecArray.AddField(data,{"Discipline","ProjectName","RoleCode","DocName"})
			
			for row in resSQL
				
				if !(isFeature(transData,row.VDRID))
					transHeaderData = $KPOTRANSMITTALEXTENSION.TransUpdateUtils.GetTransmittalHeaderData(prgCtx,row.VDRID)
					transData.(row.VDRID) = Assoc.CreateAssoc()
					if transHeaderData.ok
						transData.(row.VDRID) = transHeaderData
					end
				end
				
				if (Type(Str.StringToValue(row.TaskExtendedData)) == Assoc.AssocType) && isFeature(Str.StringToValue(row.TaskExtendedData),"reviewDocs")
					//fill task data
					extData = Str.StringToValue(row.TaskExtendedData)
					for doc in extData.reviewDocs
						
						rec = RecArray.CreateRecord(RecArray.FieldNames(data),RecArray.GetRecord( row ))
						if isFeature(doc,"Name")
							rec.DocName = doc.Name
						end
						
						if isFeature(extData,"Discipline") && isDefined(extData.Discipline) && isFeature(extData.Discipline,"Discipline")
							rec.Discipline = extData.Discipline.Discipline
						end
						
						if isFeature(extData,"RoleKey")
							rec.RoleCode = extData.RoleKey
						end
						
						if isDefined(transData.(row.VDRID)) && isFeature(transData.(row.VDRID),"transHeaderData") && isDefined(transData.(row.VDRID).transHeaderData) && isFeature(transData.(row.VDRID).transHeaderData,"ProjectNameAtt")
							rec.ProjectName = transData.(row.VDRID).transHeaderData.ProjectNameAtt
						end
						
						RecArray.AddRecord(data,RecArray.GetRecord(rec))
					end
					
					
				end
				
			end
			
		else
			rtnVal.ok = false
			rtnVal.errMsg = "Error getting SQL data"
		end
		
		if rtnVal.ok
			rtnVal.data = data
		end
		
		return rtnVal
		
	end
	
	function void _testGetEmpReportData()
		
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		
		Assoc		result
		
		result = .getEmpReportData(prgCtx)
		
		echo(result)
		
	end
	
end
