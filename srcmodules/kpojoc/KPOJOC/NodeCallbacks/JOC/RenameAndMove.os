package KPOJOC::NodeCallbacks::JOC

public object RenameAndMove inherits KPOJOC::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144}
	override function Assoc CBCreate( Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context )

		Assoc		rtnVal	
		Dynamic		apiError
		
		echo("*******  KPOJOC RenameAndMove CBCreate  ******") 
		
		Dynamic res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc settings	=	$KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
		
		String status = Undefined
		if node.pPARENTID == settings.tempForDraftFolderID
			status = "Draft"
		elseif node.pPARENTID == settings.tempForExecutedFolderID
			status = "Executed"
		end
		
		if IsDefined(status)
			Dynamic attrData = .getAttrData(prgCtx, createInfo)
			if IsUndefined(attrData)
				rtnVal.OK = true
				rtnVal.ErrMsg = "KPOJOC RenameAndMove CBCreate: Can't get attrData"
				rtnVal.ApiError = apiError
				return rtnVal
			end
			
			String title = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.titleCategory, settings.titleAttr).value
			String year = $KPOJOC.ResolutionsUtils.getAttrStringValue(prgCtx, attrData, settings.yearCategory, settings.yearAttr).value
			dynamic sentAllParticipants = $KPOJOC.ResolutionsUtils.getAttrStringValue( prgCtx, attrData, settings.sentAllParticipantsCategory, settings.sentAllParticipantsAttr ).value
			
			DAPINODE resolutionTemplate = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, settings.resolutionTemplateFolderID)
			if  isUndefined( resolutionTemplate ) or isError ( resolutionTemplate )
				rtnVal.ok = false
				rtnVal.ApiError = apiError
				rtnVal.errMsg = "Cant get resolutionTemplate node: " + Str.String(resolutionTemplate)
				return rtnVal
			end
			DAPINODE targetParent = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, node.pPARENTID)
			if  isUndefined( targetParent ) or isError ( targetParent )
				rtnVal.ok = false
				rtnVal.ApiError = apiError
				rtnVal.errMsg = "Cant get targetParent node: " + Str.String(targetParent)
				return rtnVal
			end  
			
			// copy resolution template folder to target temp folder
			Object llNode = $LLIAPI.LLNodeSubsystem.GetItem( resolutionTemplate.pSUBTYPE )
			Dynamic newResolutionFolder = Undefined
			if isDefined( llNode ) && isNotError( llNode )
				res = llNode.NodeCopy(resolutionTemplate, targetParent, DAPI.COPY_DST_PERMS, title)
				if ( IsError( res ) )
					rtnVal.ok = FALSE
					rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.TheCopyOperationCannotBePerformedOnThe12], resolutionTemplate.pName, targetParent.pName )
					return rtnVal
				end
				if !res.ok
					rtnVal.ok = false
					rtnVal.errMsg = res.errMsg
					return rtnVal
				end
				newResolutionFolder = res.newNode
			else
				rtnVal.ok = FALSE
				rtnVal.errMsg = "Can't get llnode object"
				return rtnVal
			end  
			
			
			// copy attrs from mainResolution to folders Attachment and Supporting Materials
			List resolutionChildren = $SSCOMMON.Utils.GetListSubNodes(prgCtx, newResolutionFolder.pID)
			Assoc currentAttrValues = $SSCOMMON.Utils.GetAttrValues(attrData, settings.yearCategory) // dont care what category uses
			if Length(Assoc.Keys(currentAttrValues)) == 0
				rtnVal.ok = false
				rtnVal.errMsg = "Cannot parse category"
				return rtnVal
			end
			Dynamic item
			Integer attrID
			for item in resolutionChildren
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
			
			
			
			// move now created document from temp folder to new created resolution folder (inside temp folder)
			// and rename it with the same name
			llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSUBTYPE )
			if isDefined( llNode ) && isNotError( llNode )
				Assoc moveInfo
				moveInfo.ForcePermInherit = true
				//res = llNode.NodeMove(node, newResolutionFolder, title, moveInfo)
				res = llNode.NodeMove(node, newResolutionFolder, node.pName, moveInfo)
				if ( IsError( res ) )
					rtnVal.ok = FALSE
					rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], node.pName, newResolutionFolder.pName )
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
			DAPINODE mainResolutionFolder = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, settings.mainResolutionFolderID)
			DAPINODE yearFolder = Undefined
			res = $LLIAPI.NodeUtil.IsNameUnique( year, mainResolutionFolder )
			if ( !res.ok )
				//exists 
				yearFolder =  DAPI.GetNode( year, mainResolutionFolder)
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
				res = llNode.NodeCopy(yearTemplate, mainResolutionFolder, DAPI.COPY_DST_PERMS, year)
				if ( IsError( res ) )
					rtnVal.ok = FALSE
					rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.TheCopyOperationCannotBePerformedOnThe12], yearTemplate.pName, mainResolutionFolder.pName )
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
			if  isUndefined( statusFolder ) or isError ( statusFolder )
			    rtnVal.ok = false
				rtnVal.errMsg = "Cant get statusFolder: " + Str.String(statusFolder)
				return rtnVal
			end   	  
			
			// move new created resolution folder into year > status (draft/executed)
			llNode = $LLIAPI.LLNodeSubsystem.GetItem( newResolutionFolder.pSUBTYPE )
			if isDefined( llNode ) && isNotError( llNode )
				Assoc moveInfo
				moveInfo.ForcePermInherit = true
				res = llNode.NodeMove(newResolutionFolder, statusFolder, Undefined, moveInfo)
				if ( IsError( res ) )
					rtnVal.ok = FALSE
					rtnVal.errMsg = Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], newResolutionFolder.pName, statusFolder.pName )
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
		else
			//our callback is not process this node, skip
			rtnVal.OK = true
			rtnVal.ErrMsg = Undefined
			rtnVal.ApiError = apiError
			return rtnVal
		end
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
