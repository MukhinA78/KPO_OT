package KPOFIN::NodeCallbacks::MoveInvoice

public object MoveInvoiceDo inherits KPOFIN::NodeCallbacks::MoveInvoice::MoveInvoiceCheck
	
	function assoc doAccountantsLogic(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		Dynamic res
		boolean go = .checkAccountantsLogic(settings, updateInfo)
		if (!go)
			
			return assoc{"ok":true, "errMsg": ""}
		end
		// rename compaund document
		assoc ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
		if (!ch.proceed)
			
			return assoc{"ok":true, "errMsg": ""}
		end
		
		string threeLevelFolderName = .getThreeLevelFolderName(prgCtx, settings, node.pID)
		switch(threeLevelFolderName)
			
			case 'Travel Offset'
				if (ch.status == settings.StatusToRecieved)
					
					return .doTreasuryLogicToArchive(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.AdvanceRejected)
					
					echo("AdvanceRejected")
					return .doAccountantsLogicToTRRejected(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusToTreasury)
					
					list catKeys = Assoc.Keys(updateInfo.attrData.fData)
					dynamic catKey = catKeys[1]
					assoc valuesData = updateInfo.attrData.fData.(catKey)
					dynamic attrDataValues = valuesData.Values[ 1 ]
					$KPOFIN.CallBackUtils.setAttrFromSAP(prgCtx, node, settings, attrDataValues, updateInfo)
					
					integer accountant = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.AccountantAttributeID)[1]
					integer senioraccountant = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID)[1]
					integer sectionhead = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID)[1]
					
					if (accountant && !senioraccountant && !sectionhead)
						
						assoc sashres = $KPOFIN.Utils.getSAandSHbyAccountant(prgCtx, accountant)
						if sashres.ok && IsDefined(sashres.data)
							
							$SSCOMMON.Utils.SetAttrValue(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID, sashres.data.SeniorAcc)
							$SSCOMMON.Utils.SetAttrValue(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID, sashres.data.SectionHead)
							object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
							llnode.NodeCategoriesUpdate(node, updateInfo.attrData)
						end
					end
					
					return .doAccTravelLogicToTreasury(prgCtx, settings, node, updateInfo, logicalParent)
				end
			end
			
			case 'New Invoice', 'Returned from Treasury'
				
				if (ch.status == settings.StatusAddSupporting)
					
					res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
					if (!res.ok)
						return res
					end
					return .doAccountantsLogicToUser(prgCtx, settings, node, updateInfo, res.DepartmentID, logicalParent)
				elseif (ch.status == settings.AdvanceRejected)
					
					echo("AdvanceRejected")
					return .doAccountantsLogicToTRRejected(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForPosting)
					// I know it is incorrect to call this method "...AddSupporting",
					// but the logic of renaming is exactly the same
					res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
					if (!res.ok)
						return res
					end
					
					return .doAccountantsLogicForPosting(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusProblemInvoice)
					// I know it is incorrect to call this method "...AddSupporting",
					// but the logic of renaming is exactly the same
					res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
					if (!res.ok)
						return res
					end
					
					return .doAccountantsLogicToProblemInvoice(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusInProcess)
					// I know it is incorrect to call this method "...AddSupporting",
					// but the logic of renaming is exactly the same
					res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
					if (!res.ok)
						return res
					end
					
					return .doAccountantsLogicToInProcess(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForApproval)
					return .doGeneralAccountantsLogicForApproval(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusToTreasury)
					
					list catKeys = Assoc.Keys(updateInfo.attrData.fData)
					dynamic catKey = catKeys[1]
					assoc valuesData = updateInfo.attrData.fData.(catKey)
					dynamic attrDataValues = valuesData.Values[ 1 ]
					$KPOFIN.CallBackUtils.setAttrFromSAP(prgCtx, node, settings, attrDataValues, updateInfo)
					
					integer accountant = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.AccountantAttributeID)[1]
					integer senioraccountant = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID)[1]
					integer sectionhead = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID)[1]
					
					if (accountant && !senioraccountant && !sectionhead)
						assoc sashres = $KPOFIN.Utils.getSAandSHbyAccountant(prgCtx, accountant)
						if sashres.ok && IsDefined(sashres.data)
							
							$SSCOMMON.Utils.SetAttrValue(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID, sashres.data.SeniorAcc)
							$SSCOMMON.Utils.SetAttrValue(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID, sashres.data.SectionHead)
							object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
							llnode.NodeCategoriesUpdate(node, updateInfo.attrData)
						end
					end
					
					return .doAccTravelLogicToTreasury(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.ToTravelOffset)
					
					return .doLogicToTravelOffset(prgCtx, settings, node, updateInfo, logicalParent)
				end
			end
			case 'MoA Checked'
				
				if (ch.status == settings.StatusForPosting)
					return .doAccountantsLogicForPosting(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.AdvanceRejected)
					
					echo("AdvanceRejected")
					return .doAccountantsLogicToTRRejected(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusProblemInvoice)
					return .doAccountantsLogicToProblemInvoice(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusInProcess)
					return .doAccountantsLogicToInProcess(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status ==settings.StatusAddSupporting)
					res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
					if (!res.ok)
						return res
					end
					
					return .doAccountantsLogicToUser(prgCtx, settings, node, updateInfo, res.DepartmentID, logicalParent)
				end
			end
			case 'Problem invoice'
				
				if (ch.status == settings.StatusAddSupporting)
					res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
					if (!res.ok)
						return res
					end
					
					return .doAccountantsLogicToUser(prgCtx, settings, node, updateInfo, res.DepartmentID, logicalParent)
				elseif (ch.status == settings.AdvanceRejected)
					
					echo("AdvanceRejected")
					return .doAccountantsLogicToTRRejected(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForPosting)
					return .doAccountantsLogicForPosting(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForApproval)
					return .doGeneralAccountantsLogicForApproval(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusToAPM)
					return .doSHLogicToAPM(prgCtx, settings, node, updateInfo, logicalParent)
				end
			end
			case 'Return for correction'
				
				if (ch.status == settings.StatusAddSupporting)
					res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
					if (!res.ok)
						return res
					end
					
					return .doAccountantsLogicToUser(prgCtx, settings, node, updateInfo, res.DepartmentID, logicalParent)
				elseif (ch.status == settings.AdvanceRejected)
					
					echo("AdvanceRejected")
					return .doAccountantsLogicToTRRejected(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForPosting)
					return .doAccountantsLogicForPosting(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForApproval)
					return .doGeneralAccountantsLogicForApproval(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusToAPM)
					return .doSHLogicToAPM(prgCtx, settings, node, updateInfo, logicalParent)
				end
			end
			case 'In process'
				
				if (ch.status == settings.StatusAddSupporting)
					res = $KPOFIN.CallBackUtils.renameCompaundOnAddSupporting(prgCtx, settings, node, updateInfo)
					if (!res.ok)
						return res
					end
					
					return .doAccountantsLogicToUser(prgCtx, settings, node, updateInfo, res.DepartmentID, logicalParent)
				elseif (ch.status == settings.AdvanceRejected)
					
					echo("AdvanceRejected")
					return .doAccountantsLogicToTRRejected(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForPosting)
					return .doAccountantsLogicForPosting(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForApproval)
					return .doGeneralAccountantsLogicForApproval(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusToAPM)
					return .doSHLogicToAPM(prgCtx, settings, node, updateInfo, logicalParent)
				end
			end
		end
		
		return assoc{"ok":true, "errMsg": ""}
	end
	
	function assoc doDeparmentsLogic(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		dynamic FCApprovalSettings = $kpofin.Utils.getFCApprovalSettings(prgCtx)
		
		if IsError(FCApprovalSettings) || IsUnDefined(FCApprovalSettings)
			
			return assoc{"ok" : false, "errMsg":"Incorrect settings."}
		end
		
		if !IsFeature(FCApprovalSettings, 'FinanceFCMemorandumClassificationID') || IsUnDefined(FCApprovalSettings.FinanceFCMemorandumClassificationID)
			
			return assoc{"ok" : false, "errMsg":"Incorrect settings."}
		end
		
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications(prgCtx, node, true)
		if (!nodeClssifications.ok)
			
			return assoc{"ok" : false, "errMsg":"Get classifications error: " + nodeClssifications.errMsg}
		end
		
		Dynamic	cl
		boolean isMemo = false
		for cl in nodeClssifications.data
			
			if (cl.pID == FCApprovalSettings.FinanceFCMemorandumClassificationID)
				isMemo = true
				assoc ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
				if (ch.proceed && ch.status && ch.status != settings.StatusNewInvoice)
					return assoc{"ok" : false, "errMsg":"Changing of status attribute is not allowed in this case (for memorandums)."}
				end
			end
		end
		
		boolean go
		// check reserved
		integer parentID = node.pParentID
		string sqlStr = str.format("select DataID from DTree where ParentID = %1 and Deleted = 0", parentID)
		dynamic res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok)
			return res
		end
		if (res.ok && length(res.data) > 0)
			integer i
			for(i = 1; i<=length(res.data); i+=1)
				integer chNodeID = res.data[1].DataID
				dapinode chNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, chNodeID)
				if (chNode.pReserved)
					return assoc{"ok":false, "errMsg":"One or more documents are reserved. Unreserve and return."}
				end
			end
		end
		
		go = .checkDepartmentsLogic(settings, updateInfo)
		if (!go)
			return assoc{"ok":true, "errMsg": ""}
		end
		// change User
		assoc ch = $KPOFIN.CallBackUtils.checkDepartment(prgCtx, settings, node, updateInfo)
		if (ch.proceed && ch.department)
			integer DepartmentID = ch.department
			
			// move to new department
			
			res = $KPOFIN.Utils.getDepartmentFolder(prgCtx, DepartmentID, settings, settings.invDepartmentsParentID)
			if (!res.ok)
				
				return res
			end
			integer dstNodeID = res.node.pID
			if (isMemo)
				
				res = $KPOFIN.Utils.getChildFolderByName($SSCOMMON.Utils.getAdminPrgCtx(), res.node.pID, FCApprovalSettings.folderNameForDepartmentFCAMemorandum)
				if (!res.ok)
					return res
				end
				dstNodeID = res.node.pID
			end
			// move node
			return $KPOFin.Utils.nodeMoveByAdmin(
				settings,
				updateInfo,
				logicalParent,
				node.pID, 
				dstNodeID, prgCtx)
		end
		//
		ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
		if (!ch.proceed)
			
			return assoc{"ok":true, "errMsg": ""}
		end
		
		if (ch.status == settings.StatusFromUser)
			string _sqlCheck = str.format("select t.Name, t.DataID from DTreeAncestors a left join DTree t on t.DataID = a.AncestorID where a.DataID = %1 and t.Name = N'%2'", node.pID, FCApprovalSettings.folderNameForDepartmentFCAMemorandum)
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, _sqlCheck)
			if (res.ok && length(res.data) > 0)
				
				return assoc{"ok":true, "errMsg": ""}
			end
			return .doDepartmentsLogicFromUser(prgCtx, settings, node, updateInfo, logicalParent)
		end
		
		return assoc{"ok":true, "errMsg": ""}
	end
	
	function assoc doRegistratorsLogic(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		boolean go = .checkRegistratorsLogic(settings, updateInfo)
		if (!go)
			return assoc{"ok":true, "errMsg": ""}
		end
		assoc ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
		if (!ch.proceed)
			return assoc{"ok":true, "errMsg": ""}
		end
		
		string twoLevelFolderName = .getTwoLevelFolderName(prgCtx, settings, node.pID)
		
		switch(twoLevelFolderName)
			case 'New Invoice'
				if (ch.status == settings.StatusNewInvoice)
					return .doRegistratorsLogicNewInvoice(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForApproval)
					return .doGeneralAccountantsLogicForApproval(prgCtx, settings, node, updateInfo, logicalParent, false)
				elseif (ch.status == settings.StatusForPosting)
					return .doAccountantsLogicForPosting(prgCtx, settings, node, updateInfo, logicalParent, false)
				end
			end
			case 'Memo from UD'
				if (ch.status == settings.StatusNewInvoice)
					return .doRegistratorsLogicNewInvoice(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusForApproval)
					return .doGeneralAccountantsLogicForApproval(prgCtx, settings, node, updateInfo, logicalParent, false)
				elseif (ch.status == settings.StatusForPosting)
					return .doAccountantsLogicForPosting(prgCtx, settings, node, updateInfo, logicalParent, false)
				end
			end
			case 'From User'
				if (ch.status == settings.StatusForApproval)
					return .doGeneralAccountantsLogicForApproval(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusMoAchecked)
					return .doRegistratorsLogicMoAchecked(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusAddSupporting)
					
					list catKeys = Assoc.Keys(updateInfo.attrData.fData)
					dynamic catKey = catKeys[1]
					assoc valuesData = updateInfo.attrData.fData.(catKey)
					dynamic attrDataValues = valuesData.Values[ 1 ]
					integer DepartmentID = attrDataValues.(settings.DepartmentCodeAttributeID).Values[ 1 ]
					return .doAccountantsLogicToUser(prgCtx, settings, node, updateInfo, DepartmentID, logicalParent)
					/*
					res = .doAccountantsLogicToUser(prgCtx, settings, node, updateInfo, DepartmentID, logicalParent)
					if (!res.ok)
						return res
					end
					return .setAttrFromSAP(prgCtx, node, settings, attrDataValues, updateInfo)
					* */
				end
			end
			case 'Returned from Archive'
				if (ch.status == settings.StatusToRecieved)
					return .doTreasuryLogicToArchive(prgCtx, settings, node, updateInfo, logicalParent)
				end
			end
		end
		return assoc{"ok":true, "errMsg": ""}
	end
	
	function assoc doTreasuryLogic(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		boolean go = .checkTreasuryLogic(settings, updateInfo)
		if (!go)
			return assoc{"ok":true, "errMsg": ""}
		end
		assoc ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
		if (!ch.proceed)
			return assoc{"ok":true, "errMsg": ""}
		end
		
		assoc FIData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx,
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.FIAttributeID)
		
		string FIValue = ''
		if (FIData.ok && isDefined(FIData.value[ 1 ]))
			FIValue = FIData.value[ 1 ]
		end
		
		boolean is17 = false//, is68 = false
		if (FIValue[:2] == '17')
			is17 = true
		end
		
		assoc InvTypeData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx,
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.InvoicesTypeAttributeID)
		
		Integer InvTypeValue
		if (InvTypeData.ok && isDefined(InvTypeData.value[ 1 ]))
			InvTypeValue = InvTypeData.value[ 1 ]
		end
		
		boolean isTR = false
		
		if (InvTypeValue == settings.InvoicesTypeTravelRequestValue)	
			isTR = true
		end
		
		if (ch.status == settings.StatusToRecieved) // to archive	
			if (is17 && isTR)
				return assoc{"ok":false, "errMsg": "Sorry, You can't send this document to archive before FI came 68."}
			end
			return .doTreasuryLogicToArchive(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.StatusReturnToAP) // return to AP
			
			return .doTreasuryLogicForCorrection(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.ToTravelRequestStore) // return to Travel Request Store
			
			return .doTreasuryLogicToTravelRequest(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.AdvanceRejected)
			
			return .doAccountantsLogicToTRRejected(prgCtx, settings, node, updateInfo, logicalParent)
		end
		
		return assoc{"ok":true, "errMsg": ""}
	end
	
	function assoc doArchiveLogic(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		boolean go = .checkArchiveLogic(settings, updateInfo)
		if (!go)
			return assoc{"ok":true, "errMsg": ""}
		end
		assoc ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
		if (!ch.proceed)
			return assoc{"ok":true, "errMsg": ""}
		end
		
		string twoLevelFolderName = .getTwoLevelFolderName(prgCtx, settings, node.pID)
		
		switch(twoLevelFolderName)
			case 'Received'
				if (ch.status == settings.StatusToArchive) // completed
					return .doArchiveLogicCompleted(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusReturnToRegistrator) // return to registrator
					return .doArchiveLogicForCorrection(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusToTreasury)
					return .doAPMLogicToTreasury(prgCtx, settings, node, updateInfo, logicalParent)
				end
			end
			case 'Archived'
				if (ch.status == settings.StatusToTreasury)
					return .doAPMLogicToTreasury(prgCtx, settings, node, updateInfo, logicalParent)
				elseif (ch.status == settings.StatusReturnToRegistrator) // return to registrator
					return .doArchiveLogicForCorrection(prgCtx, settings, node, updateInfo, logicalParent)
				end
			end
		end
		return assoc{"ok":true, "errMsg": ""}
	end
	
	function assoc doGeneralAccountantsLogic(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		Dynamic res
		boolean go = .checkGeneralAccountantsLogic(settings, updateInfo)
		if (!go)
			return assoc{"ok":true, "errMsg": ""}
		end
		assoc ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
		if (!ch.proceed)
			return assoc{"ok":true, "errMsg": ""}
		end
		
		if (ch.status == settings.StatusForApproval)
			return .doGeneralAccountantsLogicForApproval(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.AdvanceRejected)
			
			echo("AdvanceRejected")
			return .doAccountantsLogicToTRRejected(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.StatusReturnedForCorrection)
			return .doGeneralAccountantsLogicReturnForCorrection(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.StatusToAPM)
			return .doSHLogicToAPM(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.StatusToTreasury)
			list catKeys = Assoc.Keys(updateInfo.attrData.fData)
			dynamic catKey = catKeys[1]
			assoc valuesData = updateInfo.attrData.fData.(catKey)
			dynamic attrDataValues = valuesData.Values[ 1 ]
			$KPOFIN.CallBackUtils.setAttrFromSAP(prgCtx, node, settings, attrDataValues, updateInfo)
			
			integer accountant = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.AccountantAttributeID)[1]
			integer senioraccountant = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID)[1]
			integer sectionhead = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID)[1]
					
			if (accountant && !senioraccountant && !sectionhead)
				assoc sashres = $KPOFIN.Utils.getSAandSHbyAccountant(prgCtx, accountant)
				if sashres.ok && IsDefined(sashres.data)
					
					$SSCOMMON.Utils.SetAttrValue(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID, sashres.data.SeniorAcc)
					$SSCOMMON.Utils.SetAttrValue(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID, sashres.data.SectionHead)
					object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
					llnode.NodeCategoriesUpdate(node, updateInfo.attrData)
				end
			end
			
			return .doAPMLogicToTreasury(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.StatusAddSupporting)
			list catKeys = Assoc.Keys(updateInfo.attrData.fData)
			dynamic catKey = catKeys[1]
			assoc valuesData = updateInfo.attrData.fData.(catKey)
			dynamic attrDataValues = valuesData.Values[ 1 ]
			integer DepartmentID = attrDataValues.(settings.DepartmentCodeAttributeID).Values[ 1 ]
			res = .doAccountantsLogicToUser(prgCtx, settings, node, updateInfo, DepartmentID, logicalParent)
			if (!res.ok)
				return res
			end
			return $KPOFIN.CallBackUtils.setAttrFromSAP(prgCtx, node, settings, attrDataValues, updateInfo)
		end
		return assoc{"ok":true, "errMsg": ""}
	end
	
	function assoc doSHLogic(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		boolean go = .checkSHLogic(settings, updateInfo)
		if (!go)
			return assoc{"ok":true, "errMsg": ""}
		end
		assoc ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
		if (!ch.proceed)
			return assoc{"ok":true, "errMsg": ""}
		end
		
		if (ch.status == settings.StatusToAPM)
			return .doSHLogicToAPM(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.StatusReturnedForCorrection)
			return .doSHLogicReturnForCorrection(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.StatusToTreasury)
			return .doAPMLogicToTreasury(prgCtx, settings, node, updateInfo, logicalParent)
		elseif (ch.status == settings.StatusToRecieved)
			return .doLogicToArchive(prgCtx, settings, node, updateInfo, logicalParent)
		end
		return assoc{"ok":true, "errMsg": ""}
	end
	
	function assoc doAPMLogic(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		boolean go = .checkAPMLogic(settings, updateInfo)
		if (!go)
			return assoc{"ok":true, "errMsg": ""}
		end
		assoc ch = $KPOFIN.CallBackUtils.checkStatus(prgCtx, settings, node, updateInfo)
		if (!ch.proceed)
			return assoc{"ok":true, "errMsg": ""}
		end
		
		if (ch.status == settings.StatusToTreasury)
			return .doAPMLogicToTreasury(prgCtx, settings, node, updateInfo, logicalParent)
		end
		if (ch.status == settings.StatusToRecieved)
			// the same logic as treasury to archive-received-currency
			return .doTreasuryLogicToArchive(prgCtx, settings, node, updateInfo, logicalParent)
		end
		if (ch.status == settings.StatusReturnedForCorrection)
			.doSHLogicReturnForCorrection(prgCtx, settings, node, updateInfo, logicalParent)
		end
		return assoc{"ok":true, "errMsg": ""}
	end
	
	function assoc doCommonLogic(object prgCtx, assoc settings, dapinode node, assoc updateInfo)
		// Update parent (Compound) attributes
		dapinode compoundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID)
		if (isUndefined(compoundNode) || isError(compoundNode))
			return assoc{"ok":false, "errMsg": "Cannot get compound node"}
		end
		
		if compoundNode.pSubType != 136
			return assoc{"ok":false, "errMsg": "The document is not located inside the compound"}
		end
		
		object llcompoundNode = $LLIApi.LLNodeSubsystem.GetItem(compoundNode.pSubType)
		dynamic compoundData = llcompoundNode.NodeCategoriesGet(compoundNode)
		if (!compoundData.ok)
			return assoc{"ok":false, "errMsg": "Cannot get compound category data"}
		end
		
		object llnode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
		assoc nodeData = llnode.NodeCategoriesGet(node)
		
		if (!nodeData.ok)
			return assoc{"ok":false, "errMsg": "Cannot get node category data"}
		end
		
		// Check unique Year + FI
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		string FI = attrDataValues.(settings.FIAttributeID).Values[ 1 ]
		Integer postingYear = attrDataValues.(settings.PostingYearAttributeID).Values[ 1 ]
		
		if IsDefined(FI) && Length(FI) > 0 && IsDefined(postingYear) && postingYear > 0
			if !($KPOFIN.CallBackUtils.checkFIandYear(prgCtx, settings, node.pID, compoundNode.pID, FI, postingYear))
				return assoc{	"ok": false,
								"errMsg": Str.Format("Combination FI %1 and Posting Year %2 already exists in another documents",
									FI,
									$KPOFIN.CallBackUtils.getStrPostingYear(
										prgCtx,
										attrDataValues.(settings.PostingYearAttributeID).Values[ 1 ],
										updateInfo.valueChanges, settings.PostingYearAttributeID
									))}
			end
		end
		
		integer i, j
		dynamic _cat, cat
		list cKeys = Assoc.Keys(compoundData.AttrData.fData)
		for(i = 1; i<=length(cKeys); i+=1)
			_cat = cKeys[ i ]
			for(j = 1; j<=length(catKeys); j+=1)
				cat = catKeys[ j ]
				if (_cat[ 1 ] == cat[ 1 ])
					if _cat[2] < cat[2]
						compoundData.AttrData.Upgrade( _cat[ 1 ] )
					end
					compoundData.AttrData.fData.(cat) = nodeData.AttrData.fData.(cat)
				end
			end
		end
		//compoundData.AttrData.fData = nodeData.AttrData.fData
		$SSCOMMON.Utils.SetAttrValue(compoundData.AttrData, settings.FinanceInvoicesCategoryID, settings.IsInvoiceAttributeID, false)
		
		Assoc TRsettings = $KPOFIN.Utils.getTRSettings(prgCtx) 
		if IsDefined(TRsettings)
			$SSCOMMON.Utils.SetAttrValue(compoundData.AttrData, trsettings.CategoryID,	trsettings.DocumentTypeAttrID, Undefined)
		end
		if (isFeature(compoundData.AttrData, 'fData') && length(assoc.keys(compoundData.AttrData.fData)) > 0)
			llcompoundNode.NodeCategoriesUpdate (compoundNode, compoundData.AttrData)
		end
		return assoc{"ok":true, "errMsg": ""}
	end
	
	function assoc doTreasuryLogicToArchive(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		dynamic res = $KPOFIN.CallBackUtils.setAttrFromSAP(prgCtx, node, settings, attrDataValues, updateInfo)
		
		if (!res.ok)
			
			return res
		end
		
		assoc archivedFolderData
		archivedFolderData = $KPOFIN.Utils.getStatusFolder(prgCtx, settings.invArchiveParentID, settings, "Received")
		
		if (!archivedFolderData.ok)
			return assoc{"ok":false, "errMsg": "Cannot get Received folder"}
		end
		dapinode archivedNode = archivedFolderData.node
		
		//!!!!!!!!!! Clearing date check here
		assoc invoiceTypeAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx, 
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.InvoicesTypeAttributeID)
		integer invoiceTypeAttrValue
		if (invoiceTypeAttrData.ok && invoiceTypeAttrData.value[ 1 ] != undefined)
			invoiceTypeAttrValue = invoiceTypeAttrData.value[ 1 ]
		end
		
		assoc yearFolderData
		if (invoiceTypeAttrValue == settings.InvoicesTypeCorporateCardValue)
			
			yearFolderData = $KPOFIN.Utils.getYearFolder(prgCtx, node, settings, archivedNode.pID, true)
		else
			
			yearFolderData = $KPOFIN.Utils.getYearFolder(prgCtx, node, settings, archivedNode.pID)
		end
		
		if (!yearFolderData.ok)
			
			return assoc{"ok":false, "errMsg": yearFolderData.errMsg}
		end
		
		dapinode yearFolder = yearFolderData.node
		res = $KPOFIN.Utils.getCurencyFolder(prgCtx, node, settings, yearFolder.pID)
		if (!res.ok)
			return res
		end
		// move node
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID,
			res.node.pID, prgCtx)
	end
	
	function assoc doArchiveLogicCompleted(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		assoc archivedFolderData
		archivedFolderData = $KPOFIN.Utils.getStatusFolder(prgCtx, settings.invArchiveParentID, settings, "Archived")
		
		if (!archivedFolderData.ok)
			return assoc{"ok":false, "errMsg": "Cannot get Archived folder"}
		end
		dapinode archivedNode = archivedFolderData.node
		
		//!!!!!!!!!! Clearing date check here
		assoc invoiceTypeAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx, 
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.InvoicesTypeAttributeID)
		integer invoiceTypeAttrValue
		if (invoiceTypeAttrData.ok && invoiceTypeAttrData.value[ 1 ] != undefined)
			invoiceTypeAttrValue = invoiceTypeAttrData.value[ 1 ]
		end
		
		assoc yearFolderData
		if (invoiceTypeAttrValue == settings.InvoicesTypeCorporateCardValue)
			
			yearFolderData = $KPOFIN.Utils.getYearFolder(prgCtx, node, settings, archivedNode.pID, true)
		else
			
			yearFolderData = $KPOFIN.Utils.getYearFolder(prgCtx, node, settings, archivedNode.pID)
		end
		
		if (!yearFolderData.ok)
			
			return assoc{"ok":false, "errMsg": yearFolderData.errMsg}
		end
		
		if (!yearFolderData.ok)
			return assoc{"ok":false, "errMsg": yearFolderData.errMsg}
		end
		dapinode yearFolder = yearFolderData.node
		
		dynamic res = $KPOFIN.Utils.getCurencyFolder(prgCtx, node, settings, yearFolder.pID)
		if (!res.ok)
			return res
		end
		
		dapiNode curencyFolderNode = res.node
		Integer targetNodeID = res.node.pID
		
		Assoc YearAndFI = $KPOFIN.CallBackUtils.getYearAndFIFromUpdateInfo(prgCtx, settings, updateInfo)	
		// find BW
		res = $kpofin.Utils.getBW(prgCtx, YearAndFI.Year, YearAndFI.FI)
		if (!res.ok)
			//return res
			$kpofin.Logger.logWarning("MoveInvoiceDo.doArchiveLogicCompleted. NodeID: %nodeid%. %message%", assoc{'message':res.errMsg, 'nodeid':node.pID})
		end
		if IsDefined(res.value)
			Record bwRec = res.value
			if bwRec.ParentID != targetNodeID 
				// example: if posting year 2024 and clearing date in 2025 we need to move BW into 2025 folder first
				dapiNode	bwNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, bwRec.DataID)
				object llNode = $LLIAPI.LLNodeSubsystem.GetItem( bwNode.pSubType )
				//echo(DAPI.MoveNode(bwNode, curencyFolderNode))
				res = llNode.NodeMove( bwNode, curencyFolderNode )
				if( !res.ok )
					$kpofin.Logger.logError("MoveInvoiceDo.MoveBW. NodeID: %nodeid%. %message%", assoc{'message':res.errMsg, 'nodeid':bwRec.DataID})
					return res
				end	
			end
			targetNodeID = bwRec.DataID
		end
		// move node
		res = $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID,
			targetNodeID, prgCtx)
			
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		
		integer invoiceType = attrDataValues.(settings.InvoicesTypeAttributeID).Values[ 1 ]
			
		assoc sapSettings = $KPOFIN.Utils.getSAPSettings(prgCtx)
		if (res.ok && 
			invoiceType != settings.InvoicesTypeAoAValue &&
			isFeature(sapSettings, 'SAPFMDateToArchiveEnable') && 
			sapSettings.SAPFMDateToArchiveEnable && 
			isFeature(sapSettings, 'SAPFMDateToArchive'))	
			return $KPOFIN.Utils.setDateToSAPRFC(prgCtx, sapSettings.SAPFMDateToArchive, YearAndFI.Year, YearAndFI.FI, Date.Now())
		else
			return res
		end
	end
	
	function assoc doTreasuryLogicToTravelRequest(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		dynamic trSettings = $kpofin.TRUtils.getSettings(prgCtx)
		// move node
		return $KPOFin.Utils.nodeMoveByAdminToTravelStore(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			trSettings.rootfolder_ID, prgCtx)
	end
	
	function assoc doTreasuryLogicForCorrection(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		assoc accountantAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx, 
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.AccountantAttributeID)
			
		if (!accountantAttrData.ok || accountantAttrData.value[ 1 ] == undefined)
			return assoc{"ok":false, "errMsg": "The 'Accountant' field is not filled in"}
		end
		integer accountantID = accountantAttrData.value[ 1 ]
		assoc accounantFolderData = $KPOFIN.Utils.getUserFolder(prgCtx, accountantID, settings, settings.invAccountantsParentID)
		
		if (!accounantFolderData.ok)
			return accounantFolderData
		end
		assoc problemInvoiceNodeData = $KPOFIN.Utils.getFolder(prgCtx, accounantFolderData.node.pID, 'Returned from Treasury')
		if (!problemInvoiceNodeData.ok)
			return assoc{"ok":false, "errMsg": problemInvoiceNodeData.status}
		end
		// move node
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			problemInvoiceNodeData.node.pID, prgCtx)
	end
	
	function assoc doArchiveLogicForCorrection(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		assoc problemInvoiceNodeData = $KPOFIN.Utils.getFolder(prgCtx, settings.invRegistratorsParentID, 'Returned from Archive')
		if (!problemInvoiceNodeData.ok)
			return assoc{"ok":false, "errMsg": problemInvoiceNodeData.status}
		end
		// move node
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			problemInvoiceNodeData.node.pID, prgCtx)
			
	end
	
	function assoc doLogicToArchive(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		return .doTreasuryLogicToArchive(prgCtx, settings, node, updateInfo, logicalParent)
	end
	
	function assoc doAccTravelLogicToTreasury(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		Assoc trSettings = $KPOFIN.Utils.getTRSettings(prgCtx)
		if IsDefined(trSettings)
			
			assoc dtAttrValue = $PAWDATTRIBUTES.Utils.getAttrValue(
				prgCtx,
				node.pID, trsettings.CategoryID,
				trsettings.DocumentTypeAttrID)
			if!(dtAttrValue.ok && dtAttrValue.value[ 1 ])
				return assoc{"ok":true, "errMsg": ""}
			end
		end
		
		return .doAPMLogicToTreasury( prgCtx, settings, node, updateInfo, logicalParent)
	end
	
	function assoc doAPMLogicToTreasury(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		boolean go = .checkTreasuryLogic(settings, updateInfo)
		if (!go)
			return assoc{"ok":true, "errMsg": ""}
		end
		
		assoc isOffset = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx,
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.IsOffsetAttributeID)
		
		if (isOffset.ok && isOffset.value[ 1 ])
			return assoc{"ok":false, "errMsg": "The document is offset and can not be moved to Treasury"}
		end
		
		dynamic res = $KPOFIN.Utils.getCurencyFolder(prgCtx, node, settings, settings.invTreasureParentID)
		if (!res.ok)
			return res
		end
		
		
		// move node
		res = $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID,
			res.node.pID, prgCtx)
			
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		integer invoiceType = attrDataValues.(settings.InvoicesTypeAttributeID).Values[ 1 ]
					
		assoc sapSettings = $KPOFIN.Utils.getSAPSettings(prgCtx)
		.log(str.format("doAPMLogicToTreasury->Try send DateToTreasury. SAPFMDateToTreasuryEnable=%1, SAPFMDateToTreasury=%2",
			sapSettings.SAPFMDateToTreasuryEnable,
			sapSettings.SAPFMDateToTreasury))
		if (res.ok && 
			invoiceType != settings.InvoicesTypeAoAValue && 
			isFeature(sapSettings, 'SAPFMDateToTreasuryEnable') &&
			sapSettings.SAPFMDateToTreasuryEnable && 
			isFeature(sapSettings, 'SAPFMDateToTreasury'))
			Assoc YearAndFI = $KPOFIN.CallBackUtils.getYearAndFIFromUpdateInfo(prgCtx, settings, updateInfo)
			
			.log(str.format("doAPMLogicToTreasury->inputParams: Year=%1, FI=%2", YearAndFI.Year, YearAndFI.FI))
			assoc ret = $KPOFIN.Utils.setDateToSAPRFC(prgCtx, sapSettings.SAPFMDateToTreasury, YearAndFI.Year, YearAndFI.FI, Date.Now())
			.log(str.format("doAPMLogicToTreasury->result: (%1)", Str.ValueToString(ret)))
			
			String fiNumber = YearAndFI.FI
			if(Length(fiNumber) > 2)
				
				String fiType = fiNumber[1:2]
				if (fiType == "23" || fiType == "25")
					
					// Forcing a move to the archive.
					assoc archiveNode = $KPOFIN.Utils.getStatusFolder(prgCtx, settings.invArchiveParentID, settings, "Received")
					if (archiveNode.ok)
						
						$SSCOMMON.Utils.SetAttrValue(updateInfo.attrData, settings.FinanceInvoicesCategoryID, settings.StatusAttributeID, settings.StatusToRecieved)
						object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
						llnode.NodeCategoriesUpdate(node, updateInfo.attrData)
						
						res = $KPOFin.Utils.nodeMoveByAdmin(
							settings,
							updateInfo,
							logicalParent,
							node.pID,
							archiveNode.node.pID, prgCtx)
					end
				end
			end
			
			return ret
		else
			return res
		end
		
	end
	
	function assoc doAccountantsLogicToTRRejected(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		dynamic trSettings = $kpofin.TRUtils.getSettings(prgCtx)
		assoc rejectedNodeData = $KPOFIN.Utils.getFolder(prgCtx, trSettings.rootfolder_ID, 'Rejected')
		
		if (!rejectedNodeData.ok)
			return assoc{"ok":false, "errMsg": rejectedNodeData.status}
		end
		
		// move node
		return $KPOFin.Utils.nodeMoveByAdminToTravelStore(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			rejectedNodeData.node.pID, prgCtx)
			
		return assoc{"ok" : true}
	end
	
	function assoc doGeneralAccountantsLogicReturnForCorrection(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		assoc accountantAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx, 
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.AccountantAttributeID)
			
		if (!accountantAttrData.ok || accountantAttrData.value[ 1 ] == undefined)
			return assoc{"ok":false, "errMsg": "The 'Accountant' field is not filled in"}
		end
		integer accountantID = accountantAttrData.value[ 1 ]
		assoc accounantFolderData = $KPOFIN.Utils.getUserFolder(prgCtx, accountantID, settings, settings.invAccountantsParentID)
		
		if (!accounantFolderData.ok)
			return accounantFolderData
		end
		assoc problemInvoiceNodeData = $KPOFIN.Utils.getFolder(prgCtx, accounantFolderData.node.pID, 'Return for correction')
		if (!problemInvoiceNodeData.ok)
			return assoc{"ok":false, "errMsg": problemInvoiceNodeData.status}
		end
		// move node
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			problemInvoiceNodeData.node.pID, prgCtx)
		return assoc{"ok" : true}
	end
	
	function assoc doSHLogicReturnForCorrection(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		assoc accountantAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx, 
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.AccountantAttributeID)
			
		if (!accountantAttrData.ok || accountantAttrData.value[ 1 ] == undefined)
			return assoc{"ok":false, "errMsg": "The 'Accountant' field is not filled in"}
		end
		integer accountantID = accountantAttrData.value[ 1 ]
		assoc accounantFolderData = $KPOFIN.Utils.getUserFolder(prgCtx, accountantID, settings, settings.invAccountantsParentID)
		
		if (!accounantFolderData.ok)
			return accounantFolderData
		end
		assoc problemInvoiceNodeData = $KPOFIN.Utils.getFolder(prgCtx, accounantFolderData.node.pID, 'Return for correction')
		if (!problemInvoiceNodeData.ok)
			return assoc{"ok":false, "errMsg": problemInvoiceNodeData.status}
		end
		// move node
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			problemInvoiceNodeData.node.pID, prgCtx)
		return assoc{"ok" : true}
	end
	
	function assoc doAccountantsLogicToInProcess(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		assoc accountantAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx,
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.AccountantAttributeID)
			
		if (!accountantAttrData.ok || accountantAttrData.value[ 1 ] == undefined)
			return assoc{"ok":false, "errMsg": "The 'Accountant' field is not filled in"}
		end
		integer accountantID = accountantAttrData.value[ 1 ]
		assoc accounantFolderData = $KPOFIN.Utils.getUserFolder(prgCtx, accountantID, settings, settings.invAccountantsParentID)
		
		if (!accounantFolderData.ok)
			return accounantFolderData
		end
		assoc inProcessInvoiceNodeData = $KPOFIN.Utils.getFolder(prgCtx, accounantFolderData.node.pID, 'In process')
		if (!inProcessInvoiceNodeData.ok)
			return assoc{"ok":false, "errMsg": inProcessInvoiceNodeData.status}
		end
		// move node
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			inProcessInvoiceNodeData.node.pID, prgCtx)
		return assoc{"ok" : true}
	end
	
	function assoc doAccountantsLogicToProblemInvoice(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		assoc accountantAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx, 
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.AccountantAttributeID)
			
		if (!accountantAttrData.ok || accountantAttrData.value[ 1 ] == undefined)
			return assoc{"ok":false, "errMsg": "The 'Accountant' field is not filled in"}
		end
		integer accountantID = accountantAttrData.value[ 1 ]
		assoc accounantFolderData = $KPOFIN.Utils.getUserFolder(prgCtx, accountantID, settings, settings.invAccountantsParentID)
		
		if (!accounantFolderData.ok)
			return accounantFolderData
		end
		assoc problemInvoiceNodeData = $KPOFIN.Utils.getFolder(prgCtx, accounantFolderData.node.pID, 'Problem invoice')
		if (!problemInvoiceNodeData.ok)
			return assoc{"ok":false, "errMsg": problemInvoiceNodeData.status}
		end
		// move node
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			problemInvoiceNodeData.node.pID, prgCtx)
		return assoc{"ok" : true}
	end
	
	function assoc doAccountantsLogicToUser(object prgCtx, assoc settings, dapinode node, assoc updateInfo, integer DepartmentID, string logicalParent)
		
		if (isUndefined(DepartmentID))
			return assoc{"ok":false, "errMsg": "Attribute [Department code wasn't filled.]"}
		end
		dynamic res = $KPOFIN.Utils.getDepartmentFolder(prgCtx, DepartmentID, settings, settings.invDepartmentsParentID)
		if (!res.ok)
			return res
		end
		// move node
		res =  $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			res.node.pID)
		
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]	
		
		integer invoiceType = attrDataValues.(settings.InvoicesTypeAttributeID).Values[ 1 ]
		
		assoc sapSettings = $KPOFIN.Utils.getSAPSettings(prgCtx)
		if (res.ok && 
			invoiceType != settings.InvoicesTypeAoAValue && 
			isFeature(sapSettings, 'SAPFMDateAddSupportingEnable') && 
			sapSettings.SAPFMDateAddSupportingEnable && 
			isFeature(sapSettings, 'SAPFMDateAddSupporting'))
			
			Assoc YearAndFI = $KPOFIN.CallBackUtils.getYearAndFIFromUpdateInfo(prgCtx, settings, updateInfo)
			return $KPOFIN.Utils.setDateToSAPRFC(prgCtx, sapSettings.SAPFMDateAddSupporting, YearAndFI.Year, YearAndFI.FI, Date.Now())
		else
			
			return res
		end
	end
	
	function assoc doAccountantsLogicForPosting(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent, boolean callSAP = true)
		
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		
		integer	SeniorAccountantID = attrDataValues.(settings.SeniorAccountantAttributeID).Values[ 1 ]
		
		if (isUndefined(SeniorAccountantID) || SeniorAccountantID == 0)
			
			return assoc{"ok":false, "errMsg" : "Attribute 'Senior Accountant' wasn't filled."}
		end
		
		dapiNode	seniorAccountantLogicalParent = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, settings.invGeneralAccountantsParentID)
		
		dynamic res = $KPOFIN.Utils.getUserFolder(prgCtx, SeniorAccountantID, settings, seniorAccountantLogicalParent.pID)
		if (!res.ok)
			
			return res
		end
		
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			res.node.pID, prgCtx)
	end
	
	function assoc doGeneralAccountantsLogicForApproval(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent, boolean callSAP = true)
		
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		
		integer	SectionHeadID = attrDataValues.(settings.SectionHeadAttributeID).Values[ 1 ]
		
		if (isUndefined(SectionHeadID) || SectionHeadID == 0)
			return assoc{"ok":false, "errMsg" : "Attribute 'Section Head' wasn't filled."}
		end
		
		dapiNode	shLogicalParent = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, settings.invSHParentID)
		
		// Since attribute status has been changed and callback is being called only it case.
		// We can request attributes by FI and update attributes again,
		// and that action will not lead for endless recursion. 
		
		assoc res = $KPOFIN.Utils.getUserFolder(prgCtx, SectionHeadID, settings, shLogicalParent.pID)
		if (!res.ok)
			return res
		end
		
		res = $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			res.node.pID, prgCtx)
		if (callSAP)
			return  $KPOFIN.CallBackUtils.setAttrFromSAP(prgCtx, node, settings, attrDataValues, updateInfo)
		else
			return res
		end
	end
	
	function assoc doDepartmentsLogicFromUser(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		dapiNode	compaundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pPARENTID),
					registratorLogicalParent = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, settings.invRegistratorsParentID)
		if (isError(compaundNode) || isError(registratorLogicalParent))
			
			return assoc{"ok":true, "errMsg": ""}
		end
		assoc depFromUserFolderData = $KPOFIN.Utils.getStatusFolder(prgCtx, registratorLogicalParent.pID, settings, "From User")
		if (!depFromUserFolderData.ok)
			
			return assoc{"ok":true, "errMsg": ""}
		end
		
		dapinode fromUserNode = depFromUserFolderData.node
		dapiNode	departmentNode = fromUserNode
		if (isError(departmentNode))
			
			return assoc{"ok":true, "errMsg": ""}
		end
		
		Assoc res =  $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			departmentNode.pID, prgCtx)
			
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
			
		integer invoiceType = attrDataValues.(settings.InvoicesTypeAttributeID).Values[ 1 ]
			
		assoc sapSettings = $KPOFIN.Utils.getSAPSettings(prgCtx)
		if (res.ok && 
			invoiceType != settings.InvoicesTypeAoAValue && 
			isFeature(sapSettings, 'SAPFMDateFromUserEnable') && 
			sapSettings.SAPFMDateFromUserEnable && 
			isFeature(sapSettings, 'SAPFMDateFromUser'))
			
			Assoc YearAndFI = $KPOFIN.CallBackUtils.getYearAndFIFromUpdateInfo(prgCtx, settings, updateInfo)
			return $KPOFIN.Utils.setDateToSAPRFC(prgCtx, sapSettings.SAPFMDateFromUser, YearAndFI.Year, YearAndFI.FI, Date.Now())
		else
			return res
		end
	end
	
	function assoc doSHLogicToAPM(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		dapiNode	compaundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pPARENTID),
					apmLogicalParent = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, settings.invAPMParentID)
		if (isError(compaundNode) || isError(apmLogicalParent))
			return assoc{"ok":true, "errMsg": ""}
		end
		
		// Since attribute status has been changed and callback is being called only it case.
		// We can request attributes by FI and update attributes again,
		// and that action will not lead for endless recursion. 
		
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		
		assoc res = $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			apmLogicalParent.pID, prgCtx)
		
		if (!res.ok)
			return res
		end
		return $KPOFIN.CallBackUtils.setAttrFromSAP(prgCtx, node, settings, attrDataValues, updateInfo)
	end
	
	function assoc doLogicToTravelOffset(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		integer accountantID
		assoc accountantAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx, 
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.AccountantAttributeID)
			
		if (!accountantAttrData.ok || accountantAttrData.value[ 1 ] == undefined)
			return assoc{"ok":false, "errMsg": "Attribute 'Accountant' wasn't filled."}
		end
		
		accountantID = accountantAttrData.value[ 1 ]
		
		assoc accounantFolderData = $KPOFIN.Utils.getUserFolder(prgCtx, accountantID, settings, settings.invAccountantsParentID)
		
		if (!accounantFolderData.ok)
			
			return accounantFolderData
		end
		
		assoc newTravelOffsetNodeData = $KPOFIN.Utils.getFolder(prgCtx, accounantFolderData.node.pID, 'Travel Offset')
		if (!newTravelOffsetNodeData.ok)
			
			return assoc{"ok":false, "errMsg": newTravelOffsetNodeData.status}
		end
		// move node
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			newTravelOffsetNodeData.node.pID, prgCtx)
	end
	
	function assoc doLogicCancelled(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		DAPINODE parentNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													settings.invRegistratorsParentID )
		if IsError(parentNode) || IsUndefined(parentNode)
			
			return assoc{"ok":false, "errMsg": [KPOFIN_ERRORS.InvParentNotFound] + Str.String(parentNode)}
		end
		
		assoc cancelledInvoiceFolderData = $KPOFIN.Utils.getStatusFolder( prgCtx, parentNode.pID, settings, "Cancelled" )
		if (!cancelledInvoiceFolderData.ok)
			
			return assoc{"ok":false, "errMsg": "Cannot get Cancelled folder"}
		end
		
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			cancelledInvoiceFolderData.node.pID, prgCtx)
	end
	
	function assoc doRegistratorsLogicNewInvoice(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		integer accountantID
		assoc accountantAttrData = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx, 
			node.pID, settings.FinanceInvoicesCategoryID,
			settings.AccountantAttributeID)
			
		if (!accountantAttrData.ok || accountantAttrData.value[ 1 ] == undefined)
			return assoc{"ok":false, "errMsg": "Attribute 'Accountant' wasn't filled."}
		end
		
		accountantID = accountantAttrData.value[ 1 ]
		
		assoc accounantFolderData = $KPOFIN.Utils.getUserFolder(prgCtx, accountantID, settings, settings.invAccountantsParentID)
		
		if (!accounantFolderData.ok)
			return accounantFolderData
		end
		assoc newInvoiceNodeData = $KPOFIN.Utils.getFolder(prgCtx, accounantFolderData.node.pID, 'New Invoice')
		if (!newInvoiceNodeData.ok)
			return assoc{"ok":false, "errMsg": newInvoiceNodeData.status}
		end
		// move node
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			newInvoiceNodeData.node.pID, prgCtx)
	end
	
	function assoc doRegistratorsLogicMoAchecked(object prgCtx, assoc settings, dapinode node, assoc updateInfo, string logicalParent)
		
		dapiNode	compaundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pPARENTID),
					accountantLogicalParent = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, settings.invAccountantsParentID)
		if (isError(compaundNode) || isError(accountantLogicalParent))
			return assoc{"ok":true, "errMsg": ""}
		end
		
		integer	accountantID
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		accountantID = attrDataValues.(settings.AccountantAttributeID).Values[ 1 ]
		
		dynamic res = $KPOFIN.Utils.getUserFolder(prgCtx, accountantID, settings, accountantLogicalParent.pID)
		if (!res.ok)
			return res
		end
		
		assoc accMoACheckedFolderData = $KPOFIN.Utils.getStatusFolder(prgCtx, res.node.pID, settings, "MoA Checked")
		if (!accMoACheckedFolderData.ok)
			
			return assoc{"ok":true, "errMsg": ""}
		end
		
		dapinode accMoACheckedNode = accMoACheckedFolderData.node
		
		dapiNode	accountantNode = res.node
		if (isError(accountantNode))
			return assoc{"ok":true, "errMsg": ""}
		end
		
		return $KPOFin.Utils.nodeMoveByAdmin(
			settings,
			updateInfo,
			logicalParent,
			node.pID, 
			accMoACheckedNode.pID, prgCtx)
	end
end