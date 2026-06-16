package KPOFIN::NodeCallbacks::MoveInvoice

public object MoveInvoice inherits KPOFIN::NodeCallbacks::MoveInvoice::MoveInvoiceTravelRequest
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = { 144 }
	/*
	Tracking the status of attributes.
	Logical binding check.
	Checking the "Status" attribute.
	Moving an "invoice" along the hierarchy.
	*/
	override function Assoc CBCategoriesUpdatePost(\
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context)
		
		if dapiCtx.fSession.Login.UserID == 34901641//Test1
			
			return assoc{"ok":true, "errMsg":"", "ApiError":""}
		end
		
		// Alas we have to read other nodes whatever permission absence.
		// That's why we, unfortunately, forced take Admin context.
		object orignPrgCtx = dapiCtx.fPrgCtx
		object prgCtx = $sscommon.Utils.getAdminPrgCtxProxy(orignPrgCtx)
				
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		dynamic	trSettings = $KPOFIN.TRUtils.getSettings(prgCtx)
		
		boolean	go = .availabilityDocCheck(prgCtx, node, settings)
		
		if (!go)
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		if (isFeature(updateInfo, 'upgradedCategories') && \
			length(updateInfo.upgradedCategories) > 0 && \
			updateInfo.upgradedCategories[1].OldVersionNum > 0 && \
			updateInfo.upgradedCategories[1].NewVersionNum > 0 && \ 
			updateInfo.upgradedCategories[1].OldVersionNum != updateInfo.upgradedCategories[1].NewVersionNum)
			
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		if (DAPI.NODE_NOT_RESERVED != node.pReserved && $LLIAPI.NodeUtil.UnreservableByID(prgCtx.DSession(), node.pReservedBy))
			
			return assoc{ "ok" : false, "errMsg" : "Document is reserved. Please unreserve to proceed."}
		end
		
		// get logical parent (Accountants, Departments, Registrators, General accountants, APM)
		string	logicalParent = .getLogicalParent(prgCtx, node.pID, settings, trSettings)
		assoc	res = .doCommonLogic(prgCtx, settings, node, updateInfo)
		if !res.ok
			return res
		end
		
		object	llNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
		Assoc right
		for right in llnode.NodeRightsGet(node).Rights
			
			if(right.PermType == DAPI.PERMTYPE_USER)
				
				if(right.RightID > 0)
					
					llnode.NodeRightRemove(node, DAPI.PERMTYPE_USER)
				end
				
				break
			end
		end
		
		boolean isSapEvent = .checkIsSapEvent(prgCtx, node.pID)
		if (isSapEvent && settings.withOutRestriction)
			
			res = .doTravelRequestLogicWithoutRestriction(prgCtx, settings, trSettings, node, updateInfo, logicalParent)
		else
			switch (logicalParent)
				
				case 'Accountant'
					
					res = .doAccountantsLogic(prgCtx, settings, node, updateInfo, logicalParent)
				end
				case 'User' // Departments
					
					res = .doDeparmentsLogic(prgCtx, settings, node, updateInfo, logicalParent)
				end
				case 'Registrator'
					
					res = .doRegistratorsLogic(prgCtx, settings, node, updateInfo, logicalParent)
				end
				case 'For posting' // General accountants
					
					res = .doGeneralAccountantsLogic(prgCtx, settings, node, updateInfo, logicalParent)
				end
				case 'For Approval' //SH
					
					res = .doSHLogic(prgCtx, settings, node, updateInfo, logicalParent)
				end
				case 'APM' //APM
					
					res = .doAPMLogic(prgCtx, settings, node, updateInfo, logicalParent)
				end
				case 'Treasury'
					
					res = .doTreasuryLogic(prgCtx, settings, node, updateInfo, logicalParent)
				end
				case 'Archive'
					
					res = .doArchiveLogic(prgCtx, settings, node, updateInfo, logicalParent)
				end
				case 'TrRequest'
					
					res = .doTravelRequestLogic(prgCtx, settings, trSettings, node, updateInfo, logicalParent)
				end
			end
		end
		
		if !res.ok
			
			return res
		end
		
		//put record to audit
		.putRecordToAudit(prgCtx, orignPrgCtx, updateInfo, settings, node)
		
		if (settings.runFinStructureJob)
			
			// Run jon for update Fin structure (Start)
			assoc r = assoc{ "DataID" : node.pID }
			$DistributedAgent.MapReducePkg.Map(prgCtx, "KPOFIN_UpdateFinStructureJob", r)
		end
		// Run jon for update Fin structure (Finish)
		return res
	end
	
	function void putRecordToAudit(object prgCtx, object orignPrgCtx, assoc updateInfo, assoc settings, dynamic node)
		string _v = ""
		//assoc statusAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
		//	prgCtx,
		//	node.pID, settings.FinanceInvoicesCategoryID,
		//	settings.StatusAttributeID)
		assoc res
		if(isDefined(updateInfo) \
			&& isFeature(updateInfo, 'attrData') \
			&& isFeature(updateInfo.attrData, 'fData') \
			&& isDefined(updateInfo.attrData.fData))
			
			list catKey = assoc.keys(updateInfo.attrData.fData)
			
			if(length(catKey) > 0 && Type(catKey[1])== ListType && isDefined(settings.StatusAttributeID))
				
				dynamic _cat = updateInfo.attrData.fData.(catKey[ 1 ])
				integer statusID = _cat.Values[ 1 ].(settings.StatusAttributeID).Values[ 1 ]
				
				//if(statusAttrData.ok && length(statusAttrData.value) > 0)
				//	statusID = statusAttrData.value[1]
					dynamic _key = assoc.keys(updateInfo.attrData.fDefinitions)
					dynamic def  
					for def in updateInfo.attrData.fDefinitions.(_key[ 1 ]).children
						if(def.ID == settings.StatusAttributeID)
							break
						end
					end
					if(isDefined(def) && statusID)
						string sqlGetField = "select [%1] from [%2] where [%3]=%4"
						sqlGetField = str.format(	sqlGetField,
													def.DictionaryDisplayFieldName,
													def.DictionaryTableName,
													def.CurrentPrimaryKey,
													statusID)
						res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetField, false)
						if(res.ok && length(res.data) > 0)
							_v = res.data[1].(def.DictionaryDisplayFieldName)
						end
					end
				//end
				
				$KPOFIN.AuditUtils.putToAudit(orignPrgCtx, node, _v,
						settings, "status attribute changed", 1)
			end
		end
	end
	
	function Boolean checkIsSapEvent(Object prgCtx, Integer nodeId)
		
		string sqlCheck =	"select DataID from [KPO_FIN_Audit] where DataID = %1 and [EventDate] >  DATEADD(SECOND, -40, GETDATE())"
		sqlCheck = str.format(sqlCheck, nodeId)
		Assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlCheck, false)
		if (res.ok && Length(res.data) > 0)
			return true
		end
		
		return false
	end
	
	override function Assoc CBDeletePre(
		DAPINODE		node,
		Dynamic			deleteInfo		= UNDEFINED,
		Dynamic			context			= UNDEFINED )
		
		object prgCtx = deleteInfo.dapiCtx.fPrgCtx// $sscommon.Utils.getAdminPrgCtx()
		
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		boolean	go = .availabilityDocCheck(prgCtx, node, settings)
		
		if (!go)
			return Assoc{"ok":true, "ReallyDelete":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		
		String sd1 = str.format("delete from KPO_FIN_DTreeCore where DataID=%1", node.pID)
		String sd2 = str.format("delete from KPO_FIN_LLAttrData where DataID=%1", node.pID)
		$SSCOMMON.Utils.execSQL(prgCtx, this, sd1, false)
		$SSCOMMON.Utils.execSQL(prgCtx, this, sd2, false)
		
		return Assoc{"ok":true, "ReallyDelete":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
	end
end