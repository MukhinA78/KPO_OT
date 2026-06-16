package KPOJOC::WFEventScripts

public object SetCurrentDateToCategoryConCom inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_SetCurrentDateToCategoryConCom = 'KPO: Set current date to ConCom category attribute by step name'
	override	Boolean	fEnabled = true
	
	public script KPO_SetCurrentDateToCategoryConCom
	
		function assoc KPO_SetCurrentDateToCategoryConCom( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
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
			if isUndefined( mainDoc ) or isError ( mainDoc )
						rtnVal.ok = false
						rtnVal.errMsg = "Cant get mainDoc node: " + Str.String(mainDoc)
						return rtnVal
			end
			
			String taskTitle = taskInfo[1].SubWorkTask_Title
			
			Assoc settings	=	$KPOJOC.ResolutionsUtils.GetConComSettings( prgCtx )
			List resolutionChildren = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, mainDoc.pPARENTID)
			
			Dynamic item
			for item in resolutionChildren
				res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, item, TRUE )
				If !res.OK
					rtnVal.ok = false
					rtnVal.errMsg = "Cant get categories for node " + item.pName + ": " + Str.String(res.errMsg)
					return rtnVal
				end
				
				Dynamic itemAttrData = res.AttrData
				
				//TODO: Search attr by title
				
				Assoc attrs = $SSCOMMON.Utils.GetAttrDefAndValues(itemAttrData, settings.statusCategory)
				
				Integer attrID
				for attrID in Assoc.Keys(attrs)
					if attrs.(attrID).DisplayName == taskTitle	
						//update category attr by current date
						$SSCOMMON.Utils.SetAttrValue(itemAttrData, settings.statusCategory, attrID, Date.Now())
						
						Object llNode = $LLIAPI.LLNodeSubSystem.getItem( item.pSubType )
						res = llNode.NodeCategoriesUpdate( item, itemAttrData )
									
						if !res.OK
							rtnVal.ok = false
							rtnVal.errMsg = "Cant update categories for node " + item.pName + ": " + Str.String(res.errMsg)
							return rtnVal
						end	
						
						break
					end
				end
				
			end
			return rtnVal
		end
	endscript
end
