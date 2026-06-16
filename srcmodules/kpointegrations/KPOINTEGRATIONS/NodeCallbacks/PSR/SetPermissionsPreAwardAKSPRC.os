package KPOINTEGRATIONS::NodeCallbacks::PSR

public object SetPermissionsPreAwardAKSPRC inherits KPOINTEGRATIONS::NodeCallbacks
	
	override 	Boolean fEnabled = true
	override	List fApplTypes = { 848, 0 }
	
	function 	Assoc doWork(Object dapiCtx, DAPINODE	node, Assoc updateInfo)
		
		Assoc	clssif, ret = Assoc{"ok":true}
		
		Dynamic		cl, cRet, webNode, llNode, nodeData, attrData, defineDocCategories, attr, cat
		Boolean		go = false	
		Object		prgCtx= $sscommon.Utils.GetAdminPrgCtx();
		
		cRet = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'setPermBuerAndPRCTASKFORTEAM')
		
		if IsNotError(cRet) && IsDefined(cRet)
			
			cRet = Str.StringToValue(cRet)
			if IsFeature(cRet, 'ClassificationPAAKS_PRC') && IsDefined(cRet.ClassificationPAAKS_PRC)
				
				clssif = $Doctemplates.Util.GetClassifications(prgCtx, node, true)
				if (clssif.ok)
					
					for cl in clssif.data
						
						if (cl.pID == cRet.ClassificationPAAKS_PRC)
							
							go = true
							break
						end
					end
				end
			end
		end
		
		if (go)
			
			go = false
			if (IsNotError(node) && IsDefined(node))
				
				webNode = $WebNode.WebNodes.GetItem(node.pSubType);
				if (IsNotError(webNode))
					
					llNode = WebNode.LLNode()
					if (IsNotError(llNode))
						
						go = true
					else
						
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String(node.pID), "data": Assoc.CreateAssoc() };
					end
				else
					
					ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String(node.pID), "data": Assoc.CreateAssoc() };
				end
			else
				
				ret = Assoc{"ok":false, "errMsg": "Can not get node by objID = " + Str.String(node.pID), "data": Assoc.CreateAssoc() };
			end
		end
		
		if (go)
			
			nodeData = llnode.NodeCategoriesGet(node);
			if (nodeData.OK)
				
				attrData = nodeData.AttrData;
				defineDocCategories  = nodeData.AttrData.AttrGroupList();
			else
				go = false
				ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String(node.pID), "data": Assoc.CreateAssoc(), "version": node.pVERSIONNUM };
		 	end
		end
		
		List values = {}, oldvalues = {}
		
		if (go)
			
			go = false
			for cat in defineDocCategories
				
				if (cat[1] == cRet.buyerCategory)
					
					for attr in attrData.fData.(cat).values[1]
						
						if (attr.ID == cRet.buyerAttribute)
							
							values = attr.Values
							if (isFeature(updateInfo, 'valueChanges'))
								
								Dynamic c
								for c in updateInfo.valueChanges
									
									if (c.CatID == cat[1] && c.AttrID == attr.ID && c.Old)
										
										oldvalues = list.SetAdd(oldvalues, c.Old)
									end
								end
							end 
							
							go = true 
							break
						end
					end
				end
				if go
					
					break
				end
			end
		end
		
		if (cRet && IsFeature(cRet, "PRC_TASK_FORCE_TEAM_GroupID") && cRet.PRC_TASK_FORCE_TEAM_GroupID)
		
			Integer PRC_TASK_FORCE_TEAM_GroupID = Str.StringToValue(cRet.PRC_TASK_FORCE_TEAM_GroupID)
			if (Length(values) > 0 && PRC_TASK_FORCE_TEAM_GroupID)
				
				Dynamic v
				List newValues
				for v in values
					
					if (v)
						
						newValues = List.SetAdd(newValues, v)
					end
				end
				if (Length(newValues) > 0 || Length(oldvalues) > 0)
					
					if (Length(newValues) >= 0)
						
						ret = $KPOINTEGRATIONS.PsrUtils.setPermBuerAndPRCTASKFORTEAM(
							prgCtx,
							node,
							newValues,
							oldvalues,
							(Type(cRet.PRC_TASK_FORCE_TEAM_GroupID) == StringType) ? 
								Str.StringToValue(cRet.PRC_TASK_FORCE_TEAM_GroupID) : 
									cRet.PRC_TASK_FORCE_TEAM_GroupID)
					end
				end
			end
		end
		return ret;
	end
	
	override function Assoc CBCategoriesUpdatePost(\
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context)
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		Boolean		ok = true
		
		.doWork(dapiCtx, node, updateInfo)
		
		if IsUndefined(rtnVal.OK)	
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
end
