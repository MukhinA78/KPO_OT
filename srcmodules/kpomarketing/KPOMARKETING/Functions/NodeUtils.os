package KPOMARKETING::Functions

public Object NodeUtils inherits KPOMARKETING::KPOMarketingRoot
	
	public String ExtendedData_InitiatedWorkflows_Name = 'InitiatedWorkflows'
	
	function assoc GetNodeBytes( dapinode node )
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
	
	/*
	 Return all node from folder, that find into attachments workflow by folder name 
	*/
	function Assoc GetNodesByAttachFolderName( \
		Object prgCtx, \
		WAPIWORK work, \
		Dynamic workID,
		String folderName )
		
		Assoc retVal
		retVal.OK = TRUE
		retval.errMsg = ''
		Assoc res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
		
		if ( !res.ok )
			return res
		end
		
		Integer folderID
		RecArray	workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		Object		pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
		Dynamic		pkgWF
		Integer		attachID = Undefined
		
		for pkgWF in workData
			if ( { pkgWF.TYPE, pkgWF.SUBTYPE } == { pkgType.fType, pkgType.fSubType } )
				attachID = pkgWF.UserData
				break
			end
		end
		
		if ( IsDefined( attachID ) )
			
			DAPINODE	node = DAPI.GetNodeByID( PrgCtx.DSession().fSession, DAPI.BY_DATAID, attachID )
			Assoc		attachments
			Dynamic		attachment
			
			attachments = pkgType.GetAllWorkflowAttachments( prgCtx, node )
			
			if ( folderName == 'Attachments' )
				
				List	childAttNodes = DAPI.ListSubNodes( node )
				return .OK( childAttNodes )
			else
				
				for attachment in attachments
					
					if ( attachment.pSUBTYPE == $TypeFolder && attachment.pNAME == folderName )
						
						folderID = attachment.pID
					end
				end
				
				if ( IsDefined( folderID ) )
					
					Dynamic	folderNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, folderID )
					
					if( IsDefined( folderNode ) )
						
						List	childNodes = DAPI.ListSubNodes( folderNode )
						return .OK( childNodes )
					end
				end
			end
		end
		
		return retVal
	end	
	
	function Assoc GetNodeByNickname(Object prgCtx, string nickName)
		
		Dynamic res
		DAPINODE node
		String query
		RecArray data
		
		query = "select ID from Nickname nn where nn.Nickname = :A1"
		
		res = CAPI.Exec(prgCtx.fDBConnect.fConnection, query, nickName)
		if IsError(res) || Length(res) == 0
			return .ERR( Str.Format("Can't found node by nockName = 1%", nickName))
		end
		data = res
		
		//get node
		res = DAPI.GetNodeByID(prgCtx.fDSession.fSession, data[1].ID)
		if !IsError(res)
			node = res
		else
			return .ERR('Could not get Location node')
		end
		
		return .OK(node)
	end
	
	function Assoc CreateBusinessWorkspace(Object prgCtx, DAPINODE bwTemplate, DAPINODE parentNode, \
										Frame attrData, Assoc attrValues = Assoc{}, \
										string pName = undefined)
		
		Assoc rtnVal
		rtnVal.ok = True
		rtnVal.errMsg = ''
		Dynamic res
		DAPINODE bwNode
		Integer wkspType, bwClassID
		List classids
		Object LLNode = $LLIAPI.LLNodeSubsystem.GetItem(848)
		Assoc opts, createInfoSingle, document1CreateAssoc
		Object workspacetype
		Dynamic names, item
		
		// Get workspace type
		res = $OTSAPXECM.BusinessWkspLinks.GetRefTypeByNode(prgCtx, bwTemplate.pID)
		if !res.ok
			return res
		end
		wkspType = res.link.ID_REFERENCE_TYPE
		
		// Get workspace classification
		res = $Doctemplates.Util.GetClassificationNodesByNodeId(prgCtx, bwTemplate.pID, true)
		if !res.ok or Length(res.classids) == 0
			rtnVal.ok = false
			rtnVal.errMsg = Str.Format( "%1 Failed to get classification", res.errMsg )
			return rtnVal
		end
		
		for item in res.data
			classids = List.SetAdd(classids, item.pID)
		end
		bwClassID = classids[1]
		
		// Get workspace alloc
		LLNode = $LLIAPI.LLNodeSubsystem.GetItem(848)
		opts = Assoc{'InheritNode': parentNode}
		
		res = LLNode.NodeAlloc(parentNode, Str.String( prgCtx.Globals.CSUtil._GenerateGUID(prgCtx)), opts )
		if !res.ok
			return res
		end
		bwNode = res.node
		
		if(IsDefined(pName))
			bwNode.pName = pName 
		end
		
		// Generate workspace create info
		createInfoSingle = Assoc.CreateAssoc()
		document1CreateAssoc = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._SubclassGetDocument1CreateAssoc(
			prgCtx,
			parentNode,
			bwTemplate,
			bwClassID,
			bwNode.pName
		)
		createInfoSingle.request = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._NewRequestAssoc(
			prgCtx,
			parentNode,
			bwTemplate,
			bwClassID,
			bwNode.pName,
			""
			)
		createInfoSingle.request.document1Create = document1CreateAssoc
		createInfoSingle.request.class_ID_List = Str.Format('%1', classids)
		createInfoSingle.request.IS_EARLY_SCENARIO = 'true'
		createInfoSingle.request.reference_type = Str.ValueToString(wkspType)
		
		res = $KPOMARKETING.NodeAttrUtils.SetAttributes(prgCtx, attrData, attrValues)
		if(!res.ok)
			return res
		end
		
		rtnVal.NotSetAttrValues = res.value.NotSetAttrValues
		
		createInfoSingle.request.categoryFrame = attrData
		createInfoSingle.AttrDataObj = attrData
		createInfoSingle.InheritNode = parentNode
		createInfoSingle.templateNode = bwTemplate
		createInfoSingle.template = bwTemplate.pID
		
		createInfoSingle.request = Assoc.ToRecord(createInfoSingle.request)
		
		// Create business workspace
		res = llnode.NodeCreate(bwNode, parentNode, createInfoSingle)
		if !res.ok
			return res
		end
		
		//Rename business workspace
		res = $LLIApi.LanguagePkg.GetMetadataLanguagesEnabled( prgCtx )
		if res.ok
			names = Assoc.CreateAssoc()
			for item in res.metadataLanguages
				names.(item.LanguageCode) = bwNode.pName
			end
		else
			names = bwNode.pName
		end
		
		res = llnode.NodeRename(bwNode, names)
		if !res.ok
			res.NotSetAttrValues = rtnVal.NotSetAttrValues
			return res
		end
		
		// Copy template contents
		workspacetype = $OTSAPWKSP.WorkspaceTypes.GetItem(bwTemplate.pSubType)
		res = workspacetype.CopyTemplateContents(prgCtx, bwNode, parentNode, bwTemplate, createInfoSingle)
		if !res.ok
			res.NotSetAttrValues = rtnVal.NotSetAttrValues
			return res
		end
		
		rtnVal.ok = true
		rtnVal.bwNodeId = bwNode.pID
		return rtnVal
	end
	
	function Assoc UpdateNode(Object prgCtx, \
							  DAPINODE node, \
							  Assoc attrValues, \
							  String pName = undefined)
		
		Assoc res, rtnVal
		Object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSUBTYPE)
		
		Dynamic checkVal = llnode.NodeCategoriesGet( node )
		if(!checkVal.ok)
			return checkVal
		end
		
		Dynamic attrData = checkVal.attrData
		
		if(!IsDefined(attrData))
			return .ERR("Could not get category frame.")
		end
		
		res = $KPOMARKETING.NodeAttrUtils.SetAttributes(prgCtx, attrData, attrValues)
		if(!res.ok)
			return res
		end
		
		rtnVal.NotSetAttrValues = res.value.NotSetAttrValues
		
		res = llnode.NodeCategoriesUpdate( node, attrData )
		if(!res.ok)
			return res
		end
		
		return .OK(rtnVal)
	end
	
	function void _TestCheckInitiateFromItem()
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .CheckActiveWfByInitiateItem(prgCtx, 7479973)
		
		if(!res.ok)
			echo('Complete CheckInitiateFromItem fail.')
		end
		echo( str.Format( 'Complete CheckInitiateFromItem successfully: .', res.value.hasActiveWorks ? "Has workflow" : "No workflow" ))
	end
	
	function Assoc CheckActiveWfByInitiateItem(Object prgCtx, Dynamic node)
		
		Object dSession = prgCtx.DSession()
		Assoc res, retVal
		Integer indx
		Integer status
		
		retVal.hasActiveWorks = FALSE
		retVal.activeWorks = {}
		
		if (Type(node) == IntegerType)
			node = DAPI.GetNodeByID(dSession.fSession, node)
			if IsError(node)
				return .ERR(Str.Format([KPOMARKETING.CantGetNode], node))
			end
		end
		
		res = .GetInitiatedWorkflows(prgCtx, node)
		if (!res.ok)
			return res
		end
		
		RecArray works = res.value
		if ( IsUndefined(works) || (Length(works) == 0) )
			return .OK(retVal)
		end
		
		List worksStatus = RecArray.ColumnToList(works, "Status")
		Object workConst = $WFMAIN.WFConst
		List activeStatuses = {\
				workConst.kWFStatusOK, \
				workConst.kWFStatusLate, \
				workConst.kWFStatusSubWorkLate, \
				workConst.kWFStatusMilestoneLate, \
				workConst.kWFStatusStepLate, \
				workConst.kWFStatusSuspended}
		
		List activeWorks = {}
		for status in activeStatuses
			indx = (status in worksStatus)
			if (indx > 0)
				activeWorks = {@activeWorks, works[indx]}
			end
		end
		
		if(Length(activeWorks) > 0)
			retVal.activeWorks = activeWorks
			retVal.hasActiveWorks = true
			return .OK(retVal)
		end
		
		return .OK(retVal)
	end
	
	public function Assoc GetInitiatedWorkflows(\
		Object prgCtx, \
		DAPINODE node)
			
		Assoc res
		
		Dynamic extData = node.pExtendedData
		if (IsDefined(extData) && Type(extData) <> Assoc.AssocType)
			  return .OK()
		end
		
		if (!IsFeature(extData, .ExtendedData_InitiatedWorkflows_Name))
			  return .OK()
		end
		
		if (Type(extData.(.ExtendedData_InitiatedWorkflows_Name)) <> ListType)
			  return .OK()
		end
		
		Object wapiCtx = prgCtx.WSession()
		RecArray works = RecArray.Create({\
			"WorkID", \
			"SubWorkID", \
			"Title", \
			"Status", \
			"StatusStr", \
			"InitDate"} )
		
		Assoc elm
		for elm in extData.(.ExtendedData_InitiatedWorkflows_Name)
			  res = $WFINITIATEFROMITEM.Utils.GetWFInfo(prgCtx, elm.WorkID, elm.SubWorkID)
			  
			  continueif (!res.ok)
			  continueif IsUndefined(res.wfInfo)
			  
			  Integer status = $WFMAIN.WAPIPkg.GetStatus(wapiCtx, res.wfInfo)
			  String statusStr = $WFMAIN.WAPIPkg.XlateStatus(status)[2]
			  
			  RecArray.AddRecord(works, {\
					elm.WorkID, \
					elm.SubWorkID, \
					res.wfInfo.SubWork_Title, \
					status, \
					statusStr, \
					elm.InitiationTime})
		end
		
		return .OK(works)
	end
	
	function Assoc GetNodeChildsByFolderName(\
			Object   prgCtx, \
			String   folderName, \
			DAPINODE node )
		
		DAPINODE childNode
		List childNodes = DAPI.ListSubNodes(node)
		
		if( !IsDefined(childNodes) || Length(childNodes) == 0)
			return .OK({})
		end
		
		for childNode in childNodes
		
			if ( childNode.pSUBTYPE == $TypeFolder && childNode.pName == folderName)
				List attachNodes = DAPI.ListSubNodes(childNode)
				
				if( IsDefined(attachNodes) && Length(attachNodes) > 0)
					return .OK(attachNodes)
				end
			end
		end
		
		return .OK({})
	end
	
	function GetCategoryAttributes( DAPINODE node )
		
		Object dataNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
		Assoc result, res, attrItem, categories = dataNode.NodeCategoriesGet( node )
		
		if isUndefined( categories ) or isError ( categories )
			return .ERR("Cant get node category: " + Str.String(categories))
		end
		
		List catAttributes = {}
		res = $KPOMARKETING.AttrUtils.GetCategoryAttributes(categories, undefined)
		if (res.ok)
			catAttributes = res.value
		else
			return res
		end
		
		for attrItem in catAttributes
			Assoc current = Assoc.CreateFromPairs(attrItem.Key, attrItem.Value)
			Assoc.Merge(result, current)
		end
		
		return .OK(result)
	end
	
	function void _TestGetCategoryAttributes()
		
		DAPINODE node
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		DAPINODE resNode = DAPI.GetNodeByID(prgCtx.fDSession.fSession, 7946109)
		if !IsError(resNode)
			node = resNode
		else
			return
		end
		
		Assoc res = .GetCategoryAttributes(node)
		if(!res.ok)
			echo('Test GetCategoryAttributes fail')
			return
		end		
		echo('Test GetCategoryAttributes success')
	end
		
		public function Assoc GetClassificationSettings(Object prgCtx)
		
		Dynamic settings
		Assoc classSettings
		
		Assoc res = $LLIAPI.MemcachedUtil.GetValue(prgCtx, $KPOMARKETING.CacheNamespaceName, $KPOMARKETING.ClassificationList_AttrName)
		if(!res.ok)
			return res
		end
		
		if( IsDefined(res.value))
			settings = res.value
		else
			settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, $KPOMARKETING.CacheNamespaceName, $KPOMARKETING.ClassificationList_AttrName )
			if IsUndefined( settings ) or IsError( settings )
				return .ERR('Could not get Classification settings')
			end
			
			$LLIAPI.MemcachedUtil.AddValue(prgCtx, $KPOMARKETING.CacheNamespaceName, $KPOMARKETING.ClassificationList_AttrName, settings, 120)
		end
		
		classSettings = Str.StringToValue( settings )
		return .OK(classSettings)
	end
	
	public function Assoc HasMarketingClassification(Object prgCtx, Assoc nodeClassification)
		
		Assoc classSettings
		Assoc res = .GetClassificationSettings(prgCtx)
		if(!res.ok)
			return res
		end
		classSettings = res.value
		
		Boolean find = FALSE
		Dynamic item
		for item in nodeClassification.classifications
			if ( item.pID in classSettings.classifications )
				find = TRUE
				break
			end
		end
		
		if !( find )
			return .ERR('Classification does not match the settings')
		end
		
		return .OK()
	end
end