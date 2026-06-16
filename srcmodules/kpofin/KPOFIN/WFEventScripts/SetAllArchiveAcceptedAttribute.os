package KPOFIN::WFEventScripts

public Object SetAllArchiveAcceptedAttribute inherits KPOFIN::WFEventScripts::EventScripts
	public		String	fKPO_SetAllArchiveAcceptedAttribute = 'KPO FIN: Set all archive accepted attribute documents tracker + Add params'
	override	Boolean	fEnabled = true
	public 		String  fAdditionalParams
	
	public script KPO_SetAllArchiveAcceptedAttribute
		
		function assoc KPO_SetAllArchiveAcceptedAttribute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Dynamic res
			Assoc rtnVal = assoc{"ok":true, "errMsg": Undefined}
			prgCtx = $sscommon.Utils.getAdminPrgCtx()
			Object		wapiCtx = prgCtx.WSession()
			Object		dapiCtx	= prgCtx.DSession()
			//Object		dapiCtx	= prgCtx.DSession()
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			if IsError(taskInfo)
				return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
			end
			
			integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
			
			DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if isUndefined( mainDoc ) or isError ( mainDoc )
						rtnVal.ok = false
						rtnVal.errMsg = "Cant get mainDoc node: " + Str.String(mainDoc)
						return rtnVal
			end
			
			List additionalParams = {}
			
			if IsDefined(.fAdditionalParams)
				if Type(Str.StringToValue(.fAdditionalParams)) == ListType
					additionalParams = Str.StringToValue(.fAdditionalParams)
				else
					return assoc{"ok":false, "errMsg": Str.Format("Step '%1': Can't set Archive accepted checkboxes in category. Can't convert additional params.", taskInfo[1].SubWorkTask_Title) }
				end	
			else
				return assoc{"ok":false, "errMsg": Str.Format("Step '%1': Can't set Archive accepted checkboxes in category. Not configured additional params.", taskInfo[1].SubWorkTask_Title) }	
			end
			
			if length(additionalParams) < 3
				return assoc{"ok":false, "errMsg": Str.Format("Step '%1': Can't set Archive accepted checkboxes in category. Additional params configured wrong.", taskInfo[1].SubWorkTask_Title) }	
			end
			
			
			res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, mainDoc, TRUE )
			If !res.OK
				rtnVal.ok = false
				rtnVal.errMsg = "Cant get categories for node " + mainDoc.pName + ": " + Str.String(res.errMsg)
				return rtnVal
			end
			
			Dynamic itemAttrData = res.AttrData
			
			.setAllArchiveAcceptedCheckboxes(itemAttrData, additionalParams)
					
			Object llNode = $LLIAPI.LLNodeSubSystem.getItem( mainDoc.pSubType )
			res = llNode.NodeCategoriesUpdate( mainDoc, itemAttrData )
								
			if !res.OK
					rtnVal.ok = false
					rtnVal.errMsg = "Cant update categories for node " + mainDoc.pName + ": " + Str.String(res.errMsg)
					return rtnVal
			end	
						
			
			return assoc{"ok" : true, "errMsg" : "" }
		end
	endscript
		
	function void setAllArchiveAcceptedCheckboxes(Dynamic attrData, List additionalParams)
		List category
		Integer categoryID = additionalParams[1], docSetID = additionalParams[2], docCheckedID = additionalParams[3]
			
		Assoc attr
		for category in Assoc.Keys(attrData.fData)
			if category[1] == categoryID
				for attr in attrData.fData.(category).Values[1].(docSetID).Values
					attr.(docCheckedID).Values = {true}
				end
			end
		end
	end
end
