package KPOJOC::NodeCallbacks::OpCom

public object RenameAndMove inherits KPOJOC::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144}
	override function Assoc CBCreate( Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context )

		Assoc		rtnVal, moveInfo
		Dynamic		apiError
		
		echo("*******  KPOJOC:OPCom RenameAndMove CBCreate  ******") 
		
		Dynamic res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc settings	=	$KPOJOC.ResolutionsUtils.GetOpComSettings( prgCtx )
		
		String status = Undefined
		boolean OpCom_Way2 = false, OpCom_SubWay2 = false
		DAPINODE mainApprovalFolder, yearFolder
		Object llNode
		string approvalTypeName
		
		Dynamic attrData = .getAttrData(prgCtx, createInfo)
		
		if node.pPARENTID == settings.tempForDraftFolderID
			status = "Draft"
		elseif node.pPARENTID == settings.tempForApprovedFolderID
			status = "Approved"
		elseif node.pPARENTID == settings.tempForRejectedFolderID
			status = "Rejected"
		elseif node.pPARENTID == settings.tempForOpenFolderID
			status = "Open"
		elseif node.pPARENTID == settings.tempForClosedFolderID
			status = "Closed"
		elseif node.pPARENTID == settings.APPROVAL_for_Governance_CycleTFolderID
			approvalTypeName = "APPROVAL for Governance Cycle"
			status = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.statusCategory, settings.statusAttr).value
			if( !isDefined( status ) || status == '' )
				return assoc{ "ok" : false, "errMsg" : "Attribute [Status] wasn't field."}
			end
			OpCom_Way2 = true
			OpCom_SubWay2 = true
		elseif node.pPARENTID == settings.APPROVAL_for_info_to_NOPTFolderID
			approvalTypeName = "Approval for info to NOP"
			status = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.statusCategory, settings.statusAttr).value
			if( !isDefined( status ) || status == '' )
				return assoc{ "ok" : false, "errMsg" : "Attribute [Status] wasn't field."}
			end
			OpCom_Way2 = true
			OpCom_SubWay2 = false
		elseif node.pPARENTID == settings.APPROVAL_for_Governance_processesTFolderID
			approvalTypeName = "APPROVAL for Governance processes"
			status = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.statusCategory, settings.statusAttr).value
			if( !isDefined( status ) || status == '' )
				return assoc{ "ok" : false, "errMsg" : "Attribute [Status] wasn't field."}
			end
			OpCom_Way2 = true
			OpCom_SubWay2 = true
		elseif node.pPARENTID == settings.APPROVAL_for_MisTFolderID
			approvalTypeName = "APROVAL for Mis"
			status = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.statusCategory, settings.statusAttr).value
			if( !isDefined( status ) || status == '' )
				return assoc{ "ok" : false, "errMsg" : "Attribute [Status] wasn't field."}
			end
			OpCom_Way2 = true
			OpCom_SubWay2 = true
		elseif node.pPARENTID == settings.INFOMiscTFolderID
			approvalTypeName = "INFO Misc"
			status = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.statusCategory, settings.statusAttr).value
			if( !isDefined( status ) || status == '' )
				return assoc{ "ok" : false, "errMsg" : "Attribute [Status] wasn't field."}
			end
			OpCom_Way2 = true
			OpCom_SubWay2 = false
		end
		
		if !OpCom_Way2 && !IsDefined( status )
			return assoc{"OK":true, "ErrMsg":undefined,"ApiError":apiError}
		end
		
		if IsUndefined(attrData)
			rtnVal.OK = true
			rtnVal.ErrMsg = "KPOJOC:OpCom RenameAndMove CBCreate: Can't get attrData"
			rtnVal.ApiError = apiError
			return rtnVal
		end
		
		String title = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.titleCategory, settings.titleAttr).value
		String year = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.yearCategory, settings.yearAttr).value
		
		
		DAPINODE approvalTemplate = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, settings.approvalTemplateFolderID)
		if  isUndefined( approvalTemplate ) or isError ( approvalTemplate )
			rtnVal.ok = false
			rtnVal.ApiError = apiError
			rtnVal.errMsg = "Cant get approvalTemplate node: " + Str.String(approvalTemplate)
			return rtnVal
		end
		DAPINODE targetParent = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, node.pPARENTID)
		if  isUndefined( targetParent ) or isError ( targetParent )
			rtnVal.ok = false
			rtnVal.ApiError = apiError
			rtnVal.errMsg = "Cant get targetParent node: " + Str.String(targetParent)
			return rtnVal
		end
		
		if( OpCom_Way2 )
			
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, node, TRUE )
			If !res.OK
				return assoc{ "ok" : false, "errMsg" : [KPOJOC.CannotGetOriginalCategories] + " " + Str.String( res.errMsg ) }
			end
			attrData = res.AttrData
			
			mainApprovalFolder = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, settings.mainOpComFolderID )
			yearFolder = Undefined
			res = .getUniqueFolder( year, mainApprovalFolder, attrData )
			if( !res.ok )
				return res
			end
			yearFolder = res.node
			// Folder for Year exist and it is "yearFolder"
			res = .getUniqueFolder( approvalTypeName, yearFolder)
			if( !res.ok )
				return res
			end
			dapinode approvalTypeNode = res.node
			// Folder for Type exist and it is "approvalTypeNode"
			dapinode dstApprovalFolderNode
			
			if( OpCom_SubWay2 )
				res = .getUniqueFolder( status, approvalTypeNode, attrData )
				if( !res.ok )
					return res
				end
				
				dstApprovalFolderNode = res.node
				// Folder for Status exist and it is "dstApprovalFolderNode"
			else
				dstApprovalFolderNode = approvalTypeNode
			end
			
			
			// Folder for Status exist and it is "statusNode"
			res = .getUniqueFolder( title, dstApprovalFolderNode, attrData )
			if( !res.ok )
				return res
			end
			dstApprovalFolderNode = res.node
			moveInfo.ForcePermInherit = true
			llNode = $LLIAPI.LLNodeSubsystem.GetItem( 0 )
			res = llNode.NodeMove(node, dstApprovalFolderNode, node.pName, moveInfo)
			if ( IsError( res ) )
				return assoc{ "ok" : false, "errMsg" : Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], node.pName, dstApprovalFolderNode.pName ) }
			end
			res = .getUniqueFolder( "Attachments", dstApprovalFolderNode, attrData )
			res = .getUniqueFolder( "Supporting materials", dstApprovalFolderNode, attrData )
			
			return assoc{ "ok" : true, "errMsg" : "" }
		end
		
		dynamic sentAllParticipants = $KPOJOC.ResolutionsUtils.getAttrStringValue( prgCtx, attrData, settings.sentAllParticipantsCategory, settings.sentAllParticipantsAttr ).value
		// copy approval template folder to target temp folder
		llNode = $LLIAPI.LLNodeSubsystem.GetItem( approvalTemplate.pSUBTYPE )
		Dynamic newApprovalFolder = Undefined
		if isDefined( llNode ) && isNotError( llNode )
			res = llNode.NodeCopy(approvalTemplate, targetParent, DAPI.COPY_DST_PERMS, title)
			if ( IsError( res ) )
				rtnVal.ok = FALSE
				rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.TheCopyOperationCannotBePerformedOnThe12], approvalTemplate.pName, targetParent.pName )
				return rtnVal
			end
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = res.errMsg
				return rtnVal
			end
			newApprovalFolder = res.newNode
		else
			rtnVal.ok = FALSE
			rtnVal.errMsg = "Can't get llnode object"
			return rtnVal
		end  
		
		
		// copy attrs from mainapproval to folders Attachment and Supporting Materials
		List approvalChildren = $SSCOMMON.Utils.GetListSubNodes(prgCtx, newApprovalFolder.pID)
		Assoc currentAttrValues = $SSCOMMON.Utils.GetAttrValues(attrData, settings.yearCategory) // dont care what category uses
		if Length(Assoc.Keys(currentAttrValues)) == 0
			rtnVal.ok = false
			rtnVal.errMsg = "Cannot parse category"
			return rtnVal
		end
		Dynamic item
		Integer attrID
		for item in approvalChildren
			if item.pSUBTYPE == $TypeFolder
				res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, item, TRUE )
				If !res.OK
					rtnVal.ok = false
					rtnVal.errMsg = "Cant get categories for node " + item.pName + ": " + Str.String(res.errMsg)
					return rtnVal
				end
				Dynamic itemAttrData = res.AttrData
				
				for attrID in Assoc.Keys(currentAttrValues)
					if attrID == settings.docTypeAttr
						// we copying all attr except document type
						continue
					end
					$SSCOMMON.Utils.SetAttrValue(itemAttrData, settings.titleCategory, attrID, currentAttrValues.(attrID)[1])
				end
					
				//update category
				llNode = $LLIAPI.LLNodeSubSystem.getItem( item.pSubType )
				res = llNode.NodeCategoriesUpdate( item, itemAttrData )
				
				if !res.OK
					rtnVal.ok = false
					rtnVal.errMsg = "Cant update categories for node " + item.pName + ": " + Str.String(res.errMsg)
					return rtnVal
				end
			end
		end
		
		// move now created document from temp folder to new created approval folder (inside temp folder)
		// and rename it with the same name
		llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSUBTYPE )
		if isDefined( llNode ) && isNotError( llNode )
			moveInfo.ForcePermInherit = true
			//res = llNode.NodeMove(node, newApprovalFolder, title, moveInfo)
			res = llNode.NodeMove(node, newApprovalFolder, node.pName, moveInfo)
			if ( IsError( res ) )
				rtnVal.ok = FALSE
				rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], node.pName, newApprovalFolder.pName )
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
		
		//check year folder
		mainApprovalFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, settings.mainOpComFolderID )
		yearFolder = Undefined
		res = $LLIAPI.NodeUtil.IsNameUnique( year, mainApprovalFolder )
		if ( !res.ok )
			//exists 
			yearFolder =  DAPI.GetNode( year, mainApprovalFolder)
			if isUndefined( yearFolder ) or isError ( yearFolder )
				rtnVal.ok = false
				rtnVal.errMsg = "Cant get yearFolder: " + Str.String(yearFolder)
				return rtnVal
			end
		else
			// copy from template
			DAPINODE yearTemplate = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, settings.yearTemplateFolderID)
			if  isUndefined( yearTemplate ) or isError ( yearTemplate )
						rtnVal.ok = false
						rtnVal.ApiError = apiError
						rtnVal.errMsg = "Cant get yearTemplate node: " + Str.String(yearTemplate)
						return rtnVal
			end
			res = llNode.NodeCopy(yearTemplate, mainApprovalFolder, DAPI.COPY_DST_PERMS, year)
			if ( IsError( res ) )
				rtnVal.ok = FALSE
				rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.TheCopyOperationCannotBePerformedOnThe12], yearTemplate.pName, mainApprovalFolder.pName )
				return rtnVal
			end
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = res.errMsg
				return rtnVal
			end
			yearFolder = res.newNode
		end
		
		DAPINODE statusFolder =  DAPI.GetNode( status, yearFolder)
		if isUndefined( statusFolder ) or isError ( statusFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get statusFolder: " + Str.String(statusFolder)
			return rtnVal
		end
		
		// move new created approval folder into year > status (draft/executed)
		llNode = $LLIAPI.LLNodeSubsystem.GetItem( newApprovalFolder.pSUBTYPE )
		if isDefined( llNode ) && isNotError( llNode )
			
			moveInfo.ForcePermInherit = true
			res = llNode.NodeMove(newApprovalFolder, statusFolder, Undefined, moveInfo)
			if ( IsError( res ) )
				rtnVal.ok = FALSE
				rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], newApprovalFolder.pName, statusFolder.pName )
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
		 
		//save uid for redirect to new file location
		if( isFeature( createInfo.request, 'nextURL') )  
			String nextURL = Web.DecodeForURL(createInfo.request.nextURL)
			if IsDefined(Str.LocateI(nextURL, "JOCRedirect"))
				String key = Str.Elements(nextURL, "=")[-1]
				$KPOINTEGRATIONS.Utils.fCacheForJocRedirect.(key) = "/otcs/llisapi.dll?func=ll&objId=" + Str.String(node.pPARENTID) + "&objAction=browse&viewType=1"
			end
		end
		
		rtnVal.OK = true
		rtnVal.ErrMsg = res.errMsg
		rtnVal.ApiError = apiError
		
		if( status == "Executed" && Str.StringToValue( sentAllParticipants ) )
			//sent to all participants WF
			assoc	stepsData = $kpowfextention.WFUtils.getWFStepsHeadersByMapID(prgCtx, settings.resolutionMapID)
			
			dynamic task, DmapData = $WebWFP.WFPkg.LoadMap( prgCtx, settings.resolutionMapID )
			list eMailsList
			for task in DmapData.mapInfo.Tasks 
				if( task.PERFORMERID )
					
					assoc emailData = $kpowfextention.WFUtils.getStepPerformerEmailByID( prgCtx, task.PERFORMERID )
					if( emailData.ok )
						eMailsList = list.setAdd( eMailsList,  emailData.data )
					end
				end
			end
			DAPINODE parent = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, node.pParentID)
			$KPOJOC.ResolutionsUtils.sendResolutionToAllParticipantsWF( prgCtx, node.pID, stepsData, eMailsList, parent.pName  )
		end
		return rtnVal
		
	end
	
	function assoc getUniqueFolder( string name, dapinode parent, dynamic attrData = undefined )
		
		dapinode yearFolder
		assoc res = $LLIAPI.NodeUtil.IsNameUnique( name, parent )
		if ( !res.ok )
			//exists 
			yearFolder =  DAPI.GetNode( name, parent)
			if isUndefined( yearFolder ) or isError ( yearFolder )
				return assoc{ "ok" : false, "errMsg" : "Cant get yearFolder: " + Str.String(yearFolder) }
			end
		else
			// Create Year Folder
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 0 )
			assoc createNodeInfo
			if( isUndefined( attrData ) )
				createNodeInfo = assoc{ "InheritNode": parent }
			else
				createNodeInfo = assoc{ "InheritNode": parent, "AttrDataObj" : attrData }
			end
			Assoc allocInfo = Assoc.CreateAssoc()
			allocInfo.inheritNode = parent
			res = llnode.NodeAlloc( parent, name, allocInfo, undefined )
			dapinode newNode
			if (!res.ok)
				
				return assoc{ "ok" : FALSE, "errMsg" : res.errMsg }
			end
			newNode = res.node
			res = llnode.NodeCreate( newNode, parent, createNodeInfo, FALSE, undefined )
			if (!res.ok)
				return assoc{ "ok" : false, "errMsg" : res.errMsg }
			end
			yearFolder = newNode
		end
		return assoc{ "ok":true, "node" : yearFolder }
	end
	
	function Dynamic getAttrData(Object prgCtx, Assoc createInfo)
		if( isFeature( createInfo, 'request') && IsFeature(createInfo.request, "categoryFrame"))
			return createInfo.request.categoryFrame	
		elseif( isFeature( createInfo, 'request') \
					&& createInfo.request.HTTP_USER_AGENT	== 'Enterprise Connect' \
					&& IsFeature(createInfo, 'attrCacheID'))
			Assoc	attrCache = $LLIApi.CacheUtil.Load( prgCtx, createInfo.attrCacheID )
			if (attrCache.ok)
				return attrCache.objectValue
			else
				return Undefined
			end
		else
			return Undefined
		end
	end
	
end
