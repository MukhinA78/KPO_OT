package KPOWFEXTENTION::WFEventScripts

public Object SetCurrentDateToCategoryAttr inherits KPOWFEXTENTION::WFEventScripts::EventScripts
	public		String	fKPO_SetCurrentDateToCategoryAttr = 'KPO: Set current date to category attribute + Add params'
	override	Boolean	fEnabled = true
	public 		String  fAdditionalParams
	
	public script KPO_SetCurrentDateToCategoryAttr
	
		function assoc KPO_SetCurrentDateToCategoryAttr( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			//Object		dapiCtx	= prgCtx.DSession()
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
			
			object admPrgCtx = $SSCommon.Utils.getAdminPrgCtx()
			DAPINODE mainDoc = DAPI.GetNodeByID( admPrgCtx.DSession().fSession, DAPI.BY_DATAID, mainDocID)
			if isUndefined( mainDoc ) or isError ( mainDoc )
						rtnVal.ok = false
						rtnVal.errMsg = "Cant get mainDoc node: " + Str.String(mainDoc)
						return rtnVal
			end
			
			//String taskTitle = taskInfo[1].SubWorkTask_Title
			
			List additionalParams = {}
			
			if IsDefined(.fAdditionalParams)
				if Type(Str.StringToValue(.fAdditionalParams)) == ListType
					additionalParams = Str.StringToValue(.fAdditionalParams)
				else
					return assoc{"ok":false, "errMsg": Str.Format("Step '%1': Can't set date in category. Can't convert additional params.", taskInfo[1].SubWorkTask_Title) }
				end	
			else
				return assoc{"ok":false, "errMsg": Str.Format("Step '%1': Can't set date in category. Not configured additional params.", taskInfo[1].SubWorkTask_Title) }	
			end
			
			if length(additionalParams) < 2
				return assoc{"ok":false, "errMsg": Str.Format("Step '%1': Can't set date in category. Additional params configured wrong.", taskInfo[1].SubWorkTask_Title) }	
			end
			
			
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, mainDoc, TRUE )
			If !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant get categories for node " + mainDoc.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
			
			Dynamic itemAttrData = res.AttrData
			
			$SSCOMMON.Utils.SetAttrValue(itemAttrData, additionalParams[1], additionalParams[2], Date.Now())
					
			Object llNode = $LLIAPI.LLNodeSubSystem.getItem( mainDoc.pSubType )
			res = llNode.NodeCategoriesUpdate( mainDoc, itemAttrData )
								
			if !res.OK
					rtnVal.ok = false
					rtnVal.errMsg = "Cant update categories for node " + mainDoc.pName + ": " + Str.String(res.errMsg)
					return rtnVal
			end	
										
			return rtnVal
		end
	endscript
end
