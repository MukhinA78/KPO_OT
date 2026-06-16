package KPOMARKETING::Functions

public Object MemoToFinUtils inherits KPOMARKETING::KPOMarketingRoot
	
	String _CompoundSourceFolderName = "Memo"
	Integer _DepartmentId = 69
	
	String MemoRefType = "MARKETING_DOCUMENT"
	
	function Assoc addXRef( Object prgCtx, Integer objID, Integer refID )
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT		LLConnect = dbConnect.fConnection
		String			refType = .MemoRefType
		
		sqlStatement = "SELECT * FROM RM_DocXRef WHERE DataID =:A1 AND DocXRefTyp=:A2 AND XDataID=:A3"
		dbResults = CAPI.Exec( LLConnect, sqlStatement, objID, refType, refID )
		
		if ( !IsError( dbResults ) && Length( dbResults ) > 0 )
			.LOG( [RecMan_Label.CrossReferenceAlreadyExist] + str.Format("DataID =%1 AND XDataID=%2", objID, refID) )
			return .OK()
		end	
		
		Assoc ret, xRefInfo
		xRefInfo.Node = objID
		xRefInfo.xNode = refID
		xRefInfo.DocXRefTyp = refType
		ret = $RecMan.RIMSUtils.CreateXReference( prgCtx, xRefInfo )
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, objID )
		DAPINODE refnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, refID )
		if( isDefined( node ) && isNotError( node ) )
			DAPI.TouchNode( node )
		end
		if( isDefined( refnode ) && isNotError( refnode ) )
			DAPI.TouchNode( refnode )
		end
		
		return ret
	end
	
	function Assoc CreateMemoCompound(  Object prgCtx, \
										WAPIWORK	work, \
										Integer		workID, \
										Integer		subWorkID, \
										Integer		taskID, \
										Dynamic 	priority )
		Assoc		res
		DAPINODE	childNode, attachNode, invoiceContent
		Object		dapiCtx	= prgCtx.DSession()
		Object		wapiCtx = prgCtx.WSession()
		Dynamic		taskInfo = wapiCtx.LoadTaskStatus( WorkID, SubWorkID, TaskID )
		if IsError(taskInfo)
			return Assoc{"ok":false, "errMsg":Str.String(taskInfo)}
		end
		
		Dynamic depId = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.MemoFinDepartmentId_AttrName )
		if ( IsDefined(depId) && depId != "" )
			._DepartmentId = depId
		end
		
		Dynamic sourceFolderName = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.MemoFinSourceFolderName_AttrName )
		if ( IsDefined(sourceFolderName) && sourceFolderName != "" )
			._CompoundSourceFolderName = sourceFolderName
		end
		
		Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
		Dynamic bwNode = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, -mainDocID )
		
		if isUndefined( bwNode ) or isError ( bwNode )
			return .ERR( Str.Format([KPOMARKETING.CantGetNode], mainDocID))
		end
		
		//Get invoiceContent
		List childNodes = DAPI.ListSubNodes(bwNode)
		
		if( IsDefined(childNodes) && Length(childNodes) > 0)
			for childNode in childNodes
				if ( childNode.pSUBTYPE == $TypeFolder && childNode.pName == ._CompoundSourceFolderName)
					List attachNodes = DAPI.ListSubNodes(childNode)
					if( IsDefined(attachNodes) && Length(attachNodes) > 0)
						for attachNode in attachNodes
							if $KPOMARKETING.FileUtils.GetFileExt(attachNode.pName) == 'pdf'
								invoiceContent = attachNode
								break
							end
							
						end	
						
						if( IsDefined(invoiceContent))
							break
						end
					end
				end
			end
		end
		
		if(!IsDefined(invoiceContent))
			return $KPOMARKETING.ERR( str.Format("Invoice content not found (business workspace = '%1')", bwNode.pNAme ))
		end
		
		Dynamic fcApprovalSettings = $KPOFIN.Utils.getFCApprovalSettings( prgCtx )
		Assoc finSettings = $KPOFIN.Utils.getSettings( prgCtx )
		
		res = $KPOFIN.Utils.getDepartmentFolder( prgCtx, 
												 ._DepartmentId, \
												 finSettings, \ 
												 finSettings.invDepartmentsParentID )
		if(!res.ok)
			return res
		end
		DAPINODE departmentFolder = res.node
		res = ._getParentCompoundMemorandum(prgCtx, departmentFolder, fcApprovalSettings)
		if(!res.ok)
			return res
		end
		
		DAPINODE parentNode = res.value	
		if(!IsDefined(parentNode))
			return .ERR( Str.Format( "Can't get folder for create compound (business workspace = '%1')", bwNode.pNAme ))
		end
		//Create compound
		res = .CreateNodeCompound(prgCtx, parentNode, bwNode.pName, fcApprovalSettings)
		if(!res.ok)
			return res
		end
		DAPINODE compoundNode = res.value
		
		dapinode newInvoiceNode = DAPI.CopyNode(invoiceContent, compoundNode)
		if(IsError(newInvoiceNode))
			return .ERR("Can't copy node id = '%1'", invoiceContent.pId)
		end
		
		// change docs ordering in compound, new MRR last
		res = $KPOFIN.Utils.reorganizeNode(prgCtx, compoundNode, newInvoiceNode, false)
		if( !res.ok )
			return res
		end
		
		.addXRef(prgCtx, compoundNode.pId, (-bwNode.pId))
		
		res = $DOCTEMPLATES.Util.GetClassificationNodesByNodeId( prgCtx, -(bwNode.pId), true )
		if( !res.ok )
			return res
		end
		
		List classIds = {}
		if( IsDefined(res.classids) && Length(res.classids) > 0)
			classIds = {@res.classids, @classIds}
		end
		
		//Apply Finance and Marketing Classifications to Invoice
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newInvoiceNode.pID, \
							{@classIds, \
							finSettings.FinanceInvoicesClassificationID, \
							finSettings.FinanceCompoundInvoicesClassificationID }, { 199, 196 } )
		if( !res.ok )
			return res
		end
		
		//Apply Marketing Classifications to compounds
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, compoundNode.pID, {@classIds}, { 199, 196 } )
		if( !res.ok )
			return res
		end
		
		res = ._SetInvoiceCategoryAndAttrsForAttachment( prgCtx, newInvoiceNode, finSettings, priority,  fcApprovalSettings )
		if( !res.ok )
			return res
		end
		
		return $KPOMARKETING.OK() 
	end
	
	function Assoc _SetNodeCategoryAndAttrs( Object prgCtx, \
			DAPINODE node, \
			Assoc finSettings, \
			Boolean isInvoice, 
			Dynamic priority \
		)
		
		Assoc res = .getNodeCaregories( prgCtx, node )
		if( !res.ok )
			return res
		end
		
		Dynamic itemAttrData = res.AttrData
		integer financeInvoicesCategoryID = finSettings.FinanceInvoicesCategoryID 
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, finSettings.IsInvoiceAttributeID, isInvoice )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, finSettings.DepartamentPerformerAttributeID, prgCtx.fUserID )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, finSettings.DepartmentCodeAttributeID, ._DepartmentId )
		
		String priorityVal = Web.Unescape( priority )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, finSettings.PriorityAttributeID, priorityVal )
		
		Object llNode = $LLIAPI.LLNodeSubSystem.getItem( node.pSubType )
		res = llNode.NodeCategoriesUpdate( node, itemAttrData )
		if !res.OK
			Assoc rtnVal
			rtnVal.ok = false
			rtnVal.errMsg = "Cant update categories for node " + node.pName + ": " + Str.String(res.errMsg)
			return rtnVal
		end
		
		return .OK()
	end
	
	function Assoc _SetInvoiceCategoryAndAttrsForAttachment(Object prgCtx, \
			DAPINODE node, \
			Assoc settings, \
			Dynamic priority, \
			Assoc fcApproveSettings
	)
		
		Assoc res = .getNodeCaregories( prgCtx, node )
		if( !res.ok )
			return .ERR( res.errMsg )
		end
		
		Dynamic itemAttrData = res.AttrData
			
		// add memo category
		integer memoTemplateID = fcApproveSettings.MemoTemplateID
		
		if( !isDefined( fcApproveSettings ) )
			return .ERR( "Settings no performed." )
		end
		
		DAPINODE memoTemplate = DAPI.GetNodeById(
			prgCtx.DapiSess(),\
			DAPI.BY_DATAID,\
			memoTemplateID )
		if( !isDefined( memoTemplate ) || isError( memoTemplate ) )
			return .ERR( "Settings for 'Template memorandum' no performed. " )
		end
		Object llNode = $LLIApi.LLNodeSubsystem.GetItem( memoTemplate.pSubType )
		Assoc nodeData = llnode.NodeCategoriesGet( memoTemplate )
		itemAttrData.fData = nodeData.attrData.fData
		itemAttrData.fDefinitions = nodeData.attrData.fDefinitions 
		
		DAPINODE parentCNode = DAPI.GetNodeById(
			prgCtx.DapiSess(),\
			DAPI.BY_DATAID,\
			node.pParentID )
		if( !isDefined( parentCNode ) || isError( parentCNode ) )
			return .ERR( "Can't get compaund node. " )
		end
		llNode = $LLIApi.LLNodeSubsystem.GetItem( parentCNode.pSubType )
		nodeData = llnode.NodeCategoriesGet( parentCNode )
		nodeData.attrData.fData = itemAttrData.fData
		nodeData.attrData.fDefinitions = itemAttrData.fDefinitions
		llNode.NodeCategoriesUpdate( parentCNode, nodeData.attrData )
		Integer financeInvoicesCategoryID = settings.FinanceInvoicesCategoryID
		
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.IsInvoiceAttributeID, true )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.DepartamentPerformerAttributeID, prgCtx.fUserID )
		String priorityVal = Web.Unescape( priority )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.PriorityAttributeID, priorityVal )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.DepartmentCodeAttributeID, ._DepartmentId )
		
		llNode = $LLIAPI.LLNodeSubSystem.getItem( node.pSubType )
		res = llNode.NodeCategoriesUpdate( node, itemAttrData )
		if( !res.ok )
			return .ERR( "Cant update categories for node " + node.pName + ": " + Str.String( res.errMsg ) )
		end
		
		return .OK()
	end
	
	function Assoc getNodeCaregories( Object prgCtx, DAPINODE node )
		
		String status
		
		if isUndefined( node ) or isError ( node )
			status = "Cant get node: " + Str.String(node)
			return $SSCOMMON.Utils.sendJSON( Assoc{ "ok" : false, "status": status } )
		end
		
		Assoc res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, node, TRUE )
		if !res.OK
			status = "Cant get categories for node " + node.pName + ": " + Str.String( res.errMsg )
			return $SSCOMMON.Utils.sendJSON( Assoc{ "ok" : false, "status": status } )
		end
		
		return Assoc{ "ok":true,"status":"", "attrData": res.AttrData, "node": node }
	end
	
	function Assoc _getParentCompoundMemorandum( object prgCtx, Dynamic departmentFolder, Dynamic fcApprovalSettings )
		
		if( !isDefined( fcApprovalSettings ) )
			return .ERR("Settings for FC approval isn't filled.")
		end
		Assoc res = $KPOFIN.Utils.getChildFolderByName( prgCtx, departmentFolder.pID, \
														fcApprovalSettings.folderNameForDepartmentFCAMemorandum )
		if( !res.ok )
			return .ERR( res.status )
		end
		
		return .OK( res.node )
	end
	
	function Assoc CreateNodeCompound(	Object prgCtx, \
										DAPINODE parentNode, \
										String nodeName, \
										Assoc FCApproveSettings )
		
		Assoc		createInfo, res
		Object		webNode = $WebNode.WebNodes.GetItem( 136 )
		Object		llnode = webNode.LLNode()
		Dapinode	newNode, inheritNode = parentNode
		Assoc		settings = $KPOFIN.Utils.getSettings(prgCtx)
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc( parentNode, nodeName, allocInfo, undefined )
		if ( !res.ok )
			return .ERR( Str.Format( "Can't create compound node (%1)", Str.String( res.errMsg ) ) )
		end
		
		newNode = res.node
		createInfo.InheritNode = inheritNode
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			return .ERR( Str.Format( "Can't allocate node, error: %1", Str.String( res.errMsg ) ) )
		end
		
		newNode = res.node
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newNode.pID, \
							{ settings.FinanceCompoundInvoicesClassificationID }, { 199, 196 } )
		if( !res.ok )
			return .ERR( res.errMsg )
		end
		return .OK( newNode )
	end
	
	function void _Test()
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic workId = 8080952, taskid = 1, subWorkId = 8080952
		
		Object wSession = prgCtx.WSession()
		if !IsDefined(wSession)
			.LOG(Str.Format([KPOMARKETING.CantGetWorkAttributes], 'wSession is not defined'))
		end
		WAPIWORK work = wSession.AllocWork()
		if !IsDefined(work)
			.LOG(Str.Format([KPOMARKETING.CantLoadWAPIWORK], workID))
		end 
		WAPI.AccessWork(work, workID, workID)
		
		//get PriorityValue
		Assoc res = $KPOMARKETING.WorkUtils.GetWfAttrValueByName( prgCtx, work, workID, 'Priority' )
		if ( !res.ok )
			return
		end
		
		Dynamic priority  = res.value
		if(!IsDefined(priority))
			priority = '1: High'
		end
		
		res = .CreateMemoCompound(prgCtx, work, workID, subWorkID, taskID, priority)
		
		WAPI.FreeWork(work)
		echo('12131')
	end
end