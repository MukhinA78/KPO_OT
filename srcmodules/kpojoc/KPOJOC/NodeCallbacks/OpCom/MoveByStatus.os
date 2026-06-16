package KPOJOC::NodeCallbacks::OpCom

public object MoveByStatus inherits KPOJOC::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144}
	
	override function Assoc CBCategoriesUpdatePost(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		updateInfo,\
			Dynamic		context )

		Assoc rtnVal = assoc{"ok":true, "errMsg":''}
		
		echo("*******  KPOJOC:OpCom MoveByStatusAndYear CBCategoriesUpdatePost  ******") 
		
		Dynamic res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc settings	=	$KPOJOC.ResolutionsUtils.GetOpComSettings( prgCtx )
		
		Dynamic attrData = IsFeature(updateInfo, "attrData") ? updateInfo.attrData : updateInfo.attrDataObj
		
		Boolean catExists = $KPOJOC.Utils.isExistEmployeeCategory( prgCtx, attrData.fData, settings.statusCategory )
		
		if (!catExists)
			return rtnVal
		end
		
		string sqlStm = "select dt.Name, dt.DataID from DTreeAncestors a " + \
						"inner join DTree dt on dt.DataID = a.AncestorID and ( dt.Name = N'APPROVAL for Governance Cycle' " +
						"	or dt.Name = N'APPROVAL for Governance processes' " +
						"	or dt.Name = N'APROVAL for Mis' ) " +
						"where a.DataID = %1 "
		sqlStm = str.format( sqlStm, node.pID )
		
		res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
		
		if( !res.ok || length( res.data ) <= 0 )
			return rtnVal
		end
		
		//do logic
		Assoc attrs = $SSCOMMON.Utils.GetAttrDefAndValues(attrData, settings.statusCategory)
		Integer statusID = attrs.(settings.statusAttr).values[1]
		
		if IsUndefined(statusID) || statusID == 0
			return assoc{ "ok":false, "errMsg": "Cant get document status of category" }
		end
		
		String targetStatus
		Boolean needMove = true
		if statusID == settings.status_draft
			targetStatus = "Draft"
		elseif statusID == settings.status_approved
			targetStatus = "Approved"
		elseif statusID == settings.status_rejected
			targetStatus = "Rejected"
		elseif statusID == settings.status_open
			targetStatus = "Open"
		elseif statusID == settings.status_closed
			targetStatus = "Closed"
		else
			//rtnVal.ok = true
			//rtnVal.ok = false
			//rtnVal.errMsg = "Cant get document status of category"
			//return rtnVal
			needMove = false // "On hold" status and other adding in future statuses
		end
		
		// Maybe to do change year logic.. not sure
		//String yearStr = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.yearCategory, settings.yearAttr).value
		
		DAPINODE resolutionFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, node.pPARENTID)
		if  isUndefined( resolutionFolder ) or isError ( resolutionFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get resolutionFolder node: " + Str.String(resolutionFolder)
			return rtnVal
		end
		
		if resolutionFolder.pNAME in  {'Attachments', 'Supporting materials'}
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
		
		DAPINODE approovalFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, currentStatusFolder.pPARENTID)
		if  isUndefined( approovalFolder ) or isError ( approovalFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get approovalFolder node: " + Str.String(approovalFolder)
			return rtnVal
		end
		
		DAPINODE targetFolder//=  DAPI.GetNode( targetStatus, approovalFolder )
		
		assoc statusFolderData = .getStatusFolder( targetStatus, approovalFolder ) 
		
		if statusFolderData.ok
			
			targetFolder = statusFolderData.node
		end
		
		if isUndefined( targetFolder ) or isError ( targetFolder )
			rtnVal.ok = false
			rtnVal.errMsg = "Cant get targetFolder: " + Str.String(targetFolder)
			return rtnVal
		end
		
		Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( resolutionFolder.pSUBTYPE )
		if needMove	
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
		end
		
		// ****** SET STATUS TO CHILDREN *********
		List resolutionChildren = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, resolutionFolder.pID)
		
		Dynamic item
		for item in resolutionChildren
			if item.pID == node.pID
				continue //skip the main node, we already process it
			end
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, item, TRUE )
			If !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant get categories for node " + item.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
			Dynamic itemAttrData = res.AttrData
						
			$SSCOMMON.Utils.SetAttrValue(itemAttrData, settings.statusCategory, settings.statusAttr, statusID)
			
			//update category
			llNode = $LLIAPI.LLNodeSubSystem.getItem( item.pSubType )
			res = llNode.NodeCategoriesUpdate( item, itemAttrData )
						
			if !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant update categories for node " + item.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
		end

		return assoc{ "ok":true, "errMsg":"" }
	end
	
	function assoc getStatusFolder( string name, dapinode parent, dynamic attrData = undefined )
		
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
end
