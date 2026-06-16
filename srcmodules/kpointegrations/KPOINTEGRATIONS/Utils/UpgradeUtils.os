package KPOINTEGRATIONS::Utils

public object UpgradeUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	function Assoc getUpdateCategoriesLog(object prgCtx, Integer startRow, Integer endRow, Integer countRecordOnPage, Integer currentPage, Integer status)
		
		String sqlCountStr = "select count(*) from [update_categories_history_tmp] where 1=1 %1"
		sqlCountStr = str.format(sqlCountStr, (status == 0 || status ==1) ? str.format( " and Status = %1", status) : '')
		Assoc resCount = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlCountStr) 
		integer totalCount = ( resCount.ok )?resCount.data[1][1]:0
		
		String sqlStr = "with AllRecords as (select row_number() over(order by DataID desc) as [row_number], * from [update_categories_history_tmp] where 1 = 1 %3) select * from AllRecords where [row_number] BETWEEN %1 and %2 order by [DataID] asc"
		sqlStr = str.format(sqlStr, startRow, endRow, (status == 0 || status ==1) ? str.format( " and Status = %1", status) : '')
		Assoc res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStr)
		
		integer	countRecords = ( res.ok )?Length( res.data ):0
		integer round = Math.Round( ( totalCount - 1 ) / countRecordOnPage )
		
		if ( Round * countRecordOnPage < ( totalCount ) )
			Round = Round + 1
		end
		
		integer pageCount = (Round)?Round:1
		
		return Assoc{
			"ok":(res.ok && resCount.ok) ? true : false, 
			"data": res.data, 
			"totalCount": totalCount, 
			"pageCount":pageCount,
			"currentPage":(currentPage)?currentPage:1,
			"countRecords":countRecords,
			"errMsg":res.errMsg + "/" + resCount.errMsg }
	end
	
	function Assoc checkForUpgrade(object prgCtx, integer objId)
		string sqlStr = "select distinct lld.ID, lld.DefID, lld.DefVerN, dtc.VersionNum from LLAttrData as lld " + 
						"left join DTreeCore as dtc on dtc.DataID = lld.DefID " +
						"where	lld.ID in(%1)" +
						"and " + 
						"lld.DefVerN <dtc.VersionNum"
		sqlStr = Str.Format(sqlStr, objId)
		Assoc  res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStr)
		return res
	end
	
	function Assoc upgrade(object prgCtx, integer objId, boolean withCallBacks)
		Assoc check  = .checkForUpgrade(prgCtx, objId)
		if(!check.ok || Length(check.data) == 0)
			return Assoc{ "ok": true, "errMsg" : "Upgrade not required." }
		end
		
		// get node categories
		DAPINODE node = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, objId)
		if(!IsDefined(node) || IsError(node))
			return Assoc{ "ok": false, "errMsg" : str.format("Error getting node by ID = %1", objId) }
		end		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
		if(IsError(llnode))
			
			return Assoc{ "ok": false, "errMsg" : str.format("Error getting llnode by ID = %1", objId) }
		end
		assoc nodeData = llnode.NodeCategoriesGet(node)
		if(!nodeData.ok)
			return Assoc{ "ok": false, "errMsg" : nodeData.errMsg }
		end
		
		integer i
		dynamic data
		assoc upgradeRes
		
		for(i = 1; i<=length(check.data); i+=1)
			
			data = check.data[i]
			upgradeRes = nodeData.AttrData.Upgrade(data.DefID/*, data.VersionNum*/)
		end
		
		if(upgradeRes.ok)
			
			Assoc updateNode
			if (withCallBacks)
				
				updateNode = llnode.NodeCategoriesUpdate (node, nodeData.AttrData)
			else
				
				updateNode = nodeData.AttrData.DBPut()
			end
			
			return updateNode
		else
			
			return upgradeRes
		end
	end
	
	function Assoc SavePreviewState(Object prgCtx, String actionType, Boolean withCallBacks, String attrsData, String sqlQuery)
		
		assoc	ret = assoc{"ok" : true, "errMsg" : ""}
		Assoc state = assoc{"type": actionType, "withCallBacks": withCallBacks, "attrs": attrsData, "sql": sqlQuery}
		dynamic res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'kpointegration', 'preview_upgrade_state', state)
		
		if IsUndefined(res) or IsError(res)
			ret = assoc{"ok" : false, "errMsg" : "Settings not saved."}
		end
		
		return $SSCOMMON.Utils.sendJSON(prgCtx.fDbConnect.fLogin, this, Web.ToJSON(ret))
	end
	
	function Assoc getPreviewState(Object prgCtx)
		
		dynamic res = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpointegration', 'preview_upgrade_state')
		assoc	ret = assoc{"ok" : true, "data" : res}
		if IsUndefined(res) or IsError(res)
			ret = assoc{"ok" : false, "errMsg" : "Settings not saved."}
		end
		
		return $SSCOMMON.Utils.sendJSON(prgCtx.fDbConnect.fLogin, this, Web.ToJSON(ret))
	end
	
	function Assoc UpdateCategoriesProcess(Object prgCtx, List data, String actionType, Boolean withCallBacks, String attrsData, String queuiId = undefined)
		
		dynamic		nodeId, nodeData, attrData
		dynamic 	requestAttrsData
		list requestCats
		Assoc	ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
		if(isDefined(attrsData))
			requestAttrsData = Web.FromJSON(attrsData)
			if (Type(requestAttrsData) == Assoc.AssocType)
				requestCats = assoc.keys(requestAttrsData)
			else
				if (length(requestAttrsData)>0)
				assoc aData = Assoc.CreateAssoc()
				aData.(str.string(requestAttrsData[1].CatID)) = Assoc.CreateAssoc()
				aData.(str.string(requestAttrsData[1].CatID)).(str.string(requestAttrsData[1].AttrID)) = Assoc.CreateAssoc()
				aData.(str.string(requestAttrsData[1].CatID)).(str.string(requestAttrsData[1].AttrID)).type = requestAttrsData[1].AttrType
				aData.(str.string(requestAttrsData[1].CatID)).(str.string(requestAttrsData[1].AttrID)).value = requestAttrsData[1].AttrValue
				
				requestCats = {requestAttrsData[1].CatID}
				requestAttrsData = aData
				end
			end
		end
		
		for nodeid in data
			if(actionType == "Upgrade")
				
				assoc upgradeRes = $KPOINTEGRATIONS.UpgradeUtils.upgrade(prgCtx, nodeid, withCallBacks)
				.addLog(prgCtx, nodeid, actionType, upgradeRes.ok, upgradeRes.errMsg, queuiId)
			else
				
				DAPINODE node = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeid)
				Object llnode
				boolean uStatus
				string uError
				if IsDefined (node) && IsNotError (node)
					llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
					if(IsNotError(llnode))
						nodeData = llnode.NodeCategoriesGet(node)
						if(nodeData.OK)
							
							attrData = nodeData.AttrData
							if(requestCats && length(requestCats) > 0)
								
								list existCats = assoc.keys(attrData.fData)
								integer i, j
								for(i = 1; i<=Length(existCats); i+=1)
									
									integer existCat = existCats[i][1]
									for(j = 1; j<=Length(requestCats); j+=1)
										
										string strExistCat = str.string(existCat)
										if(str.string(requestCats[j]) ==  strExistCat)
											
											list attrsKeys = assoc.keys(requestAttrsData.(strExistCat))
											integer k = 1
											for(k = 1; k<=Length(attrsKeys); k+=1)
												
												if(isfeature(requestAttrsData, strExistCat))
													assoc nextObj = requestAttrsData.(strExistCat)
													dynamic nextObjKey = attrsKeys[k] 
													dynamic _value = nextObj.(nextObjKey).Value
													if(isfeature(nextObj, nextObjKey))
														
														if(nextObj.(nextObjKey).type == "String")
															attrData.fData.(existCats[i]).Values[ 1 ].(str.stringToValue(nextObjKey)).Values = { _value }
														end
														
														if(nextObj.(nextObjKey).type == "Integer")
															attrData.fData.(existCats[i]).Values[ 1 ].(str.stringToValue(nextObjKey)).Values = { str.stringToInteger(_value) }
														end
														
														if(nextObj.(nextObjKey).type == "SelfString")
															//attrData.fData.(existCats[i]).Values[ 1 ].(str.stringToValue(nextObjKey)).Values = { _value }
														end
														
														if(nextObj.(nextObjKey).type == "SelfInteger")
															if(isDefined(attrData.fData.(existCats[i]).Values[ 1 ].(str.stringToValue(nextObjKey)).Values[1]))
																attrData.fData.(existCats[i]).Values[ 1 ].(str.stringToValue(nextObjKey)).Values = { 1.0 * attrData.fData.(existCats[i]).Values[ 1 ].(str.stringToValue(nextObjKey)).Values[1] }
															end
														end
														if(nextObj.(nextObjKey).type == "RealToInteger")
															dynamic __v = attrData.fData.(existCats[i]).Values[ 1 ].(str.stringToValue(nextObjKey)).Values[1] 
															if(isDefined(__v))
																__v = Str.ValueToString(__v)
																if(__v && __v[1]=='G')
																	__v = __v[ 2: length(__v)]
																	__v = Str.StringToInteger(__v)
																	attrData.fData.(existCats[i]).Values[ 1 ].(str.stringToValue(nextObjKey)).Values = { __v }
																end
																
															end
														end
														
														if(nextObj.(nextObjKey).type == "FromFunc")
															string funcName = _value
															if(isFeature(this, funcName))
																attrData = .(funcName)(prgCtx, attrData, existCat, Str.StringToInteger(nextObjKey))
															else
																ret.ok = false
																ret.errMsg = Str.Format("Function '%1' not found", funcName)
																return ret
															end
														end
													end
												end
											end
										end
									end
								end
							end
							
							Assoc updateRes
							if (withCallBacks)
								
								updateRes = llnode.NodeCategoriesUpdate (node, attrData)
							else
								
								updateRes = attrData.DBPut()
							end
							
							uStatus = updateRes.ok
							uError = updateRes.errMsg
						else
							uStatus = false	
							uError = str.format("can not get categories for node ID = %1", nodeid)
						end
					end
				else
					uStatus = false	
					uError = str.format("can not get node by ID = %1", nodeid)
				end
				
				.addLog(prgCtx, nodeid, actionType, uStatus, uError, queuiId)
			end
		end
		return ret
	end
	
	function dynamic updateFinanceInvoiceDateByFI(object prgCtx, dynamic attrData, Integer categoryID = 0, Integer attrID = 0)
		
		Assoc	settings = $KPOFIN.Utils.getSettings(prgCtx)
		integer catID = settings.FinanceInvoicesCategoryID,
				pYaID = settings.PostingYearAttributeID,
				FIaID = settings.FIAttributeID,
				iDaID = settings.InvoiceDateAttributeID
		list key, keys = assoc.keys(attrData.fData)
		boolean found = false
		for key in keys 
			if(key[ 1 ] == catID)
				found = true
				break
			end
		end
		if(!found)
			return attrData
		end
		
		dynamic pYVal = attrData.fData.(key).Values[1].(pYaID).Values[ 1 ]
		dynamic fiVal = attrData.fData.(key).Values[1].(FIaID).Values[ 1 ]
		
		string sqlStr = str.format("select Attr_Year from KPO_FIN_InvoiceYears where Attr_RecordID = %1", pYVal)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if(!res.ok || length(res.data) == 0)
			return attrData
		end
		
		string pYStr = res.data[ 1 ].Attr_Year
		if!(isDefined(pYStr) && pYStr != "" && fiVal)
			return attrData
		end
		
		res = $KPOFIN.Utils.getInvDateSAPRFC(prgCtx, \
			"ZF_FI117_GET_INVOICE_DATE", \
			str.string(pYStr), \
			str.string(fiVal), '1000')
		if(!res.ok)
			return attrData
		end
		if(res.SAPreturn)
			dynamic __v = res.SAPreturn
			dynamic ___v = Date.StringToDate(__v, "%d.%m.%Y")
			attrData.fData.(key).Values[ 1 ].(iDaID).Values = { ___v }
		end
		return attrData
	end
	
	function dynamic updateReferenceByFI(object prgCtx, dynamic attrData, Integer categoryID = 0, Integer attrID = 0)
		
		Assoc	settings = $KPOFIN.Utils.getSettings(prgCtx)
		integer catID = settings.FinanceInvoicesCategoryID,
				pYaID = settings.PostingYearAttributeID,
				FIaID = settings.FIAttributeID,
				rFaID = settings.ReferenceAttributeID
		list key, keys = assoc.keys(attrData.fData)
		boolean found = false
		for key in keys 
			if(key[ 1 ] == catID)
				found = true
				break
			end
		end
		if(!found)
			return attrData
		end
		
		dynamic pYVal = attrData.fData.(key).Values[1].(pYaID).Values[ 1 ]
		dynamic fiVal = attrData.fData.(key).Values[1].(FIaID).Values[ 1 ]
		
		string sqlStr = str.format("select Attr_Year from KPO_FIN_InvoiceYears where Attr_RecordID = %1", pYVal)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if(!res.ok || length(res.data) == 0)
			return attrData
		end
		
		string pYStr = res.data[ 1 ].Attr_Year
		if!(isDefined(pYStr) && pYStr != "" && fiVal)
			return attrData
		end
		
		res = $KPOFIN.Utils.getRefSAPRFC(prgCtx, \
			"ZF_FI117_GET_INVOICE_REF", \
			str.string(pYStr), \
			str.string(fiVal), '1000')
		if(!res.ok)
			return attrData
		end
		if(res.SAPreturn)
			dynamic __v = res.SAPreturn
			attrData.fData.(key).Values[ 1 ].(rFaID).Values = { __v }
		end
		return attrData
	end
	
	function dynamic fill_Fin_Invoice_ClearingDocument(object prgCtx, dynamic attrData, Integer catID = 0, Integer attrID = 0)
		
		Assoc	settings = $KPOFIN.Utils.getSettings(prgCtx)

		integer fiAttrID = settings.FIAttributeID,
				pYAttrID = settings.PostingYearAttributeID
		
		list key, keys = assoc.keys(attrData.fData)
		boolean found = false
		for key in keys
			
			if(key[ 1 ] == catID)
				found = true
				break
			end
		end
		if(!found)
			return attrData
		end
		
		dynamic fiVal = attrData.fData.(key).Values[1].(fiAttrID).Values[ 1 ]
		dynamic pYVal = attrData.fData.(key).Values[1].(pYAttrID).Values[ 1 ]
		String sqlPyVal = str.format("select * from [KPO_FIN_InvoiceYears] where Attr_RecordID = %1", pYVal)
		Assoc 	resPy = $SSCommon.Utils.execSQL(prgCtx, this, sqlPyVal)
		if (!resPy.ok || length(resPy.data)<=0)
			
			return attrData
		end
		pYVal = resPy.data[1].Attr_Year
		
		if !(fiVal && pYVal)
			
			return attrData
		end
		
		assoc sapRes = $kpofin.Utils.getSAPDataByFI(prgCtx, fiVal, pYVal)
		
		if (!sapRes.ok)
			return attrData
		end
		String newVal = ""
		if (length(sapRes.SAPreturn) > 0)
			
			record sapData = sapRes.SAPreturn[1]
			if (isFeature(sapData, 'AUGBL'))
				
				string strClearingDocument = sapData.AUGBL
				newVal = strClearingDocument
				attrData.fData.(key).Values[1].(attrID).Values[ 1 ] = newVal
			end
		end
		
		return attrData
	end
	
	function dynamic fill_Fin_Invoice_ClearingAmounts(object prgCtx, dynamic attrData, Integer catID = 0, Integer attrID = 0)
		
		Assoc	settings = $KPOFIN.Utils.getSettings(prgCtx)

		integer fiAttrID = settings.FIAttributeID,
				pYAttrID = settings.PostingYearAttributeID
		
		list key, keys = assoc.keys(attrData.fData)
		boolean found = false
		for key in keys
			
			if(key[ 1 ] == catID)
				found = true
				break
			end
		end
		if(!found)
			return attrData
		end
		
		dynamic fiVal = attrData.fData.(key).Values[1].(fiAttrID).Values[ 1 ]
		dynamic pYVal = attrData.fData.(key).Values[1].(pYAttrID).Values[ 1 ]
		String sqlPyVal = str.format("select * from [KPO_FIN_InvoiceYears] where Attr_RecordID = %1", pYVal)
		Assoc 	resPy = $SSCommon.Utils.execSQL(prgCtx, this, sqlPyVal)
		if (!resPy.ok || length(resPy.data)<=0)
			
			return attrData
		end
		pYVal = resPy.data[1].Attr_Year
		
		if !(fiVal && pYVal)
			
			return attrData
		end
		
		assoc sapRes = $kpofin.Utils.getSAPDataByFI(prgCtx, fiVal, pYVal)
		
		if (!sapRes.ok)
			return attrData
		end
		
		if (length(sapRes.SAPreturn) > 0)
			
			record sapData = sapRes.SAPreturn[1]
			if (isFeature(sapData, 'WRBTR'))
				
				dynamic amountTR = sapData.WRBTR
				attrData.fData.(key).Values[1].(settings.ClearingAmountTRAttributeID).Values[ 1 ] = amountTR
			end
			if (isFeature(sapData, 'DMBTR'))
				
				dynamic amountBE = sapData.DMBTR
				attrData.fData.(key).Values[1].(settings.ClearingAmountBEAttributeID).Values[ 1 ] = amountBE
			end
		end
		
		return attrData
	end
	
	function dynamic fixHR_KPO_HR_E_Jobs(object prgCtx, dynamic attrData, Integer categoryID = 0, Integer attrID = 0)
		
		integer catID = 26601923
				attrID = 23
		
		list key, keys = assoc.keys(attrData.fData)
		boolean found = false
		for key in keys
			
			if(key[ 1 ] == catID)
				
				found = true
				break
			end
		end
		if(!found)
			return attrData
		end
		
		dynamic val = attrData.fData.(key).Values[1].(attrID).Values[ 1 ]
		integer newVal = val
		String selectStmt = Str.Format("select Attr_RecordID from %1 where Attr_SapKey = N'%2'", "KPO_HR_E_Jobs", newVal)
		Assoc 	res = $SSCommon.Utils.execSQL(prgCtx, this, selectStmt)
		if res.ok && length(res.data) > 0
			
			newVal = res.data[ 1 ].Attr_RecordID
		end
		
		attrData.fData.(key).Values[1].(attrID).Values[ 1 ] = newVal
		return attrData
	end
	
	function addLog(Object prgCtx, nodeID, string _type, boolean status, string errMsg, String queuiId = undefined)
		string sqlStr = " insert into [update_categories_history_tmp] ([DataID], [QueueID], [Type], [Status], [ErrMsg]) values (%1, %2, N'%3', %4, N'%5')"
		sqlStr = str.format(sqlStr, nodeID, (queuiId)?queuiId:'NULL', _type, (status)?1:0, errMsg)
		$SSCommon.Utils.execSQL(prgCtx, this, sqlStr, true)
	end
end