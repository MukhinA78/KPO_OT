package KPODOCEXTENSION::LLRequestHandler

public object importDocumentPackages inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
	override boolean fEnabled = true
	override dynamic fHTMLFile = "importDocumentPackages.html"
	override dynamic fPrototype = {
		{'action', StringType, 'Action', true}, 
		{'nexturl', StringType, 'NextUrl', true}, 
		{'packageId', IntegerType, 'packageId', true}
	}

	assoc fPageData
	override function dynamic Execute(dynamic ctxIn, dynamic ctxOut, record request)
		
		object prgCtx = .PrgSession()
		dynamic action = request.action
		
		.fPageData = Assoc.CreateAssoc()
		.fPageData.sourceType = request.sourceType
		.fPageData.packageFolderId = request.packageFolderId
		
		if action == 'checkPackage'
			.checkPackage(prgCtx,request)
		elseif action == 'processPackage'
			.processPackage(prgCtx,request)
		elseif action == 'reserveDocument'
			.reserveDocuments(prgCtx,request)
		elseif action == 'rejectPackage'
			.rejectPackage(prgCtx,request)
		else
			/*
			string query
			assoc status
			dynamic packageNodeId = undefined
			if .fPageData.sourceType=='external'
				status=$Nickname.NicknameUtils.FindNode(prgCtx,"EXTRANET_FOLDER")
				if(!status.ok)
					.fError=status.errMsg
					return undefined
				end
				DAPINODE node=status.node
				
				.fPageData.pkgFolders=.ListSubNodes(prgCtx,node)
				if(!isError(.fPageData.packageFolderId)&&.fPageData.packageFolderId!='-1')
					packageNodeId=.fPageData.packageFolderId
				end
				query='select dt.DataID,dt.Name,dt.CreateDate,k.Name login,k.FirstName,k.LastName,'+\
					' q.status,q.start_date,q.end_date '+\
					' from DTreeCore dt '+\
					' inner join kuaf k on k.id=dt.CreatedBy'+\
					' left join NCOC_BULKPKGS_QUEUE q on q.package_id=dt.dataid'+\
					" where parentId=(select dataid from DTreeCore dt1 where dt1.parentId=:P and dt1.Name='Incoming') and dt.deleted=0"+
					" order by dt.name"
			else
				status=$Nickname.NicknameUtils.FindNode(prgCtx,"LOCAL_UPLOAD_PKG_FOLDER")
				if(!status.ok)
					.fError=status.errMsg
					return undefined
				end
				DAPINODE node=status.node
				.fPageData.pkgFolders=.ListSubNodes(prgCtx,node)
				if(!isError(.fPageData.packageFolderId)&&.fPageData.packageFolderId!='-1')
					packageNodeId=.fPageData.packageFolderId
				end
				query='select dt.DataID,dt.Name,dt.CreateDate,k.Name login,k.FirstName,k.LastName, '+\
					' q.status,q.start_date,q.end_date '+\
					' from DTreeCore dt '+\
					' inner join kuaf k on k.id=dt.CreatedBy'+\
					' left join NCOC_BULKPKGS_QUEUE q on q.package_id=dt.dataid'+\
					" where parentId=(select dataid from DTreeCore dt1 where dt1.parentId=:P and dt1.Name='Packages') and dt.deleted=0"+
					" order by dt.Name"
			end
			if isDefined(packageNodeId)
				dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query, packageNodeId)
				if(isError(dbr))
					dynamic d = prgCtx.fDBConnect.checkError(dbr)
					.fError = d.ErrMsg
					return undefined
				end
				.fPageData.packages = dbr
			end */
		end

		return undefined
	end
	
	function void rejectPackage(Object prgCtx, Record request)
		
		assoc status
		integer packageId = request.packageId
		string sourceType = request.sourceType
		DAPINODE n = DAPI.getNodeById(prgCtx.DSession().fSession, packageId)
		if(isError(n))
			status = prgCtx.DSession().checkError()
			.fPagedata.ErrMsg = status.ErrMsg
			.fPagedata.ok = false
			return
		end
		if(sourceType == 'external')
			if(prgCtx.DSession().StartTrans())	
				status = KPODOCEXTENSION::Utils::BulkUtils.processBulkuploadPackage(prgCtx, packageId, true)
				if(!status.ok)
					.fPagedata.ErrMsg = Str.format("Error processing package. Error: %1", status.ErrMsg)
					.fPagedata.ok = false
					prgCtx.DSession().EndTrans(false)
					return
				end
				status= .movePackageTo(prgCtx, n, 'Rejected', status)
				if(!status.ok)
					.fPagedata.ErrMsg = Str.format("Could not move pacckage to processed. Error: %1", status.ErrMsg)
					.fPagedata.ok = false
					prgCtx.DSession().EndTrans(false)
					return
				end
				prgCtx.DSession().EndTrans(true)
			else
				status = Assoc.CreateAssoc()
				status.ok = false
				status.errMsg = "Could not start transaction."
			end
			.fPageData.regResult = status
			.fPageData.regResult.pkgNode = n
		else
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(n.pSubtype)
			status = llnode.NodeDelete(n)
			if(!status.ok)
				.fPagedata.ErrMsg = status.ErrMsg
				.fPagedata.ok = false
				return
			end
		end
		.fPageData.ok = true
		return
	end
	
	private function movePackageTo(Object prgCtx, DAPINODE pkgNode, String folderName, Assoc pkgStatus)
		
		//dynamic status
		assoc res
		list attrNames = pkgStatus.attrs
		list recStatus = pkgStatus.processStatus
		string uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		string fmpath =  $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\" + uuid
		file f = File.Open(fmpath, File.WriteMode)
		if(isError(f))
			dynamic d = f
			res.ok = false
			res.errMsg = Error.ErrorToString(d)
			return res
		end
		file.Write(f, Str.Catenate(attrNames, ",") + 'STATUS')
		attrNames = {@attrNames,'status'}
		dynamic row
		dynamic attrName
		for row in recStatus
			string s = ''
			for attrName in attrNames
				if str.lower(attrName) != 'status'
					s += str.format('%1,', row.(attrName))
				else
					if(row.(attrName).ok)
						s += 'ok,'
					else
						s += Str.format("%1,", row.(attrName).errMsg)
					end
				end
			end
			file.Write(f, s)
		end
		file.close(f)
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem($TypeDocument)
		if IsNotError(llNode) and IsDefined(llNode)
			res = llNode.NodeAlloc(pkgNode, Str.format("status %1.txt", Date.DateToString(Date.now(), '%Y-%m-%d %H-%M-%S')))
			if res.ok
				res = llNode.NodeCreate(res.node, pkgNode)
				if(!res.ok)
					return res
				end
				DAPIVERSION vers = DAPI.AllocVersion(prgCtx.DSession().fSession)
				dynamic status = DAPI.AddVersion(res.node, vers, '', fmpath)
				if IsError(status)
				
				end
			end
		end
		file.delete(fmpath)
		string query
		query = "select d.DataID from DTreeCore d "+\
				" where ParentID = ( "+\
				" select dtp1.ParentID "+\
				" from DTree dt "+\
				" inner join DTreeCore dtp1 on dtp1.DataID = dt.ParentID "+\
				" where dt.DataID = :p) and lower(Name) = :p"
		dynamic dbr
		dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query, pkgNode.pId, Str.lower(folderName))
		if(isError(dbr))
			return prgCtx.fDBConnect.checkError()
		end
		if(length(dbr)==0)
			res.ok = true
			return res
		end
		llNode = $LLIAPI.LLNodeSubsystem.GetItem(pkgNode.pSubtype)
		DAPINODE dstNode = DAPI.getNodeByID(prgCtx.DSession().fSession,dbr[1].DataID)
		if(isError(dstNode))
			return prgCtx.DSession().checkError(dstNode)
		end
		
		string newPkgName = Str.format("%1 %2", pkgNode.pName, Date.DateToString(Date.Now(), '%d-%b-%Y %H-%M'))
		res = llnode.NodeMove(pkgNode, dstNode, newPkgName)
		return res
	end
	
	function reserveDocuments(Object prgCtx,Record request)
		
		assoc res
		string filePath = request.reserveDocFile
		res = KPODOCEXTENSION::Utils::DocUtils.reserveDocNumbersByCsv(prgCtx, filePath)
		if(!res.ok)
			.fError=res.errMsg
			return res
		end
		.fPageData=Assoc.CreateAssoc()
		.fPageData.ok = true
		.fPageData.regResult = res
		return res
	end
	
	function Assoc checkPackage(Object prgCtx, Record request)
		
		//dynamic status
		//boolean ok = true
		//string sourceType = request.sourceType
		
		assoc res
		integer packageId = request.packageId
		
		.fPageData = Assoc.CreateAssoc()
		
		string query = 'select * from EDPM_BULKPKGS_QUEUE where PACKAGE_ID = :p'
		dynamic dbr = Capi.exec(prgCtx.fDbconnect.fconnection, query, packageId)
		
		if isError(dbr)
			.fPageData.status = 'ERROR'
			.fPageData.errMsg = Error.ErrorToString(dbr)		
			.fPageData.ok = false
			return res
		elseif length(dbr) == 0 || (dbr[1].status != 'ERROR' && dbr[1].status != 'PROCESSED')
			
			res = KPODOCEXTENSION::Utils::BulkUtils.processBulkuploadPackage(prgCtx, packageId, true)
			if(!res.ok)
				.fPageData.errMsg = res.errMsg
				.fPageData.ok = false
				return res
			end
			if length(dbr) == 0
				.fPageData.status = 'NOT_IN_QUEUE'
				.fPageData.bulkData = Assoc.CreateAssoc()
			else
				res.pkgNode = DAPI.getNodeByID(prgCtx.DapiSess(), packageId)
				.fPageData.status = dbr[1].status
				.fPageData.bulkData = dbr[1]
			end
		elseif dbr[1].status == 'ERROR' || dbr[1].status == 'PROCESSED'
			.fPageData.status = dbr[1].status
			.fPageData.bulkData = dbr[1]
			res = Str.StringToValue(dbr[1].error_Details)
			if isUndefined(res)
				res = Assoc.CreateAssoc()
				res.errorCount = 0
			end
			res.pkgNode = DAPI.getNodeByID(prgCtx.DapiSess(), packageId)
			if(isUnDefined(res.errMsg))
				.fPageData.errMsg = undefined
			else
				.fPageData.errMsg = res.errMsg
			end
			.fPageData.ok = true 
		end
		.fPageData.regResult = res
		.fPageData.ok = true
		return res
	end
	
	public function processPackage(Object prgCtx, Record request)
		
		//dynamic status
		//boolean ok = true
		//string sourceType = request.sourceType
		
		assoc res
		integer packageId = request.packageId
		integer documentCount = Str.StringToInteger(request.documentCount)
		integer setCount = Str.StringToInteger(request.setCount)
		if prgCtx.DSession().StartTrans()
			
			//res = KPODOCEXTENSION::Utils::BulkUtils.processBulkuploadPackage(prgCtx, packageId, false)
			//res = KPODOCEXTENSION::Utils::BulkUtils.addPackageToQueue(prgCtx, packageId, documentCount, setCount)
			
			res = KPODOCEXTENSION::Utils::BulkUtils.addPackageToQueue(prgCtx, packageId, documentCount, setCount)
			if(!res.ok)
				.fPageData.errMsg = res.errMsg
				.fPageData.ok = false
				prgCtx.DSession().EndTrans(false)
				return res
			end
			/*
			if res.ErrorCount > 0
				.fArgs.action = 'checkPackage'
				prgCtx.DSession().EndTrans(false)
			else
				.fPageData.regResult = Assoc.CreateAssoc()
				res.pkgNode = DAPI.getNodeByID(prgCtx.DapiSess(), packageId)
				prgCtx.DSession().EndTrans(true)
			end */
			
			res.pkgNode = DAPI.getNodeByID(prgCtx.DapiSess(), packageId)
			prgCtx.DSession().EndTrans(true)
		else
			res = Assoc.CreateAssoc()
			res.ok = false
			res.errMsg = "Could not start transaction."
		end
		
		.fPageData.regResult = res
		.fPageData.ok = true
		return res
	end
	
	override function SubclassExecuteComponents()
		
		assoc guiComponents = .fGUIComponents
		object pageManager = .GetPageManager()
			
		string img = .Img()
		
		//string webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		//string BestBetsPrefix = .Module().HTMLPrefix()
										
		guiComponents.Search.SetIsEnabled( false )
		
		guiComponents.Title.SetPictogram( img + 'icon_admin.gif' )
		guiComponents.Title.SetPictogramAlt( [KPODOCEXTENSION.Processing_document_packages] )
		guiComponents.Title.SetTitle1([KPODOCEXTENSION.Processing_document_packages])
		guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
		
		guiComponents.Title.SetUserNameDisplay( TRUE )
		
		guiComponents.Title.fChicklet = 1
		
		/*
		pageManager.SetTitleString([NCOCCONFIGURATION.Uploading_folder_structure])
		pageManager.SetContentHTMLFile( BestBetsPrefix, .fHTMLFile )
		pageManager.SetOnLoadScript( "onLoadFunction();" ) */
		
		object  livelink = guiComponents.livelink
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { livelink } )
	end
	
	function Dynamic listSubNodes(Object prgCtx,DAPINODE node)
		string query = 'select DataID pID, Name pName from DTree where ParentID = :p order by Name'
		dynamic dbr = CAPI.exec(prgCtx.fDBConnect.fConnection, query, node.pId)
		return dbr
	end
	
end
