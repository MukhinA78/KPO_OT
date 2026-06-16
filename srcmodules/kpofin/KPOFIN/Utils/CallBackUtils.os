package KPOFIN::Utils

public object CallBackUtils inherits KPOFIN::KpofinRoot
	
	function assoc setAttrFromSAP(
		object prgCtx,
		dapinode node,
		assoc settings, assoc attrDataValues,
		assoc updateInfo)
		
		node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pID)
		object llnode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
		dynamic nodeData = llnode.NodeCategoriesGet(node)
		
		dynamic attrData = nodeData.attrData
		if (!nodeData.ok)
			return assoc{"ok":false, "errMsg": "Cannot get node category data"}
		end
		string FI = attrDataValues.(settings.FIAttributeID).Values[1]
		string postingYear = .getStrPostingYear(prgCtx, attrDataValues.(settings.PostingYearAttributeID).Values[1], updateInfo.valueChanges, settings.PostingYearAttributeID)
		
		if (postingYear == '' || isUndefined(postingYear))
			return assoc{"ok":false, "errMsg":"Attribute Posting year isn't filled."}
		end
		
		assoc sapRes = $kpofin.Utils.getSAPDataByFI(prgCtx, FI, postingYear)
		record sapData
		if (!sapRes.ok)
			return sapRes
		end
		if (length(sapRes.SAPreturn) == 0)
			
			return assoc{"ok":false, "errMsg": str.format("Error. For FI=%1 and Posting Year=%2 could not find matches on SAP side.", FI, postingYear)}
		elseif (length(sapRes.SAPreturn) > 0)
			sapData = sapRes.SAPreturn[1]
			//fill attributes
			// 1) prepare
			string referenceValue = sapData.REFERENCE
			string currencyValue = sapData.CURRENCY_DOC
			string assigment = sapData.ASSIGMENT
			string sapVendorID = sapData.VENDOR
			string strClearingDate = sapData.CLEARING_DATE
			string strClearingDocument = sapData.AUGBL
			dynamic strClearingAmountTR = sapData.WRBTR // in the transaction currency
			dynamic strClearingAmountBE = sapData.DMBTR // in the currency of the BE
			integer ecmVendorID
			if (sapVendorID)
				ecmVendorID = .getVendorID(prgCtx, sapVendorID)
			end
			string strDueDate = sapData.DUE_DATE
			date dueDate
			if (strDueDate)
				dueDate = Date.StringToDate(strDueDate, "%d.%m.%Y")
			end
			// 2) fill
			// Reference
			$SSCOMMON.Utils.SetAttrValue(
				attrData,
				settings.FinanceInvoicesCategoryID,
				settings.ReferenceAttributeID,
				referenceValue)
			// Currency
			$SSCOMMON.Utils.SetAttrValue(
				attrData,
				settings.FinanceInvoicesCategoryID,
				settings.CurrencyAttributeID,
				currencyValue)
			// Assignment
			$SSCOMMON.Utils.SetAttrValue(
				attrData,
				settings.FinanceInvoicesCategoryID,
				settings.AssignmentAttributeID,
				assigment)
			// Vendor
			$SSCOMMON.Utils.SetAttrValue(
				attrData,
				settings.FinanceInvoicesCategoryID,
				settings.VendorCodeAttributeID,
				ecmVendorID)
			// Due Date
			$SSCOMMON.Utils.SetAttrValue(
				attrData,
				settings.FinanceInvoicesCategoryID,
				settings.DueDateAttributeID,
				dueDate)
				
			// clearing date
			date clearingDate
			if (strClearingDate && strClearingDate != "")
				
				clearingDate = Date.StringToDate(strClearingDate, "%d.%m.%Y")
				$SSCOMMON.Utils.SetAttrValue(
					attrData,
					settings.FinanceInvoicesCategoryID,
					settings.ClearingDateAttributeID,
					clearingDate)
			end
			// clearing document
			if (strClearingDocument)
				
				$SSCOMMON.Utils.SetAttrValue(
					attrData,
					settings.FinanceInvoicesCategoryID,
					settings.ClearingDocumentAttributeID,
					strClearingDocument)
			end
			
			// clearing Amount
			if (strClearingAmountTR)
				
				$SSCOMMON.Utils.SetAttrValue(
					attrData,
					settings.FinanceInvoicesCategoryID,
					settings.ClearingAmountTRAttributeID,
					strClearingAmountTR)
			end
			
			// clearing Amount KZT
			if (strClearingAmountBE)
				
				$SSCOMMON.Utils.SetAttrValue(
					attrData,
					settings.FinanceInvoicesCategoryID,
					settings.ClearingAmountBEAttributeID,
					strClearingAmountBE)
			end
			
				
			// 3) Update
			assoc res = llNode.NodeCategoriesUpdate(node, attrData)
			if !res.OK
				return assoc{"ok":false, "errMsg": "Cant update categories for node " + node.pName + ": " + Str.String(res.errMsg)}
			end
			// 4) Rename
			updateInfo.attrData = attrData
			assoc resRename = .renameCompaundOnForApproval(prgCtx, settings, node, updateInfo)
			if (!resRename.ok)
				return resRename
			end
		end
		
		return assoc{"ok":true, "updateInfo":updateInfo}
	end
	
	function assoc renameCompaundOnForApproval(object prgCtx, assoc settings, dapinode node, assoc updateInfo, dapinode compoundNode = Undefined)
	
		String	FI = "", postingYear = "", vendorCode = "",
				reference = "", 
				vendorName = "",
				currency =" ",
				dueDate = ""
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[1]
		
		FI = attrDataValues.(settings.FIAttributeID).Values[1]
		postingYear = .getStrPostingYear(prgCtx, attrDataValues.(settings.PostingYearAttributeID).Values[1], updateInfo.valueChanges, settings.PostingYearAttributeID)
		
		vendorCode = .getStrVendorCode(prgCtx, attrDataValues.(settings.VendorCodeAttributeID).Values[1], updateInfo.valueChanges, settings.VendorCodeAttributeID)
		
		vendorName = .getStrVendorName(prgCtx, attrDataValues.(settings.VendorCodeAttributeID).Values[1], updateInfo.valueChanges, settings.VendorCodeAttributeID)
		reference = attrDataValues.(settings.ReferenceAttributeID).Values[1]
		currency = attrDataValues.(settings.CurrencyAttributeID).Values[1]
		dueDate = Date.DateToString(attrDataValues.(settings.DueDateAttributeID).Values[1], '%Y-%m-%d')
		
		if (isUndefined(FI) || FI == "")
			return assoc{"ok":false, "errMsg" : "Attribute 'FI' wasn't filled."}
		end
		
		if (isUndefined(postingYear) || postingYear == "")
			return assoc{"ok":false, "errMsg" : "Attribute 'Posting Year' wasn't filled."}
		end
		
		if (isUndefined(vendorCode) || vendorCode == "")
			return assoc{"ok":false, "errMsg" : "Attribute 'Vendor Code' wasn't filled."}
		end
		
		if (isUndefined(reference) || reference == "")
			return assoc{"ok":false, "errMsg" : "Attribute 'Reference' wasn't filled."}
		end
		
		if (isUndefined(dueDate) || dueDate == "")
			return assoc{"ok":false, "errMsg" : "Attribute 'Due Date' wasn't filled or wasn't field on SAP side."}
		end
		
		if (isUndefined(currency) || currency == "")
			return assoc{"ok":false, "errMsg" : "Attribute 'Currency' wasn't filled."}
		end
		
		string newCompaundName = str.format('%1 | %2 | %3 | %4 | %5 | %6 | %7',\
			(vendorCode)?vendorCode:'', \
			(vendorName)?vendorName:'', \
			(FI)?FI:'', \
			(postingYear)?postingYear:'', \
			(reference)?reference:'', \
			(dueDate)?dueDate:'', \
			(currency)?currency:'')
		
		if IsUndefined(compoundNode)
			compoundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID)
		end
		if (isUndefined(compoundNode) || isError(compoundNode))
			return assoc{"ok":true, "errMsg": "Can't get container node."}
		end
		
		Assoc res
		object llNode = $LLIApi.LLNodeSubsystem.GetItem(compoundNode.pSubtype)
		assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames(prgCtx, compoundNode.pID)
		if (nodeRetInfo.ok == true && nodeRetInfo.ok == true && Length(Assoc.Keys(nodeRetInfo.names)) > 0)
			Assoc newNames
			dynamic l
			for l in Assoc.Keys(nodeRetInfo.names)
				newNames.(l) = newCompaundName
			end
			res = llnode.NodeRename(compoundNode, newNames)
			if !res.ok
				$kpofin.Logger.logError("-- multilingual rename -- Node: %nodeid%, res: %res%", assoc{"nodeid":compoundNode.pID, "res": res})
			end
		else
			res = llnode.NodeRename(compoundNode, newCompaundName)
			if !res.ok
				$kpofin.Logger.logError("-- single rename -- Node: %nodeid%, res: %res%", assoc{"nodeid":compoundNode.pID, "res": res})
			end
		end
		
		return assoc{"ok" : true, "errMsg" : ""}
	end
	
	
	function Assoc getYearAndFIFromUpdateInfo(Object prgCtx, Assoc settings, assoc updateInfo)
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[1]
		
		String FI = attrDataValues.(settings.FIAttributeID).Values[1]
		String postingYear = $KPOFIN.CallBackUtils.getStrPostingYear(prgCtx, attrDataValues.(settings.PostingYearAttributeID).Values[1], updateInfo.valueChanges, settings.PostingYearAttributeID)
		
		return assoc{"Year":postingYear, "FI": FI}
	end
	
	function string getStrPostingYear(object prgCtx, integer dictVal, recarray valueChanges, integer attrID)
		
		if (!isDefined(dictVal))
			integer i
			for(i = 1; i<=length(valueChanges); i += 1)
				if (valueChanges[i].AttrID == attrID)
					dictVal = valueChanges[i].New
					break
				end
			end
		end
		
		if (isUndefined(dictVal))
			return ""
		end
		
		string sqlStr = "select [Attr_Year] from [KPO_FIN_InvoiceYears] where [Attr_RecordID]=%1"
		sqlStr = str.format(sqlStr, dictVal)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok  || length(res) <= 0)
			return ""
		end
		
		return res.data[1].Attr_Year
	end
	
	function string getStrVendorName(object prgCtx, integer dictVal, recarray valueChanges, integer attrID)
		if (!isDefined(dictVal))
			integer i
			for(i = 1; i<=length(valueChanges); i += 1)
				if (valueChanges[i].AttrID == attrID)
					dictVal = valueChanges[i].New
					break
				end
			end
		end
		string sqlStr = "select [VendorName] from [KPO_FIN_InvoiceBinVendors] where [Attr_RecordID]=%1"
		sqlStr = str.format(sqlStr, dictVal)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok || length(res) <= 0)
			return ""
		end
		
		return str.string(res.data[1].VendorName)
	end
	
	function string getStrVendorCode(object prgCtx, integer dictVal, recarray valueChanges, integer attrID)
		
		if (!isDefined(dictVal))
			integer i
			for(i = 1; i<=length(valueChanges); i += 1)
				if (valueChanges[i].AttrID == attrID)
					dictVal = valueChanges[i].New
					break
				end
			end
		end
		string sqlStr = "select [VendorID] from [KPO_FIN_InvoiceBinVendors] where [Attr_RecordID]=%1"
		sqlStr = str.format(sqlStr, dictVal)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok || length(res) <= 0)
			return ""
		end
		
		return str.string(res.data[1].VendorID)
	end
	
	function integer getVendorID(object prgCtx, string vendorCode)
		
		string sqlStr = "select [Attr_RecordID] from [KPO_FIN_InvoiceBinVendors] where [VendorID]=N'%1'"
		sqlStr = str.format(sqlStr, vendorCode)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok || length(res) <= 0)
			return undefined
		end
		
		return res.data[1].Attr_RecordID
	end
	
	function string getStrDepartmentCode(object prgCtx, integer dictVal, recarray valueChanges, integer attrID)
		
		if IsUndefined(dictVal)
			integer i
			for(i = 1; i<=length(valueChanges); i += 1)
				if (valueChanges[i].AttrID == attrID)
					dictVal = valueChanges[i].New
					break
				end
			end
		end
		
		if IsUndefined(dictVal)
			return ""
		end
		
		string sqlStr = "select [Attr_Code] from [KPO_FIN_InvoiceDepartments] where [Attr_RecordID]=%1"
		sqlStr = str.format(sqlStr, dictVal)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok || length(res) <= 0)
			return ""
		end
		
		return str.string(res.data[1].Attr_Code)
	end
	
	function assoc checkStatus(object prgCtx, assoc settings, dapinode node, assoc updateInfo)
		integer i
		record attr
		
		for(i = 1; i<=length(updateInfo.valueChanges); i += 1)
			attr = updateInfo.valueChanges[i]
			
			if (attr.AttrID == settings.StatusAttributeID && attr.Old != attr.New)
				return assoc{"proceed":true, "status": attr.New}
			elseif (attr.AttrID == settings.StatusAttributeID && attr.Old == attr.New)
				return assoc{"proceed":false, "status": attr.New}
			end
		end
		
		if (length(updateInfo.valueChanges) == 0)
			
			integer status
			if (updateInfo.attrData && updateInfo.attrData.fData)
				dynamic catKey = Assoc.Keys(updateInfo.attrData.fData)[1]
				status = updateInfo.attrData.fData.(catKey).Values[1].(settings.StatusAttributeID).Values[1]
			end
			return assoc{"proceed":true, "status": status}
		end
		
		return assoc{"proceed":false, "status": undefined}
	end
	
	function assoc checkDepartment(object prgCtx, assoc settings, dapinode node, assoc updateInfo)
		
		integer i
		record attr
		
		for(i = 1; i<=length(updateInfo.valueChanges); i += 1)
			
			attr = updateInfo.valueChanges[i]
			if (	attr.AttrID == settings.DepartmentCodeAttributeID && 
					attr.CatID == settings.FinanceInvoicesCategoryID && attr.Old != attr.New)
				return assoc{"proceed":true, "department": attr.New}
			elseif (	attr.AttrID == settings.DepartmentCodeAttributeID &&
					attr.CatID == settings.FinanceInvoicesCategoryID && attr.Old == attr.New)
				return assoc{"proceed":false, "department": attr.New}
			end
		end
		
		return assoc{"proceed":false, "department": undefined}
	end
	
	function assoc renameCompaundOnAddSupporting(object prgCtx, assoc settings, dapinode node, assoc updateInfo, dapinode compoundNode = Undefined)
		
		String	FI = "", postingYear = "", vendorCode = "",
				//reference = "", 
				//vendorName = "",
				//currency =" ",
				//dueDate = "",
				companyName = "",
				departmentCode = ""
		integer	DepartmentID, invoiceType = -1
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[1]
		
		FI = attrDataValues.(settings.FIAttributeID).Values[1]
		postingYear = .getStrPostingYear(prgCtx, attrDataValues.(settings.PostingYearAttributeID).Values[1], updateInfo.valueChanges, settings.PostingYearAttributeID)
		vendorCode = .getStrVendorCode(prgCtx, attrDataValues.(settings.VendorCodeAttributeID).Values[1], updateInfo.valueChanges, settings.VendorCodeAttributeID)
		//vendorName = .getStrVendorName(prgCtx, attrDataValues.(settings.VendorCodeAttributeID).Values[1], updateInfo.valueChanges, settings.VendorCodeAttributeID)
		DepartmentID = attrDataValues.(settings.DepartmentCodeAttributeID).Values[1]
		departmentCode = .getStrDepartmentCode(prgCtx, DepartmentID, updateInfo.valueChanges, settings.DepartmentCodeAttributeID)
		//reference = attrDataValues.(settings.ReferenceAttributeID).Values[1]
		//currency = attrDataValues.(settings.CurrencyAttributeID).Values[1]
		companyName = attrDataValues.(settings.CompanyNameAttributeID).Values[1]
		//dueDate = Date.DateToString(attrDataValues.(settings.DueDateAttributeID).Values[1], '%Y-%m-%d')
		invoiceType = attrDataValues.(settings.InvoicesTypeAttributeID).Values[1]
		
		if (invoiceType != settings.InvoicesTypeAoAValue)
			
			if (isUndefined(FI) || FI == "")
				return assoc{"ok":false, "errMsg" : "Attribute 'FI' wasn't filled."}
			end
			
			if (isUndefined(postingYear) || postingYear == "")
				return assoc{"ok":false, "errMsg" : "Attribute 'Posting Year' wasn't filled."}
			end
		
		end
		
		if (isUndefined(vendorCode) || vendorCode == "")
			return assoc{"ok":false, "errMsg" : "Attribute 'Vendor Code' wasn't filled."}
		end
		
		if (isUndefined(companyName) || companyName == "")
			return assoc{"ok":false, "errMsg" : "Attribute 'Company Name' wasn't filled."}
		end
		
		if length(companyName) > 207 // fix error "Name limit 248 characters", we crop companyName for safe | FI | postingYear | departmentCode
			companyName = companyName[:207]
		end
		
		if (isUndefined(departmentCode) || departmentCode == "")
			return assoc{"ok":false, "errMsg" : "Attribute 'Department Code' wasn't filled."}
		end
		
		string newCompaundName = str.format('%1 | %2 | %3 | %4 | %5',\
			(vendorCode)?vendorCode:'', \
			(companyName)?companyName:'', \
			(FI)?FI:'', \
			(postingYear)?postingYear:'', \ 
			(departmentCode)?departmentCode:'')
		
		if IsUndefined(compoundNode)	
			compoundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID)
		end
		if (isUndefined(compoundNode) || isError(compoundNode))
			return assoc{"ok":true, "errMsg": "Can't get container node."}
		end
		
		Assoc res
		object llNode = $LLIApi.LLNodeSubsystem.GetItem(compoundNode.pSubtype)
		assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames(prgCtx, compoundNode.pID)
		if (nodeRetInfo.ok == true && nodeRetInfo.ok == true && Length(Assoc.Keys(nodeRetInfo.names)) > 0)
			Assoc newNames
			dynamic l
			for l in Assoc.Keys(nodeRetInfo.names)
				newNames.(l) = newCompaundName
			end
			res = llnode.NodeRename(compoundNode, newNames)
			if !res.ok
				$kpofin.Logger.logError("-- multilingual rename -- Node: %nodeid%, res: %res%", assoc{"nodeid":compoundNode.pID, "res": res})
			end
		else
			res = llnode.NodeRename(compoundNode, newCompaundName)
			if !res.ok
				$kpofin.Logger.logError("-- single rename -- Node: %nodeid%, res: %res%", assoc{"nodeid":compoundNode.pID, "res": res})
			end
		end
		
		return assoc{"ok" : true, "DepartmentID" : DepartmentID, "errMsg" : ""}
	end
	
	function boolean checkFIandYear(object prgCtx, assoc settings, Integer nodeID, Integer compoundID, String FI, Integer year)
					 
		String query = " WITH maxVers as (select ID, max(VerNum) as VerNum from LLAttrData group by ID) " + 
					" SELECT distinct t.DataID,	t.ParentID,	t.Name " + 
					" FROM DTree t " + 
					" INNER JOIN maxVers on maxVers.ID = t.DataID " + 
					" INNER JOIN LLAttrData l3 on " + 
						" l3.ID = maxVers.ID " + 
						" and l3.VerNum = maxVers.VerNum " + 
						" and l3.DefID = %3 " + 
						" and l3.AttrID = %1 " + 
					" INNER JOIN LLAttrData l4 on " + 
						" l4.ID = maxVers.ID " + 
						" and l4.VerNum = maxVers.VerNum " + 
						" and l4.DefID = %3 " + 
						" and l4.AttrID = %2 " + 
					" WHERE " + 
						" l3.ValInt = %4 " + 
						" and l4.ValStr = '%5' " + 
						" and t.DataID <> %6 " + 
						" and t.ParentID <> %6 and t.SubType <> 1"
		
		query = str.format(query, settings.PostingYearAttributeID, settings.FIAttributeID, settings.FinanceInvoicesCategoryID, year, FI, compoundID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, query, false)
		if (!res.ok || length(res) <= 0)
			echo(res)
			return false
		end
		
		if length(res.data) > 0
			echo(res.data)
			return false
		end
		return true
	end
	
	function boolean checkInArchiveReceivedOrTrasuryFolder(object prgCtx, dapinode node, assoc settings)
		
		integer receivedNodeID = settings.invArchiveReceivedParentID
		integer treasuryNodeID = settings.invTreasureParentID
		string acestors = str.format("%1, %2", receivedNodeID, treasuryNodeID)
		string sqlStr = str.format("select DataID from DTreeAncestors a where a.AncestorID in (%1) and a.DataID=%2", acestors, node.pID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok || length(res.data) > 0)
			return true
		end
		
		return false
	end
end
