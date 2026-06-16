package KPOINTEGRATIONS::Utils

public object PsrUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	public script SetPermBuyerFromRequest
		
		function Assoc SetPermBuyerFromRequest(Object prgCtx, Integer nodeID = undefined, String requisitionNumber = undefined, List logins = {})
			
			if (length(logins) == 0)
				
				return Assoc{"ok":false, "errMsg": "List of logins is empty."}
			end
			Assoc nodeData = getNodeByInputParameters(prgCtx, nodeID, requisitionNumber)
			if (!nodeData.ok)
				return nodeData
			end
			
			DAPINODE node = nodeData.data
			
			Assoc loginIdsData = getBuyersIds(prgCtx, logins)
			if (!loginIdsData.ok)
				return loginIdsData
			end
			
			List loginsIds = loginIdsData.data
			
			Assoc res = updateNodeBuyersAttribute(prgCtx, node, loginsIds)
			
			return res
		end
		
		function Assoc updateNodeBuyersAttribute(Object prgCtx, DAPINODE node, List loginsIds)
			
			Dynamic settingsStr = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'setPermBuerAndPRCTASKFORTEAM')
			Assoc settings = Str.StringToValue(settingsStr)
			
			if IsError(settings) || !IsDefined(settings)
				
				return Assoc{"ok": false, "errMsg": "Could not read settings setPermBuerAndPRCTASKFORTEAM", "data": undefined}
			end
			
			object llnode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
			if (IsError(llnode) || !IsDefined(llnode))
				
				return Assoc{"ok": false, "errMsg": str.format("Could not get LL node for nodeID=%1", node.pID), "data": undefined}
			end
			
			dynamic nodeData = llnode.NodeCategoriesGet(node)
			
			dynamic attrData = nodeData.attrData
			if (!nodeData.ok)
				
				return assoc{"ok":false, "errMsg": str.format("Could not get node category data for nodeID=%1", node.pID)}
			end
			
			List defineDocCategories  = nodeData.AttrData.AttrGroupList()
			Dynamic cat, attr
			for cat in defineDocCategories
				
				if (cat[1] == settings.buyerCategory)
					
					for attr in attrData.fData.(cat).values[1]
						
						if (attr.ID == settings.buyerAttribute)
							
							attr.Values = loginsIds
						end
					end
				end
			end
			
			assoc res = llnode.NodeCategoriesUpdate(node, attrData)
			if !res.ok
				
				return assoc{"ok":false, "errMsg": "Cant update categories for node " + node.pName + ": " + Str.String(res.errMsg)}
			end
			
			return Assoc{"ok":true}
		end
		
		function Assoc getBuyersIds(Object prgCtx, List logins)
			
			List loginIds
			String sqlStm = str.format("select * from KUAF where lower(Name) in ('%1')", Str.Lower(str.join(logins, "', '")))
			Assoc res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStm, false)
			if (res.ok && length(res.data) > 0)
				
				Integer i
				for (i = 1; i<=length(res.data); i+=1)
					
					loginIds = List.SetAdd(loginIds, res.data[i].ID)
				end
				
				return Assoc{"ok": true, "errMsg": "", "data": loginIds}
			end
			
			return Assoc{"ok": false, "errMsg": "Could non get users ids from logins", "data": undefined}
		end
		
		function Assoc getNodeByInputParameters(Object prgCtx, Integer nodeID = undefined, String requisitionNumber = undefined)
			
			String sqlStm
			Assoc res
			if (isDefined(requisitionNumber) && !isDefined(nodeID))
				
				sqlStm = str.format("select * from OTSAPXECM_WKSP_LINKS where ID_BO = '%1'", requisitionNumber)
				res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStm, false)
				if (res.ok && length(res.data) > 0)
					nodeID = res.data[1].DATAID
				end
			end
			
			if (!isDefined(nodeID))
				
				return Assoc{"ok":false, "errMsg": "Could non get node by input parameters"}
			end
			
			DAPINODE node =  DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID)
			if (node && IsNotError(node))
				
				return Assoc{"ok":true, "errMsg": "", "data":node}
			else
				
				return Assoc{"ok":false, "errMsg":str.format("Could not get node by objID = %1", Str.String(nodeID))}
			end
			
			return Assoc{"ok":false, "errMsg": "Could non get node by input parameters"}
		end
	endscript
	
	public script setPermBuerAndPRCTASKFORTEAM
		
		function Assoc setPermBuerAndPRCTASKFORTEAM(Dynamic prgCtx, Dynamic node, List Buyers, List oldBuyers = {}, Integer PRCTASKFORTEAMGroupID = -1)
			
			Assoc	ret = Assoc{ "ok":true, "errMsg":"" }
			ret = setPerm(prgCtx, node, Buyers, oldBuyers,
					$PSee+$PSeeContents+$PModify+$PEditAtts+$PCreateNode+$PCheckout,
					$PSee+$PSeeContents+$PModify+$PEditAtts+$PCreateNode+$PCheckout+$PDeleteVersions+$PDelete
			)
			ret = setPerm(prgCtx, node, {PRCTASKFORTEAMGroupID}, {}, $PSee+$PSeeContents, $PSee+$PSeeContents)
			return	ret
		end
		
		function Assoc setPerm(Object prgCtx, Dynamic node, List ug, List oldUg, Integer r1, Integer r2)
			
			Assoc	ret = Assoc{ "ok":true, "errMsg":"" }
			prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			Dynamic			dbResults
			String			sqlStatement
			Object			dbConnect = prgCtx.fDbConnect
			CAPICONNECT 	LLConnect = dbConnect.fConnection
		
			sqlStatement = 	"insert into KPO_PA_BuyersPermsQueue (Node, UserGroups, UserGroupsOld, Right1, Right2)" + \
 							" values (:A1, :A2, :A3, :A4, :A5)"
						
			dbResults = CAPI.Exec(LLConnect, sqlStatement,
									node.pID,
									Str.ValueToString(ug),
									Str.ValueToString(oldUg),
									r1,
									r2)
					
			if IsError(dbResults)
				ret.ok = FALSE
				ret.errMsg = Str.String(dbResults)
				return ret
			end
			
			return	ret
		end
	endscript
	
	public function Assoc SetPermBuyerFromQueue(Object prgCtx, Integer nodeID, List ug, List oldUg, Integer r1, Integer r2)
		
		// copy from script setPermBuerAndPRCTASKFORTEAM.setPerm
		DAPINODE node = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID)
		Assoc	ret = Assoc{ "ok":true, "errMsg":"" }, 
				right1, right2, right3
		Dynamic	c, f, llnode, webnode, user, userData, adminPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
		List	rights1 = {}, rights2 = {}, rights3 = {}
		String	sqlStr
		
		if (node && IsNotError(node))
			
			webnode = $WebNode.WebNodes.GetItem(node.pSubType)
			if (IsNotError(webnode))
				
				llnode = WebNode.LLNode()
			else
				
				return Assoc{ "ok":false, "errMsg":"Can not get llnode by objID = " + Str.String(node.pID) }
			end
		else
			
			return Assoc{ "ok":false, "errMsg":"Can not get webnode by objID = " + Str.String(nodeID) }
		end
		
		if (IsNotError(llnode))
			
			for user in ug
				
				if (user)
					
					userData = UAPI.GetByID(adminPrgCtx.USession().fSession, user)
					if (userData)
						
						right1 = Assoc.CreateAssoc()
						right1.Type = $LLIApi.UpdateRightAddReplace
						right1.PermType = DAPI.PERMTYPE_ACL
						right1.RightID = userData[1].ID
						right1.Permissions = r1
						rights1 = { @rights1, right1 }
						//
						right2 = Assoc.CreateAssoc()
						right2.Type = $LLIApi.UpdateRightAddReplace // add & replace
						right2.PermType = DAPI.PERMTYPE_ACL
						right2.RightID = userData[1].ID
						right2.Permissions = r2
						rights2 = { @rights2, right2 }
					end
				end
			end
			for user in oldUg
				
				if (user)
					
					userData = UAPI.GetByID(adminPrgCtx.USession().fSession, user)
					if (userData)
						
						right3 = Assoc.CreateAssoc()
						right3.Type = $LLIApi.UpdateRightRemove
						right3.PermType = DAPI.PERMTYPE_ACL
						right3.RightID = userData[1].ID
						rights3 = { @rights3, right3 }
					end
				end
			end
		end
		
		Assoc	rsettings = Assoc.CreateAssoc()
		//rsettings.ClearACLs = TRUE
		llnode.NodeRightsUpdate(node, rights3, rsettings)
		llnode.NodeRightsUpdate(node, rights1, rsettings)
		//resUpdate = llnode.NodeRightsUpdate(node, rights2, rsettings)
		//get subfolder
		//sql = "select [DataID] from [DTree] where abs([OwnerID])=abs(" + Str.String(node.pID) + ") and [SubType]=0"
		sqlStr = "with recurs(Name, DataID, ParentID, OwnerID, SubType) as "
		sqlStr += "("  
		sqlStr += "select "
		sqlStr += "dt.Name, "
		sqlStr += "dt.DataID, "
		sqlStr += "dt.ParentID, "
		sqlStr += "dt.OwnerID, "
		sqlStr += "dt.SubType "
		sqlStr += "from [DTree] as dt "
		sqlStr += "where dt.DataID = " + Str.String(node.pID) + " or dt.DataID = -" + Str.String(node.pID)
		sqlStr += "union all "
		sqlStr += "select "
		sqlStr += "dt.Name, "
		sqlStr += "dt.DataID, "
		sqlStr += "dt.ParentID, "
		sqlStr += "dt.OwnerID, "
		sqlStr += "dt.SubType "
		sqlStr += "from [DTree] as dt "
		sqlStr += "inner join recurs as t on t.DataID = dt.ParentID "
		sqlStr += ") "
		sqlStr += "select  Name, DataID, ParentID, OwnerID, SubType from recurs as dt " 
		sqlStr += "where dt.DataID != " + Str.String(node.pID) + " and dt.DataID != -" + Str.String(node.pID)
		ret = $SSCommon.Utils.execSQL(prgCtx, this, sqlStr) 
		//set rights to subfolders
		if (ret.ok)
			
			for f in ret.data
				
				node =  DAPI.GetNodeByID(adminPrgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs(f.DataID));
				if (node && IsNotError(node))
					
					if (node && IsNotError(node))
						
						webnode = $WebNode.WebNodes.GetItem(node.pSubType)
						if (IsNotError(webnode))
							
							llnode = WebNode.LLNode();
						else
							
							ret = Assoc{"ok":false, "errMsg":"Can not get llnode by objID = " + Str.String(node.pID) }
						end
					else
						
						ret = Assoc{"ok":false, "errMsg":"Can not get webnode by objID = " + Str.String(node.pID) }
					end
					if (IsNotError(llnode))
						
						llnode.NodeRightsUpdate(node, rights3)
						llnode.NodeRightsUpdate(node, rights2)
					end
				end
			end
		end
		
		sqlStr = "select [DataID] from [DTree] where abs([OwnerID])=abs(" + Str.String(node.pID) + ") and [SubType] in (0,144,136)"
		ret = $SSCommon.Utils.execSQL(prgCtx, this, sqlStr)
		//set rights to all contents
		if (ret.ok)
			for c in ret.data
				
				node = DAPI.GetNodeByID(adminPrgCtx.DSession().fSession, DAPI.BY_DATAID, Math.Abs(c.DataID));
				if (node && IsNotError(node))
					
					if (node && IsNotError(node))
						
						webnode = $WebNode.WebNodes.GetItem(node.pSubType)
						if (IsNotError(webnode))
							
							llnode = WebNode.LLNode();
						else
							
							ret = Assoc{"ok":false, "errMsg":"Can not get llnode by objID = " + Str.String(node.pID) }
						end
					else
						
						ret = Assoc{"ok":false, "errMsg":"Can not get webnode by objID = " + Str.String(node.pID) }
					end
					if (IsNotError(llnode))
						
						llnode.NodeRightsUpdate(node, rights2)
					end
				end
			end
		end
		
		return	ret
	end
	
	function Dynamic GetPsrSettings(Object prgCtx)
		
		Dynamic settings = {}
		
		String sqlStr = "select CategoryID as category, PRAttrID as prAttrId, AttrIDList as attrList from KPO_PSR_Settings order by ID"
		Assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		
		if (res.ok)
			
			settings = res.data
		end
		
		return settings
	end
	
	function Dynamic GetPsrCategorySettings(Object prgCtx, Integer categoryID)
		
		Dynamic settings = {}
		
		String sqlStr = "select CategoryID as category, PRAttrID as prAttrId, AttrIDList as attrList " + \
						"from KPO_PSR_Settings " +\
						"where CategoryID = %1"
						
		sqlStr = Str.Format(sqlStr, Str.String(categoryID))
		Assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		
		if (res.ok)
			settings = res.data
		end
		
		return settings
	end
end
