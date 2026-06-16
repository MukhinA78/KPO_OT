package KPOFIN::Utils

public object Utils inherits KPOFIN::KpofinRoot
	
	function assoc getBW(object prgCtx, String Year, String FI)
		assoc retVal =	assoc{"ok":true, "errMsg":Undefined, "value":undefined}
		Assoc settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofinmn', 'archiveAgentSettings' )
		
		if ( isError( settings ) || isUnDefined( settings ) )
			retVal.errMsg = "kpofinmn.archiveAgentSettings not found in KINI"
			retVal.ok = false
			return retVal
		end
		string query =	"select dt.DataID, dt.Name, dt.ParentID from DTree dt " +
				" inner join DTreeAncestors a on a.AncestorID = %1 and a.DataID = dt.DataID " +
				" inner join LLAttrData llFI on llFI.DefID = %2 and llFI.AttrID = %3 and llFI.ID = dt.DataID and llFI.VerNum = dt.VersionNum  " +
				" inner join LLAttrData llyear on llyear.DefID = %2 and llyear.AttrID = %4 and llyear.ID = dt.DataID and llyear.VerNum = dt.VersionNum  " +
				" where llFI.ValStr = '%5' and llyear.ValStr = '%6' and dt.SubType = 848"
		
		query = Str.Format(query, settings.sourceFolderID, settings.idCategoryBW, settings.idAttrFI, settings.idAttrYear, FI, Year)
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !res.ok )
			return res 
		end
		
		if length(res.data) > 1
			retVal.ok = false
			retVal.errMsg = Str.Format("More than one business workspace found for %1 / %2 invoice", Year, FI)
			return retVal
		end
		if length(res.data) > 0
			retVal.value = res.data[1]
		else
			retVal.ok = false
			retVal.errMsg = Str.Format("No business workspace found for %1 / %2 invoice", Year, FI)
		end
		
		return retVal
	end
	
	function void testCreateLinkById()
		
		Object prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		Integer originalNodeID = 46920360
		Integer parentNodeID = 46792872
		Assoc res = .CreateLinkById(prgCtx, originalNodeID, parentNodeID)
		
		echo(res)
	end
	
	function Assoc CreateLinkById(Object prgCtx, Integer originalNodeID, Integer parentNodeID)
		
		DAPINODE originalNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, originalNodeID)
		DAPINODE parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentNodeID)
		if (isError(originalNode))
			
			return .err("Get original node error.")
		end
		if (isError(parentNode))
			return .err("Get parent node error.")
		end
		
		return .CreateLink(prgCtx, originalNode, parentNode)
	end
	
	function Assoc CreateLink(Object prgCtx, DAPINODE originalNode, DAPINODE parentNode)
		
		Integer		result
		DAPINODE	aliasNode
		
		if Isdefined(originalNode) && Isdefined(parentNode)
			aliasNode = DAPI.AllocNode(prgCtx.DapiSess())
			
			aliasNode.pName = originalNode.pName
			result = DAPI.AliasNode(originalNode, parentNode, aliasNode, true)
			if IsError(result)
				
				return .err(result)
			end
			
			//for compound only
			if parentNode.pSubType == 136
				
				Assoc orderAssoc = assoc{'compact':true, aliasNode.pID:99} // compact - means like standard option Sequential Renumbering (1,2,3)
				Assoc res = $LLIAPI.LLNodeSubsystem.GetItem(136).NodeReorganize(parentNode, orderAssoc)
				if (!res.ok)
					
					return res
				end
			end
			
			return .ok(aliasNode.pID)
		end
		
		return .err("Illegal input parameters.")
	end
	
	function Assoc getRecordIDByColumnValue(object prgCtx, String tableName, String column, Dynamic value, String keyField = 'Attr_RecordID')
		
		String query = Str.Format("select t.%1, t.%2 from %3 t where t.%2 = :A1", keyField, column, tableName)
		return $SSCOMMON.Utils.execSQL(prgCtx, this, query, false, {value})
	end
	
	function Assoc getUserIDbyName(object prgCtx, string userName)
		
		string sqlStr = "select k.[ID] from [KUAF] k where [Type] = 0 and [Deleted] = 0 and upper(k.[Name]) = N'%1'"
		sqlStr = str.format(sqlStr, Str.Upper(userName))
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		return res
	end
	
	function boolean checkUserInGroup(object prgctx, integer userID, integer groupID)
		
		string sqlStr = "with Recursive(ID,  Name) as (" + \
			"select k.ID, k.Name from KUAF k " + \
			"inner join KUAFChildren c on c.ID = k.ID and c.ChildID = %1 " + \
			"union all " + \
			"select k.ID, k.Name from KUAFChildren c " + \
			"join Recursive r on r.ID = c.ChildID " + \
			"inner join KUAF k on k.ID = c.ID " + \
		") " + \
		"select * from Recursive where ID = %2"
		sqlStr = str.format(sqlStr, userID, groupID)
		
		assoc res  = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if (res.ok && length(res.data) > 0)
			
			return true
		end
		
		return false
	end
	
	function Assoc checkUserPermsForChangeStatus(object prgCtx, String statusTxt)
		
		Integer statusID = $KPOFIN.Utils.getStatusID(prgCtx, statusTxt)
		if IsUndefined(statusID)
			
			return assoc{"ok":false, "errMsg": "Wrong text value for Status."}
		end
		
		Integer userSessionID = prgCtx.fUSession.fUserID
		boolean isPerms = true
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			
			Assoc settings = $KPOFIN.Utils.getSettings(prgCtx)
			
			Assoc permRecData = $KPODICTIONARIES.Utils.GetDictionaryPermissions(prgCtx, settings.finInvoiceStatusesDictionaryID, statusID)
			if (!permRecData.ok)
				
				return assoc{"ok":false, "errMsg": permRecData.errMsg}
			end
			
			integer ri
			isPerms = false
			if (Length(permRecData.value) == 0 )
				
				return assoc{"ok":true, "errMsg": "", "data": true}
			end
			for (ri = 1; ri<=Length(permRecData.value); ri+=1)
				if permRecData.value[ri].RoleType == 0 // User
					if permRecData.value[ri].RoleID == userSessionID
						isPerms = true
					end
				else	// Group
					isPerms = $KPOFIN.Utils.checkUserInGroup(prgCtx, userSessionID, permRecData.value[ri].RoleID)
				end
				
				if (isPerms)
					break
				end
			end
		end
		
		return assoc{"ok":true, "errMsg": "", "data": isPerms}
	end
	
	function String unescapeHTML(String source)
	
		source = Str.ReplaceAll(source,'&amp;','&')
		source = Str.replaceAll(source,'&lt;','<')
		source = Str.ReplaceAll(source,'&gt;','>')
		source = Str.ReplaceAll(source,"&apos;","'")
		source = Str.ReplaceAll(source,'&quot;','"')
		return source
	end
	
	function assoc getSAandSHbyAccountant(object prgCtx, Integer accountant)
		
		assoc retVal =	assoc{"ok":true, "errMsg":Undefined, "data":undefined}
		string query =	"select a.Attr_SA as SeniorAcc, a.Attr_SH as SectionHead from KPO_FIN_MappingAccountants a " + \
						" where a.Attr_Acc = %1"
		
		query = Str.Format(query, accountant)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, query, false)
		if (!res.ok)
			
			return res 
		end
		
		if length(res.data) > 1
			
			retVal.ok = false
			retVal.errMsg = Str.Format("Wrong settings KPO_FIN_MappingAccountants for %1 accountant", accountant)
			return retVal
		end
		
		if length(res.data) > 0
			
			retVal.data = res.data[1]
		end
		
		return retVal
	end
	
	function assoc getSHbySeniorAcc(object prgCtx, Integer seniorAcc)
		
		assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":undefined}
		string query = "select distinct a.Attr_SH as SectionHead from KPO_FIN_MappingAccountants a " + \
						" where a.Attr_SA = %1"
		
		query = Str.Format(query, seniorAcc)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, query, false)
		if (!res.ok)
			return res 
		end
		
		if length(res.data) > 1
			
			retVal.ok = false
			retVal.errMsg = Str.Format("Wrong settings KPO_FIN_MappingAccountants for %1 senior accountant", seniorAcc)
			
			return retVal
		end
		
		if length(res.data) > 0
			
			retVal.data = res.data[1]
		end
		
		return retVal
	end
	
	function assoc getInvoicesByVendorCode(object prgCtx,	string vendorCode, string PYStr = undefined)
		
		integer ecmVendorID
		if (vendorCode)
			
			ecmVendorID = $KPOFIN.CallBackUtils.getVendorID(prgCtx, vendorCode)
		end
		
		if (!ecmVendorID)
			
			return assoc{"ok":false, "errMsg":"Can't define vendor by VendorCode : " + vendorCode}
		end
		
		dynamic settings = .getSettings(prgCtx)
		
		integer financeInvoicesClassificationID = settings.FinanceInvoicesClassificationID,
				vcAttributeID = settings.VendorCodeAttributeID,
				invoicesRootFolderID = settings.invParentID,
				treasureRootFolderID = settings.invTreasureParentID,
				archiveRootFolderID = settings.invArchiveParentID,
				//PYAttrID = settings.PostingYearAttributeID,
				iDateID = settings.InvoiceDateAttributeID,
				catID = settings.FinanceInvoicesCategoryID,
				ReferenceAttributeID = settings.ReferenceAttributeID,
				FI = settings.FIAttributeID,
				postingYear = settings.PostingYearAttributeID,
				status = settings.StatusAttributeID
				
				
		string sqlStr = "select distinct dt.Name, dt.ParentID, dt.DataID, ll1.ValStr FI, py.Attr_Year PostingYear, st.Attr_Status as Status, ll3.ValStr Reference " + \
						"from DTree dt " + \
						"inner join DTreeAncestors an on an.DataID = dt.DataID " + \
						"inner join LLClassify lc on lc.ID = dt.DataID and lc.CID = %8 " + \
						"inner join LLAttrData ll on ll.ID = dt.DataID and ll.DefID = %2 and ll.AttrID = %3  and ll.VerNum = (select max(VerNum) from  LLAttrData where ID = dt.DataID and DefID = %2) " + \
						"inner join LLAttrData ll1 on ll1.ID = dt.DataID and ll1.DefID = %2 and ll1.AttrID = %5 and ll1.VerNum = ll.VerNum " + \
						"inner join LLAttrData lly on lly.ID = dt.DataID and lly.DefID = %2 and lly.AttrID = %(10) and lly.VerNum = ll.VerNum " + \
						"left join KPO_FIN_InvoiceYears py on py.Attr_RecordID = lly.ValInt " + \
						"inner join LLAttrData llst on llst.ID = dt.DataID and llst.DefID = %2 and llst.AttrID = %(11) and llst.VerNum = ll.VerNum " + \
						"left join KPO_FIN_InvoiceStatuses st on st.Attr_RecordID = llst.ValInt " + \
						"inner join LLAttrData ll3 on ll3.ID = dt.DataID and ll3.DefID = %2 and ll3.AttrID = %9 and ll3.VerNum = ll.VerNum "
		
		if (PYStr)
			
			//sqlStr += "inner join LLAttrData ll2 on ll2.ID = dt.DataID and ll2.DefID = %2 and ll2.AttrID = %6 and ll2.VerNum = ll.VerNum and ll2.ValInt = (select Attr_RecordID from KPO_FIN_InvoiceYears where Attr_Year = N'%7')" 
			sqlStr +=	"inner join LLAttrData ll2 on ll2.ID = dt.DataID and ll2.DefID = %2 " + \
						"and ll2.AttrID = %6 and ll2.VerNum = ll.VerNum and ll2.ValDate is not null and YEAR(ll2.ValDate) = %7 "
		end
		
		sqlStr += "where dt.Deleted = 0 and an.AncestorID in (%1) and ll.DefID = %2 " + \
			"and dt.SubType = 144 and ll.AttrID = %3 and ll.ValInt = %4"
		
		sqlStr = str.format(sqlStr,
			str.string(invoicesRootFolderID) + ", " +
			str.string(treasureRootFolderID) + ", " +
			str.string(archiveRootFolderID), //1
			catID, //2
			vcAttributeID, //3
			ecmVendorID, //4
			FI, //5
			iDateID, //6
			PYStr, //7
			financeInvoicesClassificationID, //8
			ReferenceAttributeID, //9 
			postingYear, //10
			status //11
		)
		
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
	end
	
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
		
		string FI = attrDataValues.(settings.FIAttributeID).Values[ 1 ]
		string postingYear = .getStrPostingYear(prgCtx, attrDataValues.(settings.PostingYearAttributeID).Values[ 1 ], updateInfo.valueChanges, settings.PostingYearAttributeID)
		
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
			
			sapData = sapRes.SAPreturn[ 1 ]
			//fill attributes
			// 1) prepare
			string referenceValue = sapData.REFERENCE
			string currencyValue = sapData.CURRENCY_DOC
			string assigment = sapData.ASSIGMENT
			string sapVendorID = sapData.VENDOR
			
			integer ecmVendorID
			if (sapVendorID)
				
				ecmVendorID = $KPOFIN.CallBackUtils.getVendorID(prgCtx, sapVendorID)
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
			string strClearingDate = sapData.CLEARING_DATE
			date clearingDate
			if (strClearingDate)
				
				clearingDate = Date.StringToDate(strClearingDate, "%d.%m.%Y")
			end
			$SSCOMMON.Utils.SetAttrValue(
				attrData,
				settings.FinanceInvoicesCategoryID,
				settings.ClearingDateAttributeID,
				clearingDate)
				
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
	
	function assoc renameCompaundOnForApproval(object prgCtx, assoc settings, dapinode node, assoc updateInfo)
		
		String	FI = "", postingYear = "", vendorCode = "",
				reference = "", 
				vendorName = "",
				currency =" ",
				dueDate = ""
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		
		FI = attrDataValues.(settings.FIAttributeID).Values[ 1 ]
		postingYear = $KPOFIN.CallBackUtils.getStrPostingYear(prgCtx, attrDataValues.(settings.PostingYearAttributeID).Values[ 1 ], updateInfo.valueChanges, settings.PostingYearAttributeID)
		
		vendorCode = $KPOFIN.CallBackUtils.getStrVendorCode(prgCtx, attrDataValues.(settings.VendorCodeAttributeID).Values[ 1 ], updateInfo.valueChanges, settings.VendorCodeAttributeID)
		
		vendorName = $KPOFIN.CallBackUtils.getStrVendorName(prgCtx, attrDataValues.(settings.VendorCodeAttributeID).Values[ 1 ], updateInfo.valueChanges, settings.VendorCodeAttributeID)
		reference = attrDataValues.(settings.ReferenceAttributeID).Values[ 1 ]
		currency = attrDataValues.(settings.CurrencyAttributeID).Values[ 1 ]
		dueDate = Date.DateToString(attrDataValues.(settings.DueDateAttributeID).Values[ 1 ], '%Y-%m-%d')
		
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
		
		dapinode compoundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID)
		if (isUndefined(compoundNode) || isError(compoundNode))
			
			return assoc{"ok":true, "errMsg": "Can't get container node."}
		end
		
		object llNode = $LLIApi.LLNodeSubsystem.GetItem(compoundNode.pSubtype)
		assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames(prgCtx, compoundNode.pID)
		assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue(prgCtx, compoundNode.pID)
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			
			Assoc newNames
			dynamic l
			for l in Assoc.Keys(multilingualName.names)
				
				newNames.(l) = newCompaundName
			end
			
			llnode.NodeRename(compoundNode, newNames)
		else
		
			llnode.NodeRename(compoundNode, newCompaundName)
		end
		
		return assoc{"ok" : true, "errMsg" : ""}
	end
	
	function string getStrPostingYear(object prgCtx, integer dictVal, recarray valueChanges, integer attrID)
		
		if (!isDefined(dictVal))
			
			integer i
			for (i = 1; i<=length(valueChanges); i += 1)
				
				if (valueChanges[ i ].AttrID == attrID)
					
					dictVal = valueChanges[ i ].New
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
	
	function Assoc IsUserInGroup(\
		Object		prgCtx, \
		Integer		userID, \
		Integer		groupID)
		
		return $SSCommon.Utils.IsUserInGroup(prgCtx, userID, groupID)
	end
	
	function assoc getOrignTrackerTypes(object prgCtx, string query = "", integer top = -1)
		
		Assoc		ret
		query = (query) ? query:""
		String		sqlStr =  " select %1 * from ("
					sqlStr += " select Attr_RecordID [ID], Attr_Type [Type] from [KPO_FIN_OrignDocTrackTypes] "
					sqlStr += ") q WHERE upper(Type) like upper('%%" + query + "%%')"
		if (top > 0)
			
			sqlStr = str.format(sqlStr, " top " + Str.ValueToString(top))
		else
			
			sqlStr = str.format(sqlStr, "")
		end
		
		ret = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		
		return ret
	end
	
	function assoc getMessage(	Object prgCtx,
								string templatePath,
								assoc data)
		
		String templateFullPath
		if IsDefined(Str.Locate(templatePath, ":")) //absolute path
			
			templateFullPath = templatePath
		else
			
			templateFullPath = $Kernel.ModuleSubsystem.GetItem("kpofin").HTMLPrefix() + 'emailTemplates\' + templatePath
		end
		if !File.Exists(templateFullPath)
			
			return assoc{"ok":false, "data":undefined, "errMsg":"File for comments template is not exist."}
		end
		
		string tempDir = $eLink.ConfigUtil.PREF_TEMPDIR
		assoc checkVal = $eLink.configUtil.GetTempPath(tempDir)
		
		if !(checkVal.ok)
			
			return assoc{"ok":false, "data":undefined, "errMsg":checkVal.errMsg}
		end
		
		string tempPath = checkVal.tempPath
		
		string fileSpec = Str.Format("%1%2-%3.html", tempPath, System.ThreadID(), Date.Tick())
		
		//	Generate the HTML file.
		dynamic result = $WebLingo.WebScript.RunFileWithArglist(templateFullPath, filespec, this, {data})
		if (IsError(result))
			
			return assoc{"ok":false, "data":undefined, "errMsg":error.errorToString(result)}
		end
		
		string resHtml = Str.FileToString(filespec)
		File.Delete(filespec)
		
		return assoc{"ok":true, "data":resHtml, "errMsg":""}
	end
	
	function assoc getSAPDataByFI(object prgCtx, string FI, string year)
		
		assoc sapSettings = $KPOFIN.Utils.getSAPSettings(prgCtx)
		if (!isFeature(sapSettings, 'SAPSystem') || !isFeature(sapSettings, 'SAPFM'))
			
			return assoc{"ok":false, "errMsg":"Incorrect settings."}
		end
		
		RecArray IT_DOCUMENTS = RecArray.Create({"BUKRS", "BELNR", "GJAHR"})
		RecArray.AddRecord(IT_DOCUMENTS, {1000, FI, year})
		
		assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
			prgCtx, sapSettings.SAPSystem,
			"", sapSettings.SAPFM,
			assoc{	sapSettings.InputParamName: assoc{"name" : sapSettings.InputParamName, "value":IT_DOCUMENTS}},
			sapSettings.OutputParamName)
		
		return SAPData
	end
	
	function assoc getSAPDataByFIBatch(object prgCtx, RecArray BeFiYear)
		
		assoc sapSettings = $KPOFIN.Utils.getSAPSettings(prgCtx)
		if (!isFeature(sapSettings, 'SAPSystem') || !isFeature(sapSettings, 'SAPFM'))
			
			return assoc{"ok":false, "errMsg":"Incorrect settings."}
		end
		
		RecArray IT_DOCUMENTS = RecArray.Create({"BUKRS", "BELNR", "GJAHR"})
		Record row
		for row in 	BeFiYear
			
			RecArray.AddRecord(IT_DOCUMENTS, {row.Be, row.FI, row.year})
		end
		
		assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
			prgCtx, sapSettings.SAPSystem,
			"", sapSettings.SAPFM,
			assoc{	sapSettings.InputParamName: assoc{"name" : sapSettings.InputParamName, "value":IT_DOCUMENTS}},
			sapSettings.OutputParamName)
		
		return SAPData
	end
	
	function assoc callMergeService(object prgCtx, assoc settings)
		
		String url = settings.MergeServiceUrl
		String host = url[8:]
		host = Str.Elements(host, "/")[1]
		
		assoc res = .HttpRequest(host, url, undefined, settings.undefined)
		dynamic response
		
		if (res.ok)
			
			response = res.data
			return assoc{"ok" : true, "data" : response, "errMsg" : ""}
		end
		
		return assoc{"ok" : false, "data" : undefined, "errMsg" : "Call merge service. Something wrong."}
	end
	
	public function assoc HttpRequest(String host, String url, integer port, String user = undefined, String password = undefined)
		
		Socket	sock = Socket.Create()
		sock.pStreaming = true
		
		List lines
		String result
		
		if Socket.Connect(sock, host, port)
			
			Socket.Write(sock, "GET " + url + " HTTP/1.1")
			Socket.Write(sock, Web.CRLF)
			Socket.Write(sock, "Host: " + host)
			
			Socket.Write(sock, Web.CRLF)
			Socket.Write(sock, "Connection: close")
			/*
			Socket.Write(sock, Web.CRLF)
			Socket.Write(sock, "Cache-Control: max-age=0")
			
			Socket.Write(sock, Web.CRLF)
			Socket.Write(sock, "Upgrade-Insecure-Requests: 1")
			*/
			Socket.Write(sock, Web.CRLF)
			Socket.Write(sock, "User-Agent: Mozilla/5.0 (Windows NT 6.1; WOW64; rv:12.0) Gecko/20100101 Firefox/12.0")
			/*
			Socket.Write(sock, Web.CRLF)
			Socket.Write(sock, "Accept-Encoding: gzip, deflate")
			
			Socket.Write(sock, Web.CRLF)
			Socket.Write(sock, "Accept-Language: ru-RU,ru;q=0.9,en-US;q=0.8,en;q=0.7")
			*/
			if isDefined(user) && IsDefined(password)
				
				String	userpassword = user+":"+password
				userpassword = Str.ToBase64(userpassword)
				Socket.Write(sock, Web.CRLF)
				Socket.Write(sock, "Authorization: Basic "+ userpassword)
			end
			
			Socket.Write(sock, Web.CRLF)
	 		Socket.Write(sock, Web.CRLF) 
			Socket.Flush(sock)
			
			Integer limit = 100
			
			while TRUE && limit>0
				
				lines = Socket.StreamUntil(sock)
				if IsError(lines)
					
					if (lines == Socket.E_EndOfFile)
						
						result += lines[ 2 ]
						break
					end
					
					break
				end
				if IsError(lines[ 1 ])
					
					if (lines[ 1 ] == Socket.E_EndOfFile)
						
						result += lines[ 2 ]
						break
					end
					
					break
				end
				
				result += lines[ 2 ]
				limit = limit - 1
			end
		end
		
		Socket.Close(sock)
		
		return assoc{"ok" : true, "data" : result, "errMsg" : ""}
	end
	
	function assoc nodeMoveByAdmin(	assoc settings, assoc updateInfo,
									string srcLogicalParent, integer invoiceNodeID,
									integer parentNodeID, object prgCtx = Undefined)
		
		
		prgCtx = $sscommon.Utils.getAdminPrgCtxProxy(prgCtx)
				
		dapiNode	invoiceNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, invoiceNodeID)
		dapiNode	compaundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, invoiceNode.pPARENTID)
		Assoc res = $LLIAPI.LanguagePkg.GetCoreNameFromNode(prgCtx, compaundNode)
		if !res.ok
			return res
		end
		String compoundName = res.coreName
		
		Assoc trSettings = $KPOFIN.Utils.getTRSettings(prgCtx)
		if (trSettings && trSettings.relocateRules && length(trSettings.relocateRules)>0)
			
			assoc s
			for s in trSettings.relocateRules
				
				if (parentNodeID == s.source_ID)
					
					assoc dtAttrValue = $PAWDATTRIBUTES.Utils.getAttrValue(
						prgCtx,
						invoiceNodeID, trsettings.CategoryID,
						trsettings.DocumentTypeAttrID)
					
					if (dtAttrValue.ok && length(dtAttrValue.value) > 0)
						
						parentNodeID = s.distanation_ID
					end
					
					break
				end
			end
		end
		
		dapiNode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentNodeID)
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( compaundNode.pSubType )
		
		if isDefined(llNode) && isNotError(llNode)
			
			if (compaundNode.pPARENTID != parentNode.pID)
				
				res = llNode.NodeMove(compaundNode, parentNode, compoundName)
				if (res.ok)
					
					// set permission
					.setInvoicePermission(prgCtx, settings, invoiceNode, compaundNode, updateInfo, srcLogicalParent)
					string dstLogPar = .getLogicalParent(prgCtx, invoiceNode.pID, settings)
					
					if (isDefined(settings.TransferDateToUDAttributeID) \
						&& isDefined(settings.TransferDateFromUDAttributeID) \
						&& isDefined(settings.TransferDateToTreasuryAttributeID))
						
						// take attr data once time, it is necessary 
						assoc nodeData = llnode.NodeCategoriesGet(invoiceNode)
						updateInfo.attrData = nodeData.attrData
						
						if (dstLogPar == 'User')
							
							$SSCOMMON.Utils.SetAttrValue(
								updateInfo.attrData,
								settings.FinanceInvoicesCategoryID,
								settings.TransferDateToUDAttributeID,
								date.now())
								
							$SSCOMMON.Utils.SetAttrValue(
								updateInfo.attrData,
								settings.FinanceInvoicesCategoryID,
								settings.TransferDateFromUDAttributeID,
								Undefined)
							
							llnode = $LLIApi.LLNodeSubsystem.GetItem(invoiceNode.pSubType)
							llNode.NodeCategoriesUpdate(invoiceNode, updateInfo.attrData)
						elseif (srcLogicalParent == 'User')
							
							$SSCOMMON.Utils.SetAttrValue(
								updateInfo.attrData,
								settings.FinanceInvoicesCategoryID,
								settings.TransferDateFromUDAttributeID,
								date.now())
							
							llnode = $LLIApi.LLNodeSubsystem.GetItem(invoiceNode.pSubType)
							llNode.NodeCategoriesUpdate(invoiceNode, updateInfo.attrData)
						elseif (dstLogPar == 'Treasury')
							
							$SSCOMMON.Utils.SetAttrValue(
								updateInfo.attrData,
								settings.FinanceInvoicesCategoryID,
								settings.TransferDateToTreasuryAttributeID,
								date.now())
							
							llnode = $LLIApi.LLNodeSubsystem.GetItem(invoiceNode.pSubType)
							llNode.NodeCategoriesUpdate(invoiceNode, updateInfo.attrData)
						end
					end
				end
				
				return res
			else
				
				return assoc{"ok":true, "errMsg": "Node already moved."}
			end
		else
			
			return assoc{"ok":true, "errMsg": "Can't get llnode object."}
		end
	end
	
	function assoc nodeMoveByAdminToTravelStore(\
		dynamic settings, \
		dynamic updateInfo, \
		string srcLogicalParent, \
		integer invoiceNodeID, \
		integer parentNodeID, object prgCtx = Undefined)
		
		prgCtx = $sscommon.Utils.getAdminPrgCtxProxy(prgCtx)
	
		dapiNode	invoiceNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, invoiceNodeID)
		dapiNode	compaundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, invoiceNode.pPARENTID),
					parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentNodeID)
		
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem(parentNode.pSubType)
		if isDefined(llNode) && isNotError(llNode)
			
			if (compaundNode.pPARENTID != parentNode.pID)
				
				assoc res = llNode.NodeMove(compaundNode, parentNode, compaundNode.pName)
				if (res.ok)
					
					// set permission
					.setInvoicePermission(prgCtx, settings, invoiceNode, compaundNode, updateInfo, srcLogicalParent)
				end
				
				return res
			else
				
				return assoc{"ok":true, "errMsg": "Node already moved."}
			end
		else
			
			return assoc{"ok":true, "errMsg": "Can't get llnode object."}
		end
	end
	
	function assoc setInvocePerformers(object prgCtx, Integer mainDocID, String accountantStr = Undefined,	String srAccountantStr = Undefined, String	sectionHeadStr = Undefined)
		
		assoc retVal = assoc{"ok":true, "errMsg": Undefined}
		
		dapinode	mainDoc = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, mainDocID)
		
		if (isUndefined(mainDoc) || isError(mainDoc))
			retVal.ok = false
			retVal.errMsg = str.format("Error getting node by ID = ", mainDocID)
			return retVal
		end
		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem(mainDoc.pSubType)
		assoc nodeData = llnode.NodeCategoriesGet(mainDoc)
		
		Assoc	settings = $KPOFIN.Utils.getSettings(prgCtx)
		
		Integer	accountantId,
				srAccountantId,
				sectionHeadId,
				accountantGroupId = settings.accountantGroupID,
				srAccountantGroupId = settings.seniorAccountantsGroupID,
				sectionHeadGroupId = settings.SHGroupID	
				
		String errorMessage = ""
		Boolean isUpdateRequired = false
		
		if IsDefined(accountantStr) && Length(accountantStr) > 0
			accountantId = .getUserIdByLoginAndGroupId(prgCtx, accountantStr, accountantGroupId)
			if IsUndefined(accountantId)
				
				errorMessage = str.format("User '%1' either does not exist or not a member of Accountants group", accountantStr)
			else
				Integer accountantCurrent = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.AccountantAttributeID)[1]
				
				if (accountantId != accountantCurrent)
					
					$SSCOMMON.Utils.SetAttrValue(
						nodeData.attrData,
						settings.FinanceInvoicesCategoryID,
						settings.AccountantAttributeID,
						accountantId)
					isUpdateRequired = true
				end
				
			end
		end
		
		if IsDefined(srAccountantStr) && Length(srAccountantStr) > 0
			
			srAccountantId = .getUserIdByLoginAndGroupId(prgCtx, srAccountantStr, srAccountantGroupId)
			if IsUndefined(srAccountantId)
				
				if Length(errorMessage) > 0
					errorMessage += "; "
				end
				
				errorMessage += str.format("User '%1' either does not exist or not a member of Senior Accountants group", srAccountantStr)
			else
				
				Integer srAccountantCurrent = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID)[1]
				if (accountantId != srAccountantCurrent)
					
					$SSCOMMON.Utils.SetAttrValue(
						nodeData.attrData,
						settings.FinanceInvoicesCategoryID,
						settings.SeniorAccountantAttributeID,
						srAccountantId)
					isUpdateRequired = true
				end
			end
		end
		
		if IsDefined(sectionHeadStr) && Length(sectionHeadStr) > 0
			
			sectionHeadId = .getUserIdByLoginAndGroupId(prgCtx, sectionHeadStr, sectionHeadGroupId)
			if IsUndefined(sectionHeadId)
				
				if Length(errorMessage) > 0
					errorMessage += "; "
				end
				
				errorMessage += str.format("User '%1' either does not exist or not a member of Section Head group", sectionHeadStr)
			else
				
				Integer sectionHeadCurrent = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID)[1]
				if (sectionHeadId != sectionHeadCurrent)
					
					$SSCOMMON.Utils.SetAttrValue(
						nodeData.attrData,
						settings.FinanceInvoicesCategoryID,
						settings.SectionHeadAttributeID,
						sectionHeadId)
					isUpdateRequired = true
				end
			end
		end
		
		if isUpdateRequired
			
			assoc updateRes =  llnode.NodeCategoriesUpdate(mainDoc, nodeData.attrData)
			if (!updateRes.ok)
				
				retVal.ok = false
				retVal.errMsg = updateRes.errMsg
				return retVal
			end
		end
		
		if Length(errorMessage) > 0
			retVal.ok = false
			retVal.errMsg = errorMessage
			return retVal
		end
		
		return retVal
	end
	
	function Integer getUserIdByLoginAndGroupId(Object prgCtx, String login, Integer groupId)
		
		String stmt =	" select top 1 k.ID " + \
						" from dbo.KUAF k " + \
						" inner join dbo.KUAFChildren kc on kc.ChildID = k.ID and kc.ID = :A1 " + \
						" where upper(k.Name) = upper(:A2) and k.Type = 0 and k.Deleted = 0 "
		Assoc result = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt, false, {groupId, login})
		
		if result.ok && length(result.data) > 0
			
			return result.data[1].ID
		else
			
			return Undefined
		end
	end
	
	function assoc ChangeInvoiceStatus(object prgCtx, Integer mainDocID, Dynamic status, Integer IsSapEvent = 0)
		
		assoc retVal = assoc{"ok": true, "errMsg": undefined}
		assoc res
		dynamic	mainDoc = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, mainDocID)
		
		if (isUndefined(mainDoc) || isError(mainDoc))
			
			retVal.ok = false
			retVal.errMsg = str.format("Error getting node by ID = %1 (%2)", mainDocID, isError(mainDoc)? Error.ErrorToString(mainDoc):"")
			return retVal
		end
		
		Integer statusID
		if (Type(status) == StringType)
			
			statusID = .getStatusID(prgCtx, status)
			
			if IsUndefined(statusID)
				
				retVal.ok = false
				retVal.errMsg = str.format("Cannot get status ID of '%1'", status)
				return retVal
			end
		else
			
			statusID = status
		end
		
		Assoc	settings = $KPOFIN.Utils.getSettings(prgCtx)
		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem(mainDoc.pSubType)
		assoc nodeData = llnode.NodeCategoriesGet(mainDoc)
		$SSCOMMON.Utils.SetAttrValue(
			nodeData.attrData,
			settings.FinanceInvoicesCategoryID,
			settings.StatusAttributeID,
			statusID)
			
		Integer accountant, SA, SH, invType
		invType = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.InvoicesTypeAttributeID	)[1]
		accountant = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.AccountantAttributeID)[1]
		SA = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID)[1]
		SH = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID)[1]
		
		if invType == settings.InvoicesTypeTravelRequestValue
			
			Assoc	trSettings = $KPOFIN.TRUtils.getSettings(prgCtx)
			if isUndefined(accountant) || accountant == 0
				
				if IsFeature(trSettings, "TRDefaultAccountantID")
					
					accountant = trSettings.TRDefaultAccountantID
					$SSCOMMON.Utils.SetAttrValue(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.AccountantAttributeID, accountant)
				else
					
					retVal.ok = false
				end
			end
			
			if isUndefined(SA) || SA == 0
				
				if IsFeature(trSettings, "TRDefaultSenAccountantID")
					
					SA = trSettings.TRDefaultSenAccountantID
					$SSCOMMON.Utils.SetAttrValue(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID, SA)
				else
					
					retVal.ok = false
				end
			end
			
			if isUndefined(SH) || SH == 0
				
				if IsFeature(trSettings, "TRDefaultSectionHeadID")
					
					SH = trSettings.TRDefaultSectionHeadID
					$SSCOMMON.Utils.SetAttrValue(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID, SH)
				else
					
					retVal.ok = false
				end
			end
			
			if !retVal.ok
				
				retVal.errMsg = "Undefined default accountant, or senior accountant, or section head"
				return retVal
			end
		else
			if IsDefined(accountant) && accountant > 0
				
				if isUndefined(SA)|| SA == 0
					
					res = $KPOFIN.Utils.getSAandSHbyAccountant(prgCtx, accountant)
					if res.ok && IsDefined(res.data)
						
						$SSCOMMON.Utils.SetAttrValue(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.SeniorAccountantAttributeID, res.data.SeniorAcc)
					end
				end
				
				if isUndefined(SH) || SH == 0
					
					res = $KPOFIN.Utils.getSAandSHbyAccountant(prgCtx, accountant)
					if res.ok && IsDefined(res.data)
						
						$SSCOMMON.Utils.SetAttrValue(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.SectionHeadAttributeID, res.data.SectionHead)
					end
				end
			end
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction(con)
		List ancestorsBefore = .getAncestors(prgCtx, mainDoc.pID)
		
		$KPOFIN.AuditUtils.putRecordToInvoiceAudit(prgCtx, assoc{
			"DataID" : mainDoc.pID, \
			"NodeName" : mainDoc.pName, \
			"SubType" : mainDoc.pSubType, \
			"EventTypeStr" : "status attribute changed", \ 
			"EventTypeCode": 1, \
			"OldValue": undefined, \
			"NewValue": status, \
			"UserID": prgCtx.fUSession.fUserId, \
			"UserFullName" : $kpofin.AuditUtils.getUserFullName(prgCtx, prgCtx.fUSession.fUserId), \
			"IsSapEvent" : IsSapEvent
		})
		
		assoc updateRes = llnode.NodeCategoriesUpdate(mainDoc, nodeData.attrData)
		if (!updateRes.ok)
			
			retVal.ok = false
			retVal.errMsg = updateRes.errMsg
			CAPI.EndTransaction(con, CAPI.rollback)
			
			return retVal
		end
		
		List ancestorsAfter = .getAncestors(prgCtx, mainDoc.pID)
		
		Assoc SAPSettings = $KPOFIN.Utils.getSAPSettings(prgCtx)
		
		if IsFeature(SAPSettings, "ChangeInvoiceStatusMode") && SAPSettings.ChangeInvoiceStatusMode //strict mode
			
			if length(ancestorsBefore) == 0 || length(ancestorsAfter) == 0
				
				retVal.ok = false
				retVal.errMsg = "Cannot get node ancestors"
				CAPI.EndTransaction(con, CAPI.rollback)
				return retVal
			end
			if ancestorsBefore == ancestorsAfter
				
				retVal.ok = false
				retVal.errMsg = "The compound has not been moved. Probably wrong status selected."
				CAPI.EndTransaction(con, CAPI.rollback)
				
				return retVal
			end
		end
		
		CAPI.EndTransaction(con, CAPI.COMMIT)
		
		return retVal
	end
	
	function Integer getStatusID(Object prgCtx, String statusStr)
		
		String stmt = Str.Format("select s.Attr_RecordID from KPO_FIN_InvoiceStatuses s where UPPER(TRIM(s.Attr_Status)) = N'%1'", Str.Upper(Str.Trim(statusStr)))
		Assoc result = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt, false)
		
		if result.ok && length(result.data) > 0
			return result.data[1].Attr_RecordID
		else
			
			return Undefined
		end
	end
	
	function List getAncestors(Object prgCtx, Integer nodeID)
		
		String stmt = Str.Format("select a.AncestorID from DTreeAncestors a where a.DataID = %1 order by a.AncestorID", nodeID)
		Assoc result = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt, false)
		
		if result.ok && length(result.data) > 0
			
			return RecArray.ColumnToList(result.data, "AncestorID")
		else
			
			return {}
		end
	end
	
	/*
	* if permissions rules is specified in settings then use it.
	* if permission rules isn't specified in settings then back/set permissions, copying them from more top level.
	*/
	function assoc setPermission(	object PrgCtx, assoc settings,
									integer statusID, string logicalParent,
									list nodes, dapinode invoiceNode,
									dapinode compaundNode, dapinode rootNode)
		
		assoc addEntry, res
		integer i, permSourceID, perm = 0
		Object	llnode, dapiCtx	= prgCtx.DSession()
		dynamic permRow, permData = .getPermissionsForAssign(prgCtx, logicalParent, statusID)
		list changeList, subNodes
		dapinode subNode
		if (!permData.ok)
			
			return permData
		end
		if (length(permData.data) == 0)
			
			return assoc{"ok":true}
		end
		
		permData = permData.data
		
		//prgCtx = $sscommon.Utils.getAdminPrgCtx()
		// We must reload the nodes with the admin user because the current user may not have the permission
		// to change the acl
		prgCtx = $cmbase.Utils.GetAdminPrgCtx()
		for (i = 1; i <= length(nodes); i += 1)
			
			nodes[i] = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, nodes[i].pID)
			if IsError(nodes[i])
				
				return assoc{"ok" : false, "errMsg" : "Error getting node: " + Str.String(nodes[i])}
			end
		end
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction(con)
		
		//clear rights for Root node
		for (i = 1; i <= length(nodes); i += 1)
			
			res = $SAPDMUTILS.AccessUtils.PermissionsClearAll(prgCtx, nodes[ i ])
			if IsUndefined(res) or IsError(res) or !res.ok
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return assoc{"ok" : false, "errMsg" : "Cannot clear permissions, nodeID = " + Str.String(nodes[ i ].pID)}
			end
			
			res = $LLIApi.NodeUtil.WorldPermDisable(dapiCtx, nodes[ i ])
		end
		
		//All rights has been cleared, now there we have to assign new rights.
		if (length(permData) == 0)
			
			// just copy permission with parent of root node
			for (i = 1; i <= length(nodes); i += 1)
				
				res = $PMEDOCATTACHMENTS.Utils.CopyPermissions(prgCtx, nodes[ i ].pID, rootNode.pParentID)
				if !res.ok
					
					CAPI.EndTransaction(con, CAPI.rollback)
					return res
				end
			end
			
			// update for all subnodes
			subNodes = .getAllSubnodes(prgCtx, compaundNode.pID)
			for (i = 1; i <= length(subNodes); i+=1)
				
				subNode = subNodes[ i ]
				res = $PMEDOCATTACHMENTS.Utils.CopyPermissions(prgCtx, subNode.pID, rootNode.pParentID)
				if !res.ok
					
					CAPI.EndTransaction(con, CAPI.rollback)
					return res
				end
			end
			
			return assoc{"ok":true}
		end
		
		for (i = 1; i <= length(permData); i+=1)
			
			permRow = permData[ i ]
			if (permRow.sourceType == 1) // User or group
				
				permSourceID = permRow.source
			elseif (permRow.sourceType == 2) // from attribute
				
				res = $PAWDATTRIBUTES.Utils.getAttrValue(
					prgCtx, 
					invoiceNode.pID, settings.FinanceInvoicesCategoryID,
					permRow.source)
				
				if (!res.ok || res.value[ 1 ] == undefined)
					
					CAPI.EndTransaction(con, CAPI.rollback)
					return assoc{"ok":false, "errMsg": "(Permissions assigning) Incorrect accordance for permission map. Probably one of permissions attrimutes map  is't filled. For Example ""Department code"""}
				end
				if (permRow.source == settings.DepartmentCodeAttributeID)
					
					permSourceID = .getDepartmentGroupByAttrValue(prgCtx, res.value[ 1 ])
				else
					
					permSourceID = res.value[ 1 ]
				end
			end
			
			perm = 0
			
			if (!permRow.fullAccess)
				
				if (permRow.see)
					
					perm |= $PSee
				end
				if (permRow.seeContent)
					
					perm |= $PSeeContents
				end
				if (permRow.edit)
					
					perm |= $PModify | $PEditAtts
				end
				if (permRow.Add)
					
					perm |= $PCheckout | $PCreateNode
				end
			else
				perm |= $PRemoveNode |
						$PSee |
						$PSeeContents |
						$PModify |
						$PEditAtts |
						// $PEditPerms |
						$PDeleteVersions |
						$PDelete |
						$PCheckout |
						$PCreateNode
			end
			
			addEntry = Assoc.CreateAssoc()
			addEntry.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
			addEntry.PermType = DAPI.PERMTYPE_ACL
			addEntry.RightID = permSourceID
			addEntry.Permissions = perm
			
			changeList = {@changeList, addEntry}
		end
		
		for (i = 1; i <= length(nodes); i += 1)
			
			dapiNode bufNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, nodes[ i ].pID)
			llnode = $LLIApi.LLNodeSubsystem.GetItem(bufNode.pSubType)
			res = llnode.NodeRightsUpdate(bufNode, changeList)
			if !res.ok
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return res
			end
		end
		
		// update for all subnodes
		subNodes = .getAllSubnodes(prgCtx, compaundNode.pID)
		for (i = 1; i <= length(subNodes); i+=1)
			
			subNode = subNodes[ i ]
			if subNode in nodes
				
				continue
			end
			
			llnode = $LLIApi.LLNodeSubsystem.GetItem(subNode.pSubType)
			res = llnode.NodeRightsUpdate(subNode, changeList)
			if !res.OK
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return assoc{"ok" : false, "errMsg" : "Cannot set permissions! " + res.errMsg}
			end
		end
		
		CAPI.EndTransaction(con, CAPI.COMMIT)
		return assoc{"ok" : true, "errMsg" : ""}
	end
	
	function assoc setInvoicePermission(	object prgCtx, assoc settings,
											dapinode node, dapinode compaundNode,
											assoc updateInfo, string logicalParent)
		
		integer	 statusID
		list catKeys = Assoc.Keys(updateInfo.attrData.fData)
		dynamic catKey = catKeys[1]
		
		dynamic attrData
		if (length(catKeys) > 0)
			
			attrData = updateInfo.attrData
		else
			
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
			dynamic nodeData = llnode.NodeCategoriesGet(node)
			if (nodeData.ok)
				
				attrData = nodeData.AttrData
				catKeys = Assoc.Keys(attrData.fData)
				catKey = catKeys[1]
			end
		end
		assoc valuesData = attrData.fData.(catKey)
		dynamic attrDataValues = valuesData.Values[ 1 ]
		
		statusID = attrDataValues.(settings.StatusAttributeID).Values[ 1 ]
		// get node for individual rights
		
		dapinode rootNode
		if (statusID == settings.StatusNewInvoice)
			
			// accountant > personal folder
			rootNode = .getFourLevelNode(prgCtx, settings, node.pID)
			
			return .setPermission(prgCtx, settings, statusID, logicalParent, {/*rootNode,*/ compaundNode, node}, node, compaundNode, rootNode)
		elseif (statusID == settings.StatusAddSupporting)
			
			// department > personal folder
			rootNode = .getFourLevelNode(prgCtx, settings, node.pID)
			// logicalParent == 'User'
			return .setPermission(prgCtx, settings, statusID, logicalParent, {/*rootNode,*/ compaundNode, node}, node, compaundNode, compaundNode)
		elseif (statusID == settings.StatusFromUser)			// registrator > from user
			
			return .setPermission(prgCtx, settings, statusID, logicalParent, {compaundNode, node}, node, compaundNode, compaundNode)
		elseif (statusID == settings.StatusMoAchecked)
			
			// accountant > personal folder > status folder
			return .setPermission(prgCtx, settings, statusID, logicalParent, {compaundNode, node}, node, compaundNode, compaundNode)
		elseif (statusID == settings.StatusForPosting)
			
			// Senior accountant > personal folder
			return .setPermission(prgCtx, settings, statusID, logicalParent, {compaundNode, node}, node, compaundNode, compaundNode)
		elseif (statusID == settings.StatusForApproval)
			
			// section head > personal folder
			return .setPermission(prgCtx, settings, statusID, logicalParent, {compaundNode, node}, node, compaundNode, compaundNode)
		//elseif (statusID == settings.StatusApprovedInvoice) // ?? 
			
			//return .setPermission(prgCtx, settings, statusID, logicalParent, {compaundNode, node}, node, compaundNode, compaundNode)
		elseif (statusID == settings.StatusToTreasury)
			
			return .setPermission(prgCtx, settings, statusID, logicalParent, {compaundNode, node}, node, compaundNode, compaundNode)
		elseif (statusID == settings.StatusToArchive)
			
			return .setPermission(prgCtx, settings, statusID, logicalParent, {compaundNode, node}, node, compaundNode, compaundNode)
		end
		return assoc{"ok": true}
	end
	
	function list getAllSubnodes(object prgCtx, integer nodeID)
		
		string sqlStr = "select a.[DataID] from [DTreeAncestors] a " + \
						"left join [DTree] t on t.[DataID] = a.[DataID] " + \
						"where a.[AncestorID] = %1 and abs(a.[DataID]) != %1 and t.[Deleted] = 0"
		sqlStr = str.format(sqlStr, nodeID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok || length(res.data) == 0)
			
			return {}
		end
		integer i, subnodeID
		list ret
		dapinode resNode
		for (i = 1; i <= length(res.data); i += 1)
			
			subnodeID = res.data[ i ].DataID
			resNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, subnodeID)
			if (isError(resNode))
				
				continue
			end
			ret = {@ret, resNode}
		end
		
		return ret
	end
	
	function integer getDepartmentGroupByAttrValue(object prgCtx, integer attrValue)
		
		string sqlStr = "select [Attr_Inv_Owner_GroupID] GroupID from [KPO_FIN_InvoiceDepartments] where [Attr_RecordID] = %1"
		sqlStr = str.format(sqlStr, attrValue)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok || length(res.data) == 0)
			
			return 0
		end
		
		return res.data[1].GroupID
	end
	
	function assoc getPermissionsForAssign(object prgCtx, string logicalParent, integer statusID)
		
		string sqlStr = "select * from [KPO_FIN_Invoice_Permissions_Map] where [status] = %1 and logicalParent = N'%2'"
		sqlStr = str.format(sqlStr, statusID, logicalParent)
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
	end
	
	function dapiNode getThreeLevelNode(object prgCtx, assoc settings, integer nodeID)
		
		string sqlStr = "with t(Name, DataID) " + \
						"as (" + \
						"select d.Name, d.DataID from DTreeAncestors a " + \
						"left join DTree d on d.DataID = a.AncestorID " + \
						"where	a.DataID = %1 and " + \
						"		a.AncestorID in (select DataID from DTree where ParentID in (%2, %3, %4, %5, %6)) " + \
						"), " + \
						"t2(Name, DataID) " + \
						"as (" + \
						"select d.Name, d.DataID from DTree d " + \
						"inner join t on t.DataID = d.ParentID " + \
						") " + \
						"select d.Name, d.DataID from DTreeAncestors a " + \
						"left join DTree d on d.DataID = a.AncestorID " + \
						"where	a.DataID = %1 and " + \
						"		a.AncestorID in (select DataID from t2)"
		sqlStr = str.format(sqlStr, nodeID, 
			settings.invAccountantsParentID,
			settings.invGeneralAccountantsParentID,
			settings.invDepartmentsParentID,
			settings.invRegistratorsParentID,
			settings.invSHParentID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (res.ok && length(res.data) > 0)
			
			integer _nodeID = res.data[1].DataID
			dapinode resNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, _nodeID)
			if (isError(resNode))
				
				return undefined
			end
			return resNode
		end
		
		return undefined
	end
	
	function dapiNode getFourLevelNode(object prgCtx, assoc settings, integer nodeID)
		
		string sqlStr = "with t(Name, DataID) " + \
						"as (" + \
						"select d.Name, d.DataID from DTreeAncestors a " + \
						"left join DTree d on d.DataID = a.AncestorID " + \
						"where	a.DataID = %1 and " + \
						"		a.AncestorID in (select DataID from DTree where ParentID in (%2, %3, %4, %5, %6)) " + \
						"), " + \
						"t2(Name, DataID) " + \
						"as (" + \
						"select d.Name, d.DataID from DTree d " + \
						"inner join t on t.DataID = d.ParentID " + \
						") " + \
						"select d.Name, d.ParentID from DTreeAncestors a " + \
						"left join DTree d on d.DataID = a.AncestorID " + \
						"where	a.DataID = %1 and " + \
						"		a.AncestorID in (select DataID from t2)"
		sqlStr = str.format(sqlStr, nodeID, 
			settings.invAccountantsParentID,
			settings.invGeneralAccountantsParentID,
			settings.invDepartmentsParentID,
			settings.invRegistratorsParentID,
			settings.invSHParentID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (res.ok && length(res.data) > 0)
			
			integer _nodeID = res.data[1].ParentID
			dapinode resNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, _nodeID)
			if (isError(resNode))
				
				return undefined
			end
			
			return resNode
		end
		
		return undefined
	end
	
	function assoc getTopUsersAndGroups(object prgCtx, string query = "", integer top = -1)
		
		Assoc	ret
		
		query = (query) ? query:""
		String	sqlStr =  " select %1 * from ("
				sqlStr += " select ID as UGID , ISNULL(LastName,'') + ' ' + ISNULL(FirstName,'') + ' (' +ISNULL(Name,'') + ')'  UGName from KUAF " 
				sqlStr += "where (Type = 0 or Type = 1) and Deleted = 0 "
				sqlStr += ") q WHERE upper(UGName) like upper('%%" + query + "%%')  order by UGName desc"
		if (top > 0)
			sqlStr = str.format(sqlStr, " top " + Str.ValueToString(top))
		else
			sqlStr = str.format(sqlStr, "")
		end
		
		ret = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		
		return ret
	end
	
	function string getUserNameByID(object prgCtx, integer userID)
		
		string sqlStr = "select ISNULL(k.[LastName], '') + ' ' + ISNULL(k.[FirstName], '')+ ' ' + ISNULL(k.[MiddleName], '') + ' ('+ ISNULL(k.[Name], '') + ')' uName from [KUAF] k where k.[ID]=%1"
		sqlStr = str.format(sqlStr, userID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (res.ok && length(res.data) > 0)
			
			return res.data[1].uName
		end
		
		return ""
	end
	
	function string getDepartmentNameByID(object prgCtx, integer departmentID)
		
		string sqlStr = "select [Attr_Department] + ' ( ' + [Attr_Code] + ' )' dName from [KPO_FIN_InvoiceDepartments] where [Attr_RecordID] = %1"
		sqlStr = str.format(sqlStr, departmentID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (res.ok && length(res.data) > 0)
			return res.data[1].dName
		end
		return ""
	end
	
	function dynamic getDepartmentGroupID(object prgCtx, integer departmentID)
		
		string sqlStr = "select [Attr_Inv_Owner_GroupID] from [KPO_FIN_InvoiceDepartments] where [Attr_RecordID] = %1"
		sqlStr = str.format(sqlStr, departmentID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (res.ok && length(res.data) > 0)
			return res.data[1].Attr_Inv_Owner_GroupID
		end
		
		return undefined
	end
	
	function assoc getDepartmentIDByName(object prgCtx, string name)
		
		string	sqlStr = "select [Attr_RecordID] from [KPO_FIN_InvoiceDepartments] where [Attr_Department] + ' ( ' + [Attr_Code] + ' )' = N'%1'"
		sqlStr = str.format(sqlStr, name)
		
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
	end
	
	function assoc getDepartmentFolder(object prgCtx, integer departmentID, assoc settings, integer parentID)
		
		string departmentName = .getDepartmentNameByID(prgCtx, departmentID)
		if (departmentName == "")
			
			return assoc{"ok":false, "errMsg": str.format("Cat't get department by ID=", departmentID)}
		end
		
		dynamic departmentGroupID = .getDepartmentGroupID(prgCtx, departmentID)
		
		string sqlStr = str.format(
			"select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'", 
			parentID, departmentName)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
			
		if (!res.ok)
			
			return res
		end
		
		dynamic departmentFolder
		if (length(res.data) > 0)
			
			departmentFolder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID)
			if (isError(departmentFolder))
				
				string err = Error.ErrorToString(departmentFolder)
				return assoc{"ok" : false, "errMsg" : err}
			end
			
			return assoc{"ok" : true, "errMsg" : "", "node":departmentFolder}
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID)
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem(0)
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc(parentNode, departmentName, allocInfo, undefined)
		
		if (!res.ok)
			
			return assoc{"ok" : false, "errMsg" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
		if (!res.ok)
			
			return assoc{"ok" : false, "errMsg" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ", Str.String(res.errMsg))}
		end
		
		// we use extendedData.finInvoiceDepGroup in AgentInvoicesToUser
		dynamic extendedData = newNode.pExtendedData

		if IsUndefined(extendedData)
			extendedData = Assoc.CreateAssoc()
		end
		
		if IsUndefined(extendedData.finInvoiceDepGroup)
			
			extendedData.finInvoiceDepGroup = Assoc.CreateAssoc()
		end
		
		extendedData.finInvoiceDepGroup = departmentGroupID
		newNode.pExtendedData = extendedData
		
		Dapi.UpdateNode(newNode, FALSE)
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction(con)
		//clear rights for node
		res = $SAPDMUTILS.AccessUtils.PermissionsClearAll(prgCtx, newNode)
		if IsUndefined(res) or IsError(res) or !res.ok
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return assoc{"ok" : false, "errMsg" : "Cannot clear permissions, nodeID = " + Str.String(newNode.pID)}
		end
		res = $LLIApi.NodeUtil.WorldPermDisable(prgCtx.DSession(), newNode)
		if IsUndefined(res) or IsError(res) or !res.ok
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return assoc{"ok" : false, "errMsg" : "Cannot clear permissions, nodeID = " + Str.String(newNode.pID)}
		end	
		
		// new permissions only for finance and specific department
		Integer financeGroupID = settings.financeGroupID
		Integer	perm = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCheckout | $PCreateNode
		
		Assoc	addEntryDepartment = Assoc.CreateAssoc()
		addEntryDepartment.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
		addEntryDepartment.PermType = DAPI.PERMTYPE_ACL
		addEntryDepartment.RightID = departmentGroupID
		addEntryDepartment.Permissions = perm
		
		Assoc	addEntryFinance = Assoc.CreateAssoc()
		addEntryFinance.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
		addEntryFinance.PermType = DAPI.PERMTYPE_ACL
		addEntryFinance.RightID = financeGroupID
		addEntryFinance.Permissions = perm
			
		List changeList = {addEntryDepartment,  addEntryFinance}
		
		newNode = DAPI.GetNodeByID($SSCommon.Utils.getAdminPrgCtx().DapiSess(), DAPI.BY_DATAID, newNode.pID)
		WebNode = $WebNode.WebNodes.GetItem(newNode.pID)
		llnode = WebNode.LLNode()
		res = llnode.NodeRightsUpdate(newNode, changeList)
		if !res.ok
			
			return res 
		end
		
		//add classification
		list classIDs = {settings.FinanceInvoicesDepClassificationID}
		$CLASSIFICATION.ClassificationUtils.ApplyClassifications(prgCtx, newNode.pID, classIDs, {199, 196})
		$CLASSIFICATION.ClassificationUtils.UpdateInheritFlag(prgCtx, classIDs, newNode.pID, 0)
		
		CAPI.EndTransaction(con, CAPI.COMMIT)
		
		return assoc{"ok" : true, "errMsg" : "", "node":newNode}
	end
	
	function assoc getChildFolderByName(object prgCtx, integer parentID, string childName)
		
		string	sqlStr = str.format("select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									parentID, childName)
		assoc	res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok)
			
			return res
		end
		dynamic settings = .getSettings(prgCtx)
		dynamic parentFolder
		if (length(res.data) > 0)
			parentFolder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID)
			if (isError(parentFolder))
				
				string err = Error.ErrorToString(parentFolder)
				return assoc{"ok" : false, "status" : err}
			end
			
			$Classification.ClassificationUtils.RemoveClassifications(prgCtx,	parentFolder.pID, FALSE, {settings.FinanceInvoicesDepClassificationID}, {199, 196})
			return assoc{"ok" : true, "status" : "", "node":parentFolder}
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID)
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem(0)
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc(parentNode, childName, allocInfo, undefined)
		
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		$Classification.ClassificationUtils.RemoveClassifications(prgCtx,	newNode.pID, FALSE, {settings.FinanceInvoicesDepClassificationID}, {199, 196})
		return assoc{"ok" : true, "status" : "", "node" : newNode}
	end
	
	function assoc getCurencyFolder(object prgCtx, dapinode node, assoc settings, integer parentID)
		
		assoc res = $PAWDATTRIBUTES.Utils.getAttrValue(
					prgCtx, 
					node.pID, settings.FinanceInvoicesCategoryID,
					settings.CurrencyAttributeID)
		if (!res.ok || res.value[ 1 ] == undefined)
			return assoc{"ok":false, "errMsg": "Attribute [Currency] is not filled in."}
		end
		
		string curency = res.value[ 1 ]
		
		if (curency == '' || curency == undefined)
			
			return assoc{"ok":false, "errMsg": "Attribute [Curency] is not filled in."}
		end
		
		return .getChildFolderByName(prgCtx, parentID, curency)
	end
	
	function assoc getYearFolder(object prgCtx, dapinode node, assoc settings, integer parentID, boolean byPostingYear = false)
		
		assoc res = $PAWDATTRIBUTES.Utils.getAttrValue(
					prgCtx, 
					node.pID, settings.FinanceInvoicesCategoryID,
					settings.ClearingDateAttributeID)
		if (!res.ok)
			
			return assoc{"ok":false, "errMsg": "Attribute [Clearing date] is not filled in."}
		end
		
		Date ClearingDate = res.value[ 1 ]
		
		if IsUndefined(ClearingDate) && !byPostingYear
			
			return assoc{"ok":false, "errMsg": "Attribute [Clearing date] is not filled in."}
		end
		
		if byPostingYear && IsUndefined(ClearingDate)
			
			res = $PAWDATTRIBUTES.Utils.getAttrValue(
						prgCtx, 
						node.pID, settings.FinanceInvoicesCategoryID,
						settings.PostingYearAttributeID)
			if (!res.ok)
				
				return assoc{"ok":false, "errMsg": "Attribute [Posting Year] is not filled in."}
			end
			
			Integer postingYearID = res.value[ 1 ]
			
			if IsUndefined(postingYearID)
				
				return assoc{"ok":false, "errMsg": "Attribute [Posting Year] is not filled in."}
			end
			
			string sqlStr = "select [Attr_Year] from [KPO_FIN_InvoiceYears] where [Attr_RecordID]=%1"
			sqlStr = str.format(sqlStr, postingYearID)
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
			if (!res.ok  || length(res) <= 0)
				
				return assoc{"ok":false, "errMsg": "Attribute [Posting Year] is not filled in."}
			end
			String postingYear =  res.data[1].Attr_Year
					
			if IsUndefined(postingYear)
				
				return assoc{"ok":false, "errMsg": "Attribute and [Posting Year] is not filled in."}
			end
			
			return .getChildFolderByName(prgCtx, parentID, postingYear)
		else
			
			return .getChildFolderByName(prgCtx, parentID, Date.DateToString(ClearingDate, "%Y"))
		end
	end
	
	function assoc getFolder(object prgCtx, integer parentID, string Name)
		
		string sqlStr = str.format("select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									parentID, name)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok)
			
			return res
		end
		dynamic folder
		if (length(res.data) > 0)
			
			folder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID)
			if (isError(folder))
				
				string err = Error.ErrorToString(folder)
				return assoc{"ok" : false, "status" : err}
			end
			
			return assoc{"ok" : true, "status" : "", "node":folder}
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID)
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem(0)
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc(parentNode, name, allocInfo, undefined)
		
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		return assoc{"ok" : true, "status" : "", "node":newNode}
	end
	
	function assoc getStatusFolder(object prgCtx, integer parentID, assoc settings, string status)
		
		string sqlStr = str.format("select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									parentID, status)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok)
			
			return res
		end
		dynamic accountantFolder
		if (length(res.data) > 0)
			
			accountantFolder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID)
			if (isError(accountantFolder))
				
				string err = Error.ErrorToString(accountantFolder)
				return assoc{"ok" : false, "status" : err}
			end
			
			return assoc{"ok" : true, "status" : "", "node":accountantFolder}
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID)
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem(0)
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc(parentNode, status, allocInfo, undefined)
		
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		return assoc{"ok" : true, "status" : "", "node":newNode}
	end
	
	function assoc getUserFolder(object prgCtx, integer accountantID, assoc settings, integer parentID)
		
		string accountantName = .getUserNameByID(prgCtx, accountantID)
		if (accountantName == "")
			
			return assoc{"ok":false, "errMsg": str.format("Cat't get user by ID=", accountantID)}
		end
		string sqlStr = str.format("select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'", 
									parentID, accountantName)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok)
			
			return res
		end
		dynamic accountantFolder
		if (length(res.data) > 0)
			accountantFolder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID)
			if (isError(accountantFolder))
				
				string err = Error.ErrorToString(accountantFolder)
				return assoc{"ok" : false, "status" : err}
			end
			
			return assoc{"ok" : true, "status" : "", "node":accountantFolder}
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID)
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem(0)
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc(parentNode, accountantName, allocInfo, undefined)
		
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		return assoc{"ok" : true, "status" : "", "node":newNode}
	end
	
	function assoc getAstInvoiceCompaund(object prgCtx, dapiNode parentNode, string parentInvoiceName, assoc _settings) 
		
		string sqlStr = str.format("select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'", parentNode.pID, parentInvoiceName)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : res.errMsg}
		end
		dynamic parentInvNode
		if (length(res.data) > 0)
			
			parentInvNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID)
			if (isError(parentInvNode))
				
				string err = Error.ErrorToString(parentInvNode)
				return assoc{"ok" : false, "status" : err}
			end
			
			return assoc{"ok" : true, "status" : "", "node":parentInvNode}
		end
		
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem(136)
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc(parentNode, parentInvoiceName, allocInfo, undefined)
		
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		// add classification
		list classIDs
		integer fClID = _settings.FinanceAstCompoundInvoicesClassificationID
		classIDs = list.setAdd(classIDs, fClID)
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications(prgCtx, newNode.pID, classIDs, {199, 196})
		if (res.ok)
			
			.updateClassifyInherit(prgCtx, false, newNode.pID, fClID)
		end
		
		return assoc{"ok" : true, "status" : "", "node":newNode}
	end
	
	function assoc getParentForApprovalMemorandum(object prgCtx, dapiNode parentNode, string parentInvoiceName, assoc _settings)
		
		dynamic FCApprovalSettings	=	$KPOFIN.Utils.getFCApprovalSettings(prgCtx)
		
		if (!isDefined(FCApprovalSettings))
			
			return assoc{"ok" : false, "status" : "Settings for FC approval isn't filled.", "node" : undefined}
		end
		//create folder by admin
		assoc res = .getChildFolderByName($SSCOMMON.Utils.getAdminPrgCtx(), parentNode.pID, FCApprovalSettings.folderNameForDepartmentFCAMemorandum)
		if (!res.ok)
			
			return res
		end
		
		parentNode = res.node
		
		//get node by user contex
		parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentNode.pID)
		if (isError(parentNode))
			
			string err = Str.String(parentNode)
			return assoc{"ok" : false, "status" : err}
		end
		
		return .getParentInvoice(prgCtx, parentNode, parentInvoiceName, _settings)
	end
	
	function assoc getParentInvoice(object prgCtx, dapiNode parentNode, string parentInvoiceName, assoc _settings) 
		
		string sqlStr = str.format("select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'", parentNode.pID, Str.ReplaceAll(parentInvoiceName, "'", "''"))
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : res.errMsg + str.format(" SQL:[%1]", sqlStr)}
		end
		dynamic parentInvNode
		if (length(res.data) > 0)
			
			parentInvNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID)
			if (isError(parentInvNode))
				
				string err = "Error: " + \
					Error.ErrorToString(parentInvNode) + \
						str.format("Error description: getNodeByID ID= %1 ", res.data[1].DataID)
				return assoc{"ok" : false, "status" : err}
			end
			
			return assoc{"ok" : true, "status" : "", "node":parentInvNode}
		end
		
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem(136)
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc(parentNode, parentInvoiceName, allocInfo, undefined)
		
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		newNode = res.node
		inheritNode = parentNode//res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
		if (!res.ok)
			
			return assoc{"ok" : false, "status" : str.format("[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String(res.errMsg))}
		end
		
		// add classification
		list classIDs
		integer fClID = _settings.FinanceCompoundInvoicesClassificationID
		classIDs = list.setAdd(classIDs, fClID)
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications(prgCtx, newNode.pID, classIDs, {199, 196})
		if (res.ok)
			
			.updateClassifyInherit(prgCtx, false, newNode.pID, _settings.FinanceCompoundInvoicesClassificationID)
		end
		
		return assoc{"ok" : true, "status" : "", "node":newNode}
	end
	
	function assoc updateClassifyInherit(Object prgCtx, boolean inheritFlag, integer nodeID, integer CID)
		
		string sqlStr = "UPDATE LLClassify SET InheritFlag = %1 WHERE ID = %2 AND CID = %3"
		sqlStr = str.format(sqlStr, (inheritFlag)?1:0, nodeID, CID)
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
	end
	
	function dynamic getSettings(Object prgCtx)
		
		return CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'Invoices')
	end
	
	function dynamic getAstanaSettings(Object prgCtx)
		
		return CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'AstanaInvoicesSettings')
	end
	
	function dynamic getTRSettings(Object prgCtx)
		
		return CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'TRSettings')
	end
	
	function dynamic getFCApprovalSettings(Object prgCtx)
		
		return  CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'FCApprovalSettings')
	end
	
	function dynamic getFCOrigDocTrackSettings(Object prgCtx)
		
		return CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'FCOrigDocTrackSettings')
	end
	
	function dynamic getAstanaInvoicesSettings(Object prgCtx)
		
		return CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'AstanaInvoicesSettings')
	end
	
	function dynamic getSAPSettings(Object prgCtx)
		
		return CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'InvoicesSAPSettings')
	end
	
	function dynamic getBTPIntegrationSettings(Object prgCtx)
		
		return CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'BTPIntegrationSettings')
	end
	
	function dynamic getUploadExternalInvoicesForUserSettings( Object prgCtx )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofin', 'UploadExternalInvoicesForUserSettings' )
		return settings
	end
	
	function dynamic getInvPermMapSettings(Object prgCtx)
		
		dynamic settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'InvoicesPermMap')
		string sqlStr = "select [status], [logicalParent], [sourceType], [source], [sourceName], [see],[seeContent], [edit], [add], [fullAccess] from [KPO_FIN_Invoice_Permissions_Map] order by [status] desc"
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (settings)
			
			settings.map = {}
		end
		if (res.ok && settings)
			
			record rec
			integer i
			for (i = 1; i <= length(res.data); i +=1)
				
				rec = res.data[i]
				rec.see = (rec.see == 1)
				rec.seeContent = (rec.seeContent == 1)
				rec.edit = (rec.edit == 1)
				rec.add = (rec.add == 1)
				rec.fullAccess = (rec.fullAccess == 1)
			end
			settings.map = res.data
		end
		return settings
	end
	
	function assoc getInvoiceTypes(Object prgCtx)
		
		String sqlStr = "select [Attr_RecordID] id, [Attr_InvoiceType] name from [KPO_FIN_InvoiceTypes]"
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
	end
	
	function assoc getAllAstInvoiceStatuses(Object prgCtx)
		
		String sqlStr = "select [Attr_RecordID] id, [Attr_Status] name from [KPO_FIN_AstanaInvoiceStatuses]"
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
	end
	
	function assoc getAllInvoiceStatuses(Object prgCtx)
		
		String sqlStr = "select [Attr_RecordID] id, [Attr_Status] name from [KPO_FIN_InvoiceStatuses]"
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
	end
	
	function dynamic getAttrIDFromXMLMap(List map, string tagName, string valueTagName)
		
		integer i = 1;
		dynamic attrId
		for (i = 1; i <= length(map); i += 1)
			if (map[i].TagName == tagName && map[i].ValueTagName == valueTagName)
				
				attrId = map[i].AttrID
				break
			end
		end
		
		return attrId
	end
	
	function assoc checkExistInvoice(object prgCtx, assoc settings, string RegNum)
		
		integer invoicesRootFolderID = settings.invParentID,
				treasureRootFolderID = settings.invTreasureParentID,
				archiveRootFolderID = settings.invArchiveParentID,
				ESFRegNumAttributeID = settings.ESFRegNumAttributeID,
				FinanceInvoicesCategoryID = settings.FinanceInvoicesCategoryID
		string sqlStr = "select distinct dt.ParentID from DTree dt " + \
						"inner join DTreeAncestors an on an.DataID = dt.DataID " + \
						"left join LLAttrData ll on ll.ID = dt.DataID " + \
						"where dt.Deleted = 0 and an.AncestorID in (%1) and ll.DefID = %2 " + \
						"and dt.SubType = 144 and ll.AttrID = %3 and UPPER(ll.ValStr) like UPPER(N'%%%4%%')"
		sqlStr = str.format(sqlStr,
			str.string(invoicesRootFolderID) + ", " +
			str.string(treasureRootFolderID) + ", " +
			str.string(archiveRootFolderID),
			FinanceInvoicesCategoryID, ESFRegNumAttributeID, RegNum)
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( res.ok && length( res.data ) > 0 )
			Integer compoundID = res.data[1].ParentID
			sqlStr = "select t5.Name + ' > ' + t4.Name + ' > ' + t3.Name + ' > ' + t2.Name + ' > ' + t1.Name NodePath from DTree t1 " + \
					 "left join DTree t2 on t2.DataID = t1.ParentID " + \
					 "left join DTree t3 on t3.DataID = t2.ParentID " + \
					 "left join DTree t4 on t4.DataID = t3.ParentID " + \
					 "left join DTree t5 on t5.DataID = t4.ParentID " + \
					 "where t1.DataID = %1"
			sqlStr = str.format( sqlStr, compoundID )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			string nodePath = ""
			if( res.ok && length( res.data ) > 0 )
				nodePath = res.data[ 1 ].NodePath
			end
			return assoc{"ok" : true, "errMsg" : "This invoice already exists: " + nodePath, "compoundID": compoundID }
		end
		return assoc{"ok" : false, "errMsg" : "" }
	end
	
	function assoc checkExistInvoiceByINVR( object prgCtx, assoc settings, string invr )
		integer invoicesRootFolderID = settings.invParentID,
				treasureRootFolderID = settings.invTreasureParentID,
				archiveRootFolderID = settings.invArchiveParentID,
				BTPReferenceIDAttributeID = settings.BTPReferenceIDAttributeID,
				FinanceInvoicesCategoryID = settings.FinanceInvoicesCategoryID
		string sqlStr = "select distinct dt.ParentID from DTree dt " + \
						"inner join DTreeAncestors an on an.DataID = dt.DataID " + \
						"left join LLAttrData ll on ll.ID = dt.DataID " + \
						"where dt.Deleted = 0 and an.AncestorID in (%1) and ll.DefID = %2 " + \
						"and dt.SubType = 144 and ll.AttrID = %3 and UPPER(ll.ValStr) like UPPER(N'%%%4%%')"
		sqlStr = str.format( sqlStr,
			str.string( invoicesRootFolderID ) + ", " +
			str.string( treasureRootFolderID ) + ", " +
			str.string( archiveRootFolderID ),
			FinanceInvoicesCategoryID, BTPReferenceIDAttributeID, invr )
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (res.ok && length(res.data) > 0)
			
			Integer compoundID = res.data[1].ParentID
			sqlStr = "select t5.Name + ' > ' + t4.Name + ' > ' + t3.Name + ' > ' + t2.Name + ' > ' + t1.Name NodePath from DTree t1 " + \
					 "left join DTree t2 on t2.DataID = t1.ParentID " + \
					 "left join DTree t3 on t3.DataID = t2.ParentID " + \
					 "left join DTree t4 on t4.DataID = t3.ParentID " + \
					 "left join DTree t5 on t5.DataID = t4.ParentID " + \
					 "where t1.DataID = %1"
			sqlStr = str.format(sqlStr, compoundID)
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
			string nodePath = ""
			if (res.ok && length(res.data) > 0)
				nodePath = res.data[ 1 ].NodePath
			end
			
			return assoc{"ok" : true, "errMsg" : "This invoice already exists: " + nodePath, "compoundID": compoundID}
		end
		
		return assoc{"ok" : false, "errMsg" : ""}
	end
	
	function assoc checkExistInvoiceByFIPostingYear(object prgCtx, string FI, string postingYear, assoc settings = undefined)
		
		if (isUndefined(settings))
			settings = .GetSettings(prgCtx)
		end
		//FinanceInvoicesCategoryID
		//ESFRegNumAttributeID
		//invParentID
		integer invoicesRootFolderID = settings.invParentID,
				treasureRootFolderID = settings.invTreasureParentID,
				archiveRootFolderID = settings.invArchiveParentID,
				FIAttributeID = settings.FIAttributeID,
				PostingYearAttributeID = settings.PostingYearAttributeID,
				FinanceInvoicesCategoryID = settings.FinanceInvoicesCategoryID
				
		string sqlStr = "select distinct dt.DataID, dt.ParentID from DTree dt " + \
						"inner join DTreeAncestors an on an.DataID = dt.DataID " + \
						"left join LLAttrData ll on ll.ID = dt.DataID and ll.DefID = %2 and ll.AttrID = %3 " + \
						"left join LLAttrData ll2 on ll2.ID = dt.DataID and ll.DefID = %2 and (ll2.AttrID = %5/*PostingYear*/) and ll2.ValInt is not null " + \
						"left join KPO_FIN_InvoiceYears py on py.Attr_RecordID = ll2.ValInt and py.Attr_Year = N'%%%6%%' " + \
						"inner join (SELECT lmax.ID, max(lmax.VerNum) AS v " + \
    					"FROM LLAttrData lmax GROUP BY lmax.ID) mrev on ll.ID = mrev.ID and ll.VerNum = mrev.v and ll2.ID = mrev.ID and ll2.VerNum = mrev.v " + \
						"where dt.Deleted = 0 and an.AncestorID in (%1) " + \
						"and dt.SubType = 144 and ll.ValStr like N'%%%4%%'"
						
		sqlStr = str.format(sqlStr,
			str.string(invoicesRootFolderID) + ", " +
			str.string(treasureRootFolderID) + ", " +
			str.string(archiveRootFolderID),
			FinanceInvoicesCategoryID,
			FIAttributeID,
			FI, PostingYearAttributeID,
			postingYear)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		
		return res
	end 
	
	function assoc createFolder(Object prgCtx, string name, Dynamic parent, boolean skipIfExists = false)
		
		dapinode newFolder
		if Type(parent) == IntegerType
			
			parent = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parent)
		end
		if (isError(parent))
			
			return assoc{"ok":false, "errMsg" : "Cannot get parent node ID = " + str.string(parent)}
		end
		
		assoc res = $LLIAPI.NodeUtil.IsNameUnique(name, parent)
		
		if (!res.ok)
			
			//exists 
			if skipIfExists
				
				newFolder = DAPI.GetNode(name, parent)
				if (isError(newFolder))
					
					return assoc{"ok":false, "errMsg" : Str.Format("Cannot get node '%1' : %2", name, str.string(newFolder))}
				end
			else
				
				return assoc{"ok" : false, "errMsg" : Str.Format("Folder with name '%1' already exists", name)}
			end
		else
			// Create Folder
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(0)
			assoc createNodeInfo
			createNodeInfo = assoc{"InheritNode": parent}
			Assoc allocInfo = Assoc.CreateAssoc()
			allocInfo.inheritNode = parent
			res = llnode.NodeAlloc(parent, name, allocInfo, undefined)
			dapinode newNode
			if (!res.ok)
				
				return assoc{"ok" : FALSE, "errMsg" : res.errMsg}
			end
			newNode = res.node
			res = llnode.NodeCreate(newNode, parent, createNodeInfo, FALSE, undefined)
			if (!res.ok)
				
				return assoc{"ok" : false, "errMsg" : res.errMsg}
			end
			
			newFolder = newNode
		end
		
		return assoc{"ok":true, "node" : newFolder}
	end
	
	function Assoc CreateNode(object prgCtx, Dynamic parentNode, String nodeName, Assoc fileInfo)
		
		if (isUndefined(nodeName) || nodeName == '')
			
			nodeName = str.string(Math.Random(10000)) + "_" + str.string(Math.Random(10000))+ "_" + str.string(Math.Random(10000))+ "_" + str.string(Math.Random(10000))
		end
		Assoc retVal = Assoc{"ok":false, "errMsg":Undefined}
		Dynamic res
		
		if Type(parentNode) == IntegerType
			
			parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentNode)
		end
		DAPINODE	inheritNode = parentNode
		Assoc createInfo
		
		DAPINODE newNode
		Object WebNode = $WebNode.WebNodes.GetItem(144)
		Object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc(parentNode, nodeName, allocInfo, undefined)
		
		if (res.ok)
			
			newNode = res.node
			inheritNode = res.inheritNode
		else
			
			retVal.errMsg = [KPOFIN_ERRORS.CannotAllocateNode] + " " + Str.String(res.errMsg)
			return retVal
		end
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
		if (!res.ok)
			
			retVal.errMsg = [KPOFIN_ERRORS.CannotCreateNode] + " " + Str.String(res.errMsg)
			return retVal
		end
		retVal.value = newNode
		
		//Add version
		Assoc versionInfo  = Assoc.CreateAssoc()
		versionInfo.filename = fileInfo.file_filename
		//versionInfo.fileType = fileInfo.pFileType //determined automatically
		versionInfo.mimeType = fileInfo.file_content_type
		versionInfo.VersionFile = fileInfo.file
		versionInfo.platform = DAPI.PLATFORM_WINDOWS
		/*
		if (llNode.IsMajorMinorNode( prgCtx.DSession(), newNode))
			versionInfo.IsMajorVersion = TRUE
		end
		*/
		res = llNode.NodeAddVersion(newNode, versionInfo)
		if (!res.ok)
			
			DAPI.DeleteNode(newNode)
			retVal.errMsg = [KPOFIN_ERRORS.CannotCreateVersion] + " " + Str.String(res.errMsg)
			return retVal
		end
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc ParseXML(object prgCtx, DAPINODE newNode, String fileSelect)
		
		Assoc retVal = Assoc{"ok" : false, "errMsg" : Undefined}
		Dynamic res
		
		res = $kpofin.XMLUtils.ParseXMLFile(prgCtx, fileSelect)
		if !res.ok
			
			return res
		end
		
		Assoc xmlInfo = res.data
		retVal.data = {}
		
		if !IsFeature(xmlInfo, "invoiceSet")
			retVal.errMsg = "Not valid xml"
			return retVal
		end
		Assoc invoiceItem
		String invoiceInfoName
		for invoiceInfoName in Assoc.Keys(xmlInfo.invoiceSet)
			
			invoiceItem = assoc{}
			invoiceItem.invoiceId = xmlInfo.invoiceSet.(invoiceInfoName).invoiceId
			invoiceItem.registrationNumber = xmlInfo.invoiceSet.(invoiceInfoName).registrationNumber
			
			res = $kpofin.XMLUtils.ParseXMLString(prgCtx, xmlInfo.invoiceSet.(invoiceInfoName).invoiceBody)
			if !res.ok
				
				return res
			end
			
			invoiceItem.invoiceBody = res.data
			retVal.data = {@retVal.data, invoiceItem}
		end	
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc ParseAoAXML(object prgCtx, DAPINODE newNode, String fileSelect)
		
		Assoc retVal = Assoc{"ok" : false, "errMsg" : Undefined}
		Dynamic res
		
		res = $kpofin.XMLUtils.ParseXMLFile(prgCtx, fileSelect)
		if !res.ok
			
			return res
		end
		
		Assoc xmlInfo = res.data
		retVal.data = {}
		
		if !IsFeature(xmlInfo, "awpSet")
			
			retVal.errMsg = "Not valid xml"
			return retVal
		end
		Assoc aoaItem
		String aoaKey
		
		for aoaKey in Assoc.Keys(xmlInfo.awpSet)
			
			aoaItem = xmlInfo.awpSet.(aoaKey)
			retVal.data = aoaItem 
		 end	
		
		retVal.ok = true
		 
		return retVal
	end
	
	function Assoc getUsersOfGroup(object prgCtx, integer groupID)
		
		String sqlStr = "with groups as (" +
								"select kf.ID from KUAF kf where kf.ID = %1 " +
								"union all " +
								"select kc.ChildID from KUAFChildren kc " +
								"join KUAF kf on kf.ID = kc.ChildID and kf.Type = 1 " +
								"join groups gr on gr.ID = kc.ID), " +
							"Data(id,name) as (" +
								"select distinct kf.ID as id, ' ' + IsNull(kf.LastName,'') + ' ' + IsNull(kf.FirstName,'') + ' (' + IsNull(kf.Name,'') + ')' as text from KUAF kf " +    
								"join KUAFChildren kc on kf.ID = kc.ChildID " +
						"where kf.Type = 0 and kc.ID in (select ID from groups)) select * from Data  order by name asc"
		
		sqlStr = Str.format(sqlStr, groupID)
						
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
	end
	
	function String checkUser(Object prgCtx, String userName)
		
		String stmt = Str.Format("select k.Name from KUAF k where UPPER(k.Name) = UPPER('%1') and k.Type = 0 and k.Deleted = 0", userName)
		Assoc result = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt, false)
		
		if result.ok && length(result.data) > 0
			return result.data[1].Name
		else
			return Undefined
		end
	end
		
	function Assoc getUserSession(Object prgCtx, String userAcc)
		
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		String validUserAcc = .checkUser(prgCtx, userAcc)
		
		if IsUndefined(validUserAcc)
			
			retVal.ok = false
			retVal.errMsg = Str.Format("Cannot find active user '%1' account", userAcc)
			return retVal
		end
		assoc resPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx(validUserAcc)
		if (resPrgCtx.ok)
			
			//get user session
			retVal.data = resPrgCtx.pSession
		else
			retVal.ok = false
			retVal.errMsg = Str.Format("Cannot allocate user '%1' session", validUserAcc)
			return retVal
		end
		
		return retVal
	end
	
	function Assoc XMLInfoToDB(object prgCtx, RecArray xmlInfo)
		
		Assoc retVal = Assoc{"ok":false, "errMsg":Undefined}
		Dynamic res, checkRes
		Record xmlInfoRow
		string checkSQL
		String insertSQL = "insert into KPO_FIN_InvoiceAndXml (registrationNumber, sessionID, status, xmlDataID, invUploadDate, content) values (:A1, :A2, :A3, :A4, NULL, :A5)"
		String updateSQL = "update KPO_FIN_InvoiceAndXml set sessionID = :A1, status = :A2, xmlDataID = :A3, xmlUploadDate = :A4, content = :A5" + \
								" where registrationNumber = :A6"
		
		for xmlInfoRow in xmlInfo
			
			checkSQL = "select [ID],[invDataID], [registrationNumber] from [KPO_FIN_InvoiceAndXml] where [registrationNumber] = N'%1'"
			checkSQL = str.format(checkSQL, xmlInfoRow.registrationNumber)
			
			checkRes = $SSCOMMON.Utils.execSQL(prgCtx, this, checkSQL, false)
			integer len = (checkRes.ok) ? length(checkRes.data) : 0;
			if (checkRes.ok && len == 0)
				
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, insertSQL, false, {xmlInfoRow.registrationNumber,
																			xmlInfoRow.sessionID,
																			xmlInfoRow.status,
																			xmlInfoRow.xmlDataID,
																			xmlInfoRow.content})
			else
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {xmlInfoRow.sessionID,
																				xmlInfoRow.status,
																				xmlInfoRow.xmlDataID,
																				xmlInfoRow.xmlUploadDate,
																				xmlInfoRow.content,
																				xmlInfoRow.registrationNumber})
				if !res.ok
					return res
				end
			end
		end
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc INVInfoToDB(object prgCtx, Assoc invInfo, integer sessionID = undefined)
		
		assoc retVal = Assoc{"ok":false, "errMsg":Undefined}
		dynamic res, checkRes
		
		string checkSQL
		if (sessionID)
			
			checkSQL = "select [ID],[invDataID], [registrationNumber] from [KPO_FIN_InvoiceAndXml] where [registrationNumber] like N'%%%1' and sessionID = %2"
			checkSQL = str.format(checkSQL, invInfo.registrationNumber, sessionID)
		else
			
			checkSQL = "select [ID],[invDataID], [registrationNumber] from [KPO_FIN_InvoiceAndXml] where [registrationNumber] like N'%%%1'"
			checkSQL = str.format(checkSQL, invInfo.registrationNumber)
		end
		
		checkRes = $SSCOMMON.Utils.execSQL(prgCtx, this, checkSQL, false)
		integer len = (checkRes.ok) ? length(checkRes.data) : 0;
		if (checkRes.ok && len == 0)
			
			string insertSQL =	"insert into KPO_FIN_InvoiceAndXml " + 
								"(registrationNumber, sessionID, status, errMsg, invDataID, xmlUploadDate) values (:A1, :A2, :A3, :A4, :A5, :A6)"
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, insertSQL, false, {invInfo.registrationNumber,
																			invInfo.sessionID,
																			invInfo.status,
																			invInfo.errMsg,
																			invInfo.invDataID,
																			undefined})
		else
			
			string updateSQL
			if (len == 1)
				
				updateSQL = "update KPO_FIN_InvoiceAndXml set sessionID = :A1, status = :A2, invDataID = :A3, invUploadDate = :A4, errMsg = :A5" + \
									" where registrationNumber like N'%%%1'"
				updateSQL = str.format(updateSQL, invInfo.registrationNumber)
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {invInfo.sessionID,
																				invInfo.status,
																				invInfo.invDataID,
																				invInfo.invUploadDate,
																				invInfo.errMsg})
			end
			if (len > 1)
				
				integer i
				string newName
				dapinode node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, invInfo.invDataID)
				dapinode pNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID)
				updateSQL = "update KPO_FIN_InvoiceAndXml set sessionID = :A1, status = :A2, invDataID = :A3, invUploadDate = :A4, errMsg = :A5" + \
							" where [ID] = :A6"
				integer numCons = 1
				for (i = 1; i<=len; i+=1)
					
					if (i == 1)
						
						//rename and update
						res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {invInfo.sessionID,
																				invInfo.status,
																				invInfo.invDataID,
																				invInfo.invUploadDate,
																				invInfo.errMsg,
																				checkRes.data[1].ID})
						if (res.ok)
							object llNode = $LLIApi.LLNodeSubsystem.GetItem(144)
							assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames(prgCtx, invInfo.invDataID)
							assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue(prgCtx, invInfo.invDataID)
							newName = checkRes.data[1].registrationNumber
							if (nodeRetInfo.ok == true && multilingualName.ok == true && Length(Assoc.Keys(multilingualName.names)) > 0)
								
								Assoc newNames
								dynamic l
								for l in Assoc.Keys(multilingualName.names)
									
									newNames.(l) = newName
								end
								llnode.NodeRename(pNode, newNames)
							else
								llnode.NodeRename(pNode, newName)
							end
						end
					elseif (i == numCons)
						
						//copy node
						newName = checkRes.data[numCons].registrationNumber
						dapinode ppNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, pNode.pParentID)
						
						object _llnode = $LLIAPI.LLNodeSubsystem.GetItem(pNode.pSubType)
						assoc cRes = _llnode.NodeCopy(pNode, ppNode, DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV, newName)
						if (!cRes.ok)
							return assoc{"ok":false, "errMsg":undefined}
						end
						pNode = cRes.newNode
						/*
						pNode = DAPI.CopyNode(pNode, ppNode,  DAPI.COPY_NODE, newName)
						if (isError(pNode))
							return assoc{"ok":false, "errMsg":undefined}
						end
						*/
						
						//search new node
						string sqlSrch = "select DataID from [DTree] where [ParentID] = %1"
						sqlSrch = str.format(sqlSrch, pNode.pID)
						assoc resSrch = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlSrch, false)
						invInfo.invDataID = (resSrch.ok && length(resSrch.data) > 0) ?  resSrch.data[1].DataID : undefined
						//update Record
						res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {invInfo.sessionID,
																				invInfo.status,
																				invInfo.invDataID,
																				invInfo.invUploadDate,
																				invInfo.errMsg,
																				checkRes.data[numCons].ID})
						// add classification
						dynamic settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'Invoices')
						list classIDs = {settings.FinanceCompoundInvoicesClassificationID, settings.FinanceInvoicesClassificationID}
						$CLASSIFICATION.ClassificationUtils.ApplyClassifications(prgCtx, invInfo.invDataID, classIDs, {199, 196})
					end
					
					numCons = numCons + 1
				end
			end
		end
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc AoAXMLInfoToDB(object prgCtx, RecArray xmlInfo)
		Assoc retVal = Assoc{"ok":false, "errMsg":Undefined}
		Dynamic res, checkRes
		Record xmlInfoRow
		string checkSQL
		String insertSQL = "insert into KPO_FIN_AoAAndXml (registrationNumber, sessionID, status, xmlDataID, invUploadDate, content) values (:A1, :A2, :A3, :A4, NULL, :A5)"
		String updateSQL = "update KPO_FIN_AoAAndXml set sessionID = :A1, status = :A2, xmlDataID = :A3, xmlUploadDate = :A4, content = :A5" + \
								" where registrationNumber = :A6"
		
		for xmlInfoRow in xmlInfo
			
			checkSQL = "select [ID],[invDataID], [registrationNumber] from [KPO_FIN_AoAAndXml] where [registrationNumber] = N'%1'"
			checkSQL = str.format(checkSQL, xmlInfoRow.registrationNumber)
			
			checkRes = $SSCOMMON.Utils.execSQL(prgCtx, this, checkSQL, false)
			integer len = (checkRes.ok) ? length(checkRes.data) : 0;
			if (checkRes.ok && len == 0)
			
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, insertSQL, false, {xmlInfoRow.registrationNumber,
																			xmlInfoRow.sessionID,
																			xmlInfoRow.status,
																			xmlInfoRow.xmlDataID,
																			xmlInfoRow.content})
			else
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {xmlInfoRow.sessionID,
																				xmlInfoRow.status,
																				xmlInfoRow.xmlDataID,
																				xmlInfoRow.xmlUploadDate,
																				xmlInfoRow.content,
																				xmlInfoRow.registrationNumber})
				if !res.ok
					return res
				end
			end
		end
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc AoAInfoToDB(object prgCtx, Assoc invInfo, integer sessionID = undefined)
		assoc retVal = Assoc{"ok":false, "errMsg":Undefined}
		dynamic res, checkRes
		
		string checkSQL
		if (sessionID)
			
			checkSQL = "select [ID],[invDataID], [registrationNumber] from [KPO_FIN_AoAAndXml] where [registrationNumber] like N'%%%1' and sessionID = %2"
			checkSQL = str.format(checkSQL, invInfo.registrationNumber, sessionID)
		else
			
			checkSQL = "select [ID],[invDataID], [registrationNumber] from [KPO_FIN_AoAAndXml] where [registrationNumber] like N'%%%1'"
			checkSQL = str.format(checkSQL, invInfo.registrationNumber)
		end
		
		checkRes = $SSCOMMON.Utils.execSQL(prgCtx, this, checkSQL, false)
		integer len = (checkRes.ok) ? length(checkRes.data) : 0;
		if (checkRes.ok && len == 0)
			
			string insertSQL =	"insert into KPO_FIN_AoAAndXml " + 
								"(registrationNumber, sessionID, status, errMsg, invDataID, xmlUploadDate) values (:A1, :A2, :A3, :A4, :A5, :A6)"
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, insertSQL, false, {invInfo.registrationNumber,
																			invInfo.sessionID,
																			invInfo.status,
																			invInfo.errMsg,
																			invInfo.invDataID,
																			undefined})
		else
			
			string updateSQL
			if (len == 1)
				
				updateSQL = "update KPO_FIN_AoAAndXml set sessionID = :A1, status = :A2, invDataID = :A3, invUploadDate = :A4, errMsg = :A5" + \
									" where registrationNumber like N'%%%1'"
				updateSQL = str.format(updateSQL, invInfo.registrationNumber)
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {invInfo.sessionID,
																				invInfo.status,
																				invInfo.invDataID,
																				invInfo.invUploadDate,
																				invInfo.errMsg})
			end
			if (len > 1)
				
				integer i
				string newName
				dapinode node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, invInfo.invDataID)
				dapinode pNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID)
				updateSQL = "update KPO_FIN_AoAAndXml set sessionID = :A1, status = :A2, invDataID = :A3, invUploadDate = :A4, errMsg = :A5" + \
							" where [ID] = :A6"
				integer numCons = 1
				for (i = 1; i<=len; i+=1)
					
					if (i == 1)
						
						//rename and update
						res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {invInfo.sessionID,
																				invInfo.status,
																				invInfo.invDataID,
																				invInfo.invUploadDate,
																				invInfo.errMsg,
																				checkRes.data[1].ID})
						if (res.ok)
							
							object llNode = $LLIApi.LLNodeSubsystem.GetItem(144)
							assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames(prgCtx, invInfo.invDataID)
							assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue(prgCtx, invInfo.invDataID)
							newName = checkRes.data[1].registrationNumber
							if (nodeRetInfo.ok == true && multilingualName.ok == true && Length(Assoc.Keys(multilingualName.names)) > 0)
								
								Assoc newNames
								dynamic l
								for l in Assoc.Keys(multilingualName.names)
									newNames.(l) = newName
								end
								llnode.NodeRename(pNode, newNames)
							else
								llnode.NodeRename(pNode, newName)
							end
						end
					elseif (i == numCons)
						
						//copy node
						newName = checkRes.data[numCons].registrationNumber
						dapinode ppNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, pNode.pParentID)
						
						object _llnode = $LLIAPI.LLNodeSubsystem.GetItem(pNode.pSubType)
						assoc cRes = _llnode.NodeCopy(pNode, ppNode, DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV, newName)
						if (!cRes.ok)
							
							return assoc{"ok":false, "errMsg":undefined}
						end
						pNode = cRes.newNode
						/*
						pNode = DAPI.CopyNode(pNode, ppNode,  DAPI.COPY_NODE, newName)
						if (isError(pNode))
							return assoc{"ok":false, "errMsg":undefined}
						end
						*/
						
						//search new node
						string sqlSrch = "select DataID from [DTree] where [ParentID] = %1"
						sqlSrch = str.format(sqlSrch, pNode.pID)
						assoc resSrch = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlSrch, false)
						invInfo.invDataID = (resSrch.ok && length(resSrch.data) > 0) ?  resSrch.data[1].DataID : undefined
						//update Record
						res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {invInfo.sessionID,
																				invInfo.status,
																				invInfo.invDataID,
																				invInfo.invUploadDate,
																				invInfo.errMsg,
																				checkRes.data[numCons].ID})
						// add classification
						dynamic settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'Invoices')
						list classIDs = {settings.FinanceCompoundInvoicesClassificationID, settings.FinanceInvoicesClassificationID}
						$CLASSIFICATION.ClassificationUtils.ApplyClassifications(prgCtx, invInfo.invDataID, classIDs, {199, 196})
					end
					
					numCons = numCons + 1
				end
			end
		end
		
		retVal.ok = true
		return retVal
	end
	
	function assoc UpdateINVStatus(object prgCtx, String registrationNumber, Integer status, String errMsg = Undefined)
		
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}
		String updateSQL = "update KPO_FIN_InvoiceAndXml set status = :A1, errMsg = :A2" + \
								" where registrationNumber = :A3"
		Assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {status, errMsg, registrationNumber})
		if !res.ok
			
			return res
		end
		
		return retVal
	end
	
	function assoc UpdateAoAStatus(object prgCtx, String registrationNumber, Integer status, String errMsg = Undefined)
		
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}
		String updateSQL = "update KPO_FIN_AoAAndXml set status = :A1, errMsg = :A2" + \
								" where registrationNumber = :A3"
		Assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateSQL, false, {status, errMsg, registrationNumber})
		if !res.ok
			
			return res
		end
		
		return retVal
	end
	
	function assoc InsertParsePDFInvoices(object prgCtx, String sessionID, Integer srcID)
		
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}
		String stmt = Str.Format("insert into KPO_FIN_ParsePDFInvoces (sessionID, srcID) values ('%1', %2)", sessionID, srcID)
		Assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt, false)
		if !res.ok
			
			return res
		end
		
		return retVal
	end
	
	function assoc UpdateParsePDFInvoices(object prgCtx, Assoc updateInfo)
		
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}
		String stmt = "update KPO_FIN_ParsePDFInvoces set status = :A1, statusText = :A2, parsedDate = :A3, completeDate = :A4, dataIDs = :A5 where sessionID = :A6"
			
		Assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt, false, {updateInfo.status,
																		updateInfo.statusText,
																		updateInfo.parsedDate,
																		updateInfo.completeDate,
																		Str.String(updateInfo.dataIDs),
																		updateInfo.sessionID})
		if !res.ok
			
			return res
		end
		
		return retVal
	end
	
	function assoc getParsePDFInvoices(object prgCtx, String sessionID)
		
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}
		String stmt = Str.Format("select * from KPO_FIN_ParsePDFInvoces where sessionID = '%1'", sessionID)
		Assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt, false)
		if !res.ok
			
			return res
		end
		
		if length(res.data) == 0
			
			return assoc{"ok":false, "errMsg": Str.Format("Unknown status for session %1", sessionID)}
		end
		
		retVal.data = Assoc.FromRecord(res.data[1])
		
		return retVal
	end
	
	function String getNodeCatUrl(Dynamic nodeID, String hostUrl)
		
		String retVal = "#"
		String strNodeID
		if Type(nodeID) != StringType
			
			strNodeID = Str.ValueToString(nodeID)
		else
			
			strNodeID = nodeID
		end
		
		if strNodeID != '0'
			
			retVal = hostUrl + "?func=ll&objId="+ strNodeID + \
					"&objAction=attrvaluesedit&version=1&nexturl=%2Fotcs%2Fcs%2Eexe%3Ffunc%3Dll%26objId%3D" + strNodeID + \
					"%26objAction%3Doverview"
		end
		
		return retVal
	end
	
	function Assoc reorganizeNode(object prgCtx, dapinode targetCompaund, dapinode sourceInvNode, boolean newNodeFirst = true)
		
		String sqlStr = str.format("select DataID, Ordering from DTree where ParentID = %1 and DataID != %2 order by Ordering desc", targetCompaund.pID, sourceInvNode.pID)
		
		Dynamic res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (!res.ok)
			
			return res
		end
		
		Assoc orderAssoc = assoc{'compact':true, sourceInvNode.pID:1} // compact - means like standard option Sequential Renumbering (1,2,3)
		if Length(res.data) > 0
			
			Record rec
			if newNodeFirst
				
				for rec in res.data
					
					orderAssoc.(rec.DataID) = rec.Ordering + 1
				end
			else
				// new node takes last order
				orderAssoc.(sourceInvNode.pID) = res.data[1].Ordering + 1
				for rec in res.data
					
					orderAssoc.(rec.DataID) = rec.Ordering
				end
			end
		end
		
		res = $LLIAPI.LLNodeSubsystem.GetItem(136).NodeReorganize(targetCompaund, orderAssoc)
		if (!res.ok)
			
			return res
		end
		
		return Assoc{"ok":true, "errMsg":undefined}
	end
	
	function assoc runClearAsyncReports(Object prgCtx, Integer agentID = 9037)
		
		string	logFile = Str.Format("C:\OPENTEXT\logs\agents\%1_ClearAsyncReports.txt", agentID)
		assoc	ret = assoc{"ok": true, "errMsg":""}
		$SSCOMMON.Utils.AgentLog("---> Agent start", logFile)
		
		Dynamic		settings	=	.getFCOrigDocTrackSettings(prgCtx)
		if IsUndefined(settings)
			
			ret.ok = false
			ret.errMsg = "Err: Can't read settings"
			$SSCOMMON.Utils.AgentLog(ret.errMsg, logFile)
			return ret
		end
		
		string sqlStr = "select * from DTree dt where dt.ParentID = %1"
		sqlStr = str.format(sqlStr,	settings.asyncReportFolderID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		
		if (!res.ok)
			
			$SSCOMMON.Utils.AgentLog("Error: " + res.errMsg, logFile)
			$SSCOMMON.Utils.AgentLog("---> Agent end", logFile)
			return res
		end
		
		Record rec
		DAPINODE theNode
		
		for rec in res.data
			
			theNode = DAPI.GetNodeByID(prgCtx.DapiSess(), rec.DataID)
			
			if IsError(theNode) || IsUndefined(theNode)
				
				$SSCOMMON.Utils.AgentLog(Str.Format("Error: Cant remove file %1 %2: not found", rec.DataID, rec.Name), logFile)
				continue
			end
			
			if IsError(DAPI.DeleteNode(theNode))
				
				$SSCOMMON.Utils.AgentLog(Str.Format("Error: Cant remove file %1 %2", rec.DataID, rec.Name), logFile)
				continue
			end
			
			$SSCOMMON.Utils.AgentLog(Str.Format("Success: Removed %1 %2", rec.DataID, rec.Name), logFile)
		end
			
		$SSCOMMON.Utils.AgentLog("---> Agent end", logFile)
		return assoc{"ok":true}
	end
	
	function assoc runAgentFillClearAndArchivedDate(Object prgCtx, Integer agentID = 9032)
		
		string	logFile = Str.Format("C:\OPENTEXT\logs\agents\%1_FillClearAndArchivedDate.txt", agentID)
		assoc	ret = assoc{"ok": true, "errMsg":""}
		$SSCOMMON.Utils.AgentLog("---> Agent start", logFile)
		Dynamic		settings	=	.getSettings(prgCtx)
		if IsUndefined(settings)
			
			ret.ok = false
			ret.errMsg = "Err: Can't read settings"
			$SSCOMMON.Utils.AgentLog(ret.errMsg, logFile)
			return ret
		end
		
		integer treasureContainer = settings.invTreasureParentID,
				archiveContainer = settings.invArchiveParentID,
				clearingDateAttributeID = settings.ClearingDateAttributeID,
				financeInvoicesCategoryID = settings.FinanceInvoicesCategoryID,
				documentArchivedAttributeID = settings.DocumentArchivedAttributeID,
				financeInvoicesClassificationID = settings.FinanceInvoicesClassificationID,
				fIAttributeID = settings.FIAttributeID,
				postingYearAttributeID = settings.PostingYearAttributeID
				
		string sqlStr = "select distinct dt.DataID, ld1.ValStr [FI], py.Attr_Year [PostingYear] from DTreeAncestors da " +
						"left join DTree dt on dt.DataID = da.DataID " + 
						"inner join LLClassify lc on lc.ID = da.DataID and lc.CID = %1 " +
						"inner join LLAttrData ld on ld.ID = da.DataID and ld.DefID = %2 and (ld.AttrID = %3/*Archived*/ or ld.AttrID = %4/*Clearing*/) and ld.ValDate is null " +
						"inner join LLAttrData ld1 on ld1.ID = da.DataID and ld1.DefID = %2 and (ld1.AttrID = %7/*FI*/) and ld1.ValStr is not null " +
						"inner join LLAttrData ld2 on ld2.ID = da.DataID and ld2.DefID = %2 and (ld2.AttrID = %8/*PostingYear*/) and ld2.ValInt is not null " + 
						"left join KPO_FIN_InvoiceYears py on py.Attr_RecordID = ld2.ValInt " +
						"INNER JOIN (SELECT l2.ID, MAX(l2.VerNum) AS v " + 
    					"FROM LLAttrData l2 GROUP BY l2.ID) mrev ON ld1.ID = mrev.ID AND ld1.VerNum = mrev.v and ld2.ID = mrev.ID AND ld2.VerNum = mrev.v " +
						"where 1 = 1 " +
						"and (da.AncestorID = %5 or da.AncestorID = %6) " +
						"and dt.SubType = 144 " +
						"and 365 >= (DATEDIFF(day, getdate(), dt.ModifyDate))"
		sqlStr = str.format(sqlStr,	financeInvoicesClassificationID,
										financeInvoicesCategoryID,
										documentArchivedAttributeID,
										clearingDateAttributeID,
										treasureContainer, archiveContainer,
										fIAttributeID, postingYearAttributeID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		
		if (!res.ok)
			
			$SSCOMMON.Utils.AgentLog("Error: " + res.errMsg, logFile)
			$SSCOMMON.Utils.AgentLog("---> Agent end", logFile)
			
			return res
		end
		
		if (length(res.data) == 0)
			
			$SSCOMMON.Utils.AgentLog("Data for processing wasn't found" , logFile)
			$SSCOMMON.Utils.AgentLog("---> Agent end", logFile)
		end
		
		assoc sapSettings = $KPOFIN.Utils.getSAPSettings(prgCtx)
		if (!isFeature(sapSettings, 'SAPSystem') || !isFeature(sapSettings, 'SAPFM'))
			
			return assoc{"ok":false, "errMsg":"Incorrect settings."}
		end
		$SSCOMMON.Utils.AgentLog("sapSettings: " + Str.String(sapSettings), logFile)
		record r
		Integer i = 0, errors = 0, skipped = 0, processed = 0, fromSAP = 0
		RecArray BeFiYear = RecArray.Create({"Be", "Fi", "Year"})
		Assoc YearFiReverseMap = assoc{}
		for r in res.data
			
			if (r.postingYear == '' || isUndefined(r.postingYear))
				
				$SSCOMMON.Utils.AgentLog(Str.String(r.DataID) + " Error: Attribute Posting year isn't filled.", logFile)
				continue
			end
			
			string _FI = Str.Trim(r.FI)
			_FI = _FI[:10]
			RecArray.AddRecord(BeFiYear, {1000, _FI, r.postingYear})
			YearFiReverseMap.(r.postingYear + "_" + _FI) = r.DataID
			i += 1
			if i % sapSettings.BatchSize == 0 || i == length(res.data)
				
				assoc sapData = .getSAPDataByFIBatch(prgCtx, BeFiYear)
				if (!sapData.ok)
					
					$SSCOMMON.Utils.AgentLog("Error: " + res.errMsg, logFile)
					errors += 1
					break
				end
				if (length(sapData.SAPreturn) == 0)
					
					continue
				end
				fromSAP += length(sapData.SAPreturn)
				record row
				for row in sapData.SAPreturn
					string strClearingDate = row.CLEARING_DATE
					string strArchivedDate = row.ZZDATE_ARCH
					
					dynamic clearingDate, archivedDate
					
					if (strClearingDate)
						clearingDate = Date.StringToDate(strClearingDate, "%d.%m.%Y")
					end
					
					if (strArchivedDate)
						archivedDate = Date.StringToDate(strArchivedDate, "%d.%m.%Y")
					end
					if (!clearingDate && !archivedDate)
						
						skipped += 1
						//$SSCOMMON.Utils.AgentLog("SAP no return clear and archived datas.", logFile)
						continue
					end
					
					if (!isFeature(YearFiReverseMap, row.GJAHR + "_" + row.BELNR))
						
						skipped += 1
						$SSCOMMON.Utils.AgentLog("!!!!!" + row.GJAHR + "_" + row.BELNR + " ::: " + str.string(YearFiReverseMap.(row.GJAHR + "_" + row.BELNR)), logFile)
						continue
					end
					
					dynamic node = DAPI.GetNodeById(prgCtx.DSession().fSession, DAPI.BY_DATAID, YearFiReverseMap.(row.GJAHR + "_" + row.BELNR))
					
					if (isError(node))
						
						$SSCOMMON.Utils.AgentLog("Error: " + Error.ErrorToString(node) + " " + row.GJAHR + "_" + row.BELNR, logFile)
						errors += 1
						continue
					end
					
					object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
					assoc nodeData = llnode.NodeCategoriesGet(node)
					if (!nodeData.ok)
						
						$SSCOMMON.Utils.AgentLog("Error: nodeid=" + Str.String(YearFiReverseMap.(row.GJAHR + "_" + row.BELNR)) + " (" + row.GJAHR + "_" + row.BELNR + ") " + nodeData.errMsg, logFile)
						errors += 1
						continue
					end
					
					boolean needUpgrade = false 
					list savedClearingDate = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, financeInvoicesCategoryID, settings.clearingDateAttributeID)
					if (clearingDate && isUndefined(savedClearingDate[ 1 ]))
						needUpgrade = true
						$SSCOMMON.Utils.AgentLog("Clearing date has been filled. nodeid=" + Str.String(YearFiReverseMap.(row.GJAHR + "_" + row.BELNR)) + " (" + row.GJAHR + "_" + row.BELNR + ") ", logFile)
						$SSCOMMON.Utils.SetAttrValue(
							nodeData.attrData,
							settings.FinanceInvoicesCategoryID,
							settings.clearingDateAttributeID,
							clearingDate)
					end
					list savedArchivedDate = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, financeInvoicesCategoryID, settings.documentArchivedAttributeID)
					if (archivedDate && isUndefined(savedArchivedDate[ 1 ]))
						
						needUpgrade = true
						$SSCOMMON.Utils.AgentLog("Archived date has been filled. nodeid=" + Str.String(YearFiReverseMap.(row.GJAHR + "_" + row.BELNR)) + " (" + row.GJAHR + "_" + row.BELNR + ") ", logFile)
						$SSCOMMON.Utils.SetAttrValue(
							nodeData.attrData,
							settings.FinanceInvoicesCategoryID,
							settings.documentArchivedAttributeID,
							archivedDate)
					end
					if (needUpgrade)
						
						assoc updateRes =  llnode.NodeCategoriesUpdate(node, nodeData.attrData)
						if (!updateRes.ok)
							
							$SSCOMMON.Utils.AgentLog("Error:  nodeid=" + Str.String(YearFiReverseMap.(row.GJAHR + "_" + row.BELNR)) + " (" + row.GJAHR + "_" + row.BELNR + ") " + updateRes.errMsg, logFile)
							errors += 1
						else
							
							processed += 1
						end
					else
						
						skipped += 1
					end
				end
				
				BeFiYear = RecArray.Create({"Be", "Fi", "Year"})
				YearFiReverseMap = assoc{}
			end
		end
		
		$SSCOMMON.Utils.AgentLog(Str.Format("Total docs: %1, Returned from SAP: %2, Errors: %3, Skipped: %4, Processed: %5", length(res.data), fromSAP, errors, skipped, processed), logFile)
		$SSCOMMON.Utils.AgentLog("---> Agent end", logFile)
		
		return assoc{"ok":true}
	end
	
	function assoc runAgentInvoicesToUser(Object prgCtx, Integer agentID = 9031)
			
		string	logFile = Str.Format("C:\OPENTEXT\logs\agents\%1_FinInvoicesToUser.txt", agentID)
		assoc	ret = assoc{"ok": true, "errMsg":""}
		$SSCOMMON.Utils.AgentLog("---> Agent start", logFile)
		Dynamic		settings	=	.getSettings(prgCtx)
		if IsUndefined(settings)
			
			ret.ok = false
			ret.errMsg = "Err: Can't read settings"
			$SSCOMMON.Utils.AgentLog(ret.errMsg, logFile)
			return ret
		end
		
		Dynamic		agentSettings	=	CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpofin', 'agentInvoicesToUser')
		if IsUndefined(agentSettings)
			
			ret.ok = false
			ret.errMsg = "Err: Can't read agentInvoicesToUser settings"
			$SSCOMMON.Utils.AgentLog(ret.errMsg, logFile)
			return ret
		end
			
		String queryCompounds = " SELECT DISTINCT TOP 100 " +
			" dtparent.Name, dt.ParentID, dt.DataID, dt.Name, dt.SubType, dt.CreatedBy, dt.CreateDate, dt.ModifiedBy, dt.ModifyDate FROM DTree dt" +
			" inner join DTreeCore dtparent on dtparent.DataID = dt.ParentID" +
			" LEFT JOIN DTreeAncestors an2 ON an2.AncestorID = %1  AND dt.DataID = an2.DataID" +
			" INNER JOIN (SELECT dt2.DataID, dt2.Name, dt2.SubType FROM DTreeAncestors anc" +
			" INNER JOIN DTree dt2 " +
			"  ON dt2.DataID = anc.DataID AND anc.AncestorID = %1 AND dt2.DataID IS NOT NULL AND dt2.SubType = 136  " +
			"  AND dt2.ModifyDate >= DATEADD(DAY, -1, GETDATE())) dtc " +
			"  ON dt.DataID = dtc.DataID" +
			" LEFT JOIN KPONotificationsSent sq" +
			"  ON sq.NodeID = dt.DataID AND sq.RuleID = %2" +
			" LEFT JOIN KPONotificationsQueue wq" +
			"  ON wq.NodeID = dt.DataID AND wq.RuleID = %2" +
			" WHERE dt.SubType = 136 AND an2.AncestorID IS NOT NULL " +
			"  AND (sq.[Date] IS NULL OR GETDATE() >= DATEADD(DAY, 1, sq.Date))" +
			"  AND wq.NodeID IS NULL" +
			"  and dtparent.Name <> N'Memo for FC Approve'" + 
			"  ORDER BY dt.ParentID"
 			
		queryCompounds = str.format(queryCompounds, settings.invDepartmentsParentID, agentID)
		assoc res, resCompounds	= $SSCOMMON.Utils.execSQL(prgCtx, this, queryCompounds, true)
		
		list cc = {}
		if IsDefined(agentSettings.cc)
			
			cc = Str.Elements(Str.ReplaceAll(agentSettings.cc, " ", ""), str.EOL())
		end
		
		Assoc departments = Assoc{}
		Integer departmentID = 0
		
		if (resCompounds.ok && length(resCompounds.data) > 0)
			
			integer DataID, i = 1
			dapinode node
			object llnode
			assoc nodeData
			
			for (i = 1; i<=length(resCompounds.data); i+=1)
				departmentID = 	resCompounds.data[ i ].ParentID
				DataID = resCompounds.data[ i ].DataID
				node = DAPI.GetNodeById(prgCtx.DSession().fSession, DAPI.BY_DATAID, DataID)
				llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
				nodeData = llnode.NodeCategoriesGet(node)
				dynamic attr, cat, attrData, fAttrData, defineDocCategories
				if (nodeData.ok)
					
					attrData = nodeData.AttrData
					fAttrData = attrData.fData
					defineDocCategories  = nodeData.AttrData.AttrGroupList()
				else
					
					ret.ok = false
					ret.errMsg = "Err: Can't get attr data"
					$SSCOMMON.Utils.AgentLog(ret.errMsg, logFile)
					
					return ret
				end
				integer catID = settings.FinanceInvoicesCategoryID
				
				if IsUndefined(departments.(departmentID))
					
					departments.(departmentID) = Assoc{"documents":undefined, "messageBody": undefined, "emails":{}, "cc":cc, "subject":agentSettings.subject}
				end
				if IsUndefined(departments.(departmentID).documents)
					
					departments.(departmentID).documents = RecArray.Create({	'status',
																				'iType',
																				'postingYear',
																				'fi',
																				'assigment',
																				'AOA_DN_Number',
																				'vendorCode',
																				'departmentCode',
																				'dueDate',
																				'Comment',
																				'dueModified',
																				'isOffset'})
				end
				Record documentRec = RecArray.CreateRecord(RecArray.FieldNames(departments.(departmentID).documents))
										
				dynamic attrVal
				string sqlStr
				
				for cat in defineDocCategories
					
					if (IsDefined(fAttrData.(cat)) && catID == cat[1] && catID == settings.FinanceInvoicesCategoryID)
						
						for attr in  fAttrData.(cat).Values[1]
							
							if (attr.ID == settings.StatusAttributeID)
								
								attrVal = attr.Values[1]
								if (isDefined(attrVal))
									
									sqlStr = "select [Attr_Status] from [KPO_FIN_InvoiceStatuses] where [Attr_RecordID]=%1"
									sqlStr = str.format(sqlStr, attrVal)
									res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
									if (res.ok && length(res.data) > 0)
										
										//documents[ length(documents) ].status = res.data[ 1 ].Attr_Status
										documentRec.status = res.data[ 1 ].Attr_Status
									end
								end
							elseif (attr.ID == settings.InvoicesTypeAttributeID)
								
								attrVal = attr.Values[1]
								if (isDefined(attrVal))
									
									sqlStr = "select [Attr_Code] from [KPO_FIN_InvoiceTypes] where [Attr_RecordID]=%1"
									sqlStr = str.format(sqlStr, attrVal)
									res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
									if (res.ok && length(res.data) > 0)
										
										documentRec.iType = res.data[ 1 ].Attr_Code
									end
								end
							elseif (attr.ID == settings.PostingYearAttributeID)
								
								attrVal = attr.Values[1]
								if (isDefined(attrVal))
									
									sqlStr = "select [Attr_Year] from [KPO_FIN_InvoiceYears] where [Attr_RecordID]=%1"
									sqlStr = str.format(sqlStr, attrVal)
									res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
									if (res.ok && length(res.data) > 0)
										
										documentRec.postingYear = res.data[ 1 ].Attr_Year
									end
								end
							elseif (attr.ID == settings.FIAttributeID)
								
								documentRec.fi = attr.Values[1]
							elseif (attr.ID == settings.AssignmentAttributeID)
								
								documentRec.assigment = attr.Values[1]
							elseif (attr.ID == settings.AOADNNumberAttributeID)
								
								documentRec.AOA_DN_Number = attr.Values[1]
							elseif (attr.ID == settings.VendorCodeAttributeID)
								
								attrVal = attr.Values[1]
								if (isDefined(attrVal))
									
									sqlStr = "select [VendorName] + ' ('+ [VendorID] + ')' VendorID from [KPO_FIN_InvoiceBinVendors] where [Attr_RecordID]=%1"
									sqlStr = str.format(sqlStr, attrVal)
									res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
									if (res.ok && length(res.data) > 0)
										
										documentRec.vendorCode = res.data[ 1 ].VendorID
									end
								end
							elseif (attr.ID == settings.DepartmentCodeAttributeID)
								
								attrVal = attr.Values[1]
								if (isDefined(attrVal))
									
									sqlStr = "select [Attr_Department] + ' ('+ [Attr_Code] + ')' Attr_Code from [KPO_FIN_InvoiceDepartments] where [Attr_RecordID]=%1"
									sqlStr = str.format(sqlStr, attrVal)
									res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
									if (res.ok && length(res.data) > 0)
										
										documentRec.departmentCode = res.data[ 1 ].Attr_Code
									end
								end
							elseif (attr.ID == settings.DueDateAttributeID)
								
								if (isDefined(attr.Values[1]))
									
									documentRec.dueDate = Date.DateToString(attr.Values[1], '%Y-%m-%d')
								end
							elseif (attr.ID == settings.CommentAttributeID)
								
								documentRec.Comment = attr.Values[1]
							elseif (attr.ID == settings.IsOffsetAttributeID)
								
								documentRec.isOffset = attr.Values[1]
							end
						end
					end
				end
				
				// fill Due modified 
				documentRec.dueModified = Date.DateToString(node.pMODIFYDATE, '%Y-%m-%d')
				//
				RecArray.AddRecord(departments.(departmentID).documents, RecArray.GetRecord(documentRec))
			end
		end
		
		for departmentID in Assoc.Keys(departments)
			
			res = $kpofin.Utils.getMessage(prgCtx, agentSettings.reportsTemplatePath, assoc{"documents" : departments.(departmentID).documents})
			if !res.ok
				
				ret.ok = false
				ret.errMsg = Str.Format("Err: Can't get message for department = %1 : %2", departmentID, res.errMsg)
				$SSCOMMON.Utils.AgentLog(ret.errMsg, logFile)
				
				return ret
			end
			departments.(departmentID).messageBody = res.data
			
			dapinode depNode = DAPI.GetNodeById(prgCtx.DSession().fSession, DAPI.BY_DATAID, departmentID)
			if (isError(depNode))
				
				ret.ok = false
				ret.errMsg = Str.Format("Err: Can't get department node ID = %1 : %2", departmentID, Str.String(depNode))
				$SSCOMMON.Utils.AgentLog(ret.errMsg, logFile)
				
				return ret
			end
			dynamic departmentGroupID
			if IsFeature(depNode, "pExtendedData") && IsFeature(depNode.pExtendedData, "finInvoiceDepGroup") && IsDefined(depNode.pExtendedData.finInvoiceDepGroup)
				
				departmentGroupID = depNode.pExtendedData.finInvoiceDepGroup
			else
				
				ret.ok = false
				ret.errMsg = Str.Format("Err: No group specified in pExtendedData for department = %1 (%2)", depNode.pName, departmentID)
				$SSCOMMON.Utils.AgentLog(ret.errMsg, logFile)
				
				return ret
			end
			
			res	= $KPOFIN.Utils.getUsersOfGroup(prgCtx, departmentGroupID)
			integer i, uID
			dynamic userResult
			list eList
			for (i = 1; i <= length(res.data); i += 1)
				
				uID = res.data[ i ].id
				userResult = UAPI.GetUserByID(prgCtx.uSession().fSession , uID)
				if (!isError(userResult) && length(userResult) > 0)
					
					eList = List.SetAdd(eList,  userResult[ 1 ].MailAddress)
				end
			end
			
			if agentSettings.sendUsersOfDepartments // disable on dev or test
				
				departments.(departmentID).emails = eList
			end
			
			Assoc sendRes = $KPONOTIFICATIONS.Utils.sendMessage(\
								prgCtx, \
								departments.(departmentID).emails, \ 			// List	to
								departments.(departmentID).cc, \				// List	cc
								"notifyAgent@kpo.kz", \//from
								departments.(departmentID).messageBody, \
								departments.(departmentID).subject)
			if (sendRes.ok)
				
				integer k 
				for (k = 1; k<=Length(departments.(departmentID).emails); k += 1)
					
					string mergeSql = "merge [KPONotificationsSent] as target " + \
						"USING (select %1 as NodeID, 0 as WorkID, 0 as SubWorkID, 0 as TaskID, %2 as RuleID, '%3' as eMail) as source " + \
						" ON (target.NodeID = source.NodeID and target.WorkID = source.WorkID and target.SubWorkID = source.SubWorkID " + \
						" and target.TaskID = source.TaskID and target.RuleID = source.RuleID  and target.eMail = source.eMail) " + \
						" WHEN MATCHED THEN UPDATE SET target.[NodeID]=source.[NodeID] " + \
						"						,target.[WorkID]=source.[WorkID]"+ \
						"						,target.[SubWorkID]=source.[SubWorkID]"+ \
						"						,target.[TaskID]=source.[TaskID]"+ \
						"						,target.[Date]='%5' " + \
						" WHEN NOT MATCHED THEN INSERT " + \
						" ([NodeID], [RuleID], [eMail], [cc], [SingleSend], [eTemplateID], [eTemplateBody], [Subject], [WorkID], [SubWorkID], [TaskID], [Date], [UserID], [ProxyID]) " + \
						" VALUES (%1, %2, N'%3', N'%4', 0, :A1, :A2, :A3, 0, 0, 0, '%5', 0, 0);" 
					string dateStr = Date.DateToString(Date.Now(), '%Y-%m-%d %H:%M:%S')
					mergeSql = str.format(mergeSql,	departmentID,
														agentID,
														departments.(departmentID).emails[k],
														(Length(departments.(departmentID).cc)>0)?str.join(departments.(departmentID).cc, ', '):'',
														dateStr)
					
					Assoc mergeRes = $SSCOMMON.Utils.execSQL(prgCtx, this, mergeSql, true, 
															 {agentSettings.reportsTemplatePath,
															 departments.(departmentID).messageBody, 
															 departments.(departmentID).subject})
					
					if (!mergeRes.ok)
						
						$SSCOMMON.Utils.AgentLog(Str.Format("Err: Can't write to [KPONotificationsSent]: NodeID = %1, eMail = %2", departmentID, departments.(departmentID).emails[k]), logFile)
						//$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{"RuleID":ruleID, "NodeID":sd.NodeID, "NodeName":"","Message":str.format("Agent %1 Merging data into 'queue send'. Error: %2", .fAgentID, mergeRes.errMsg), "Status":"error"})
					else
						//continue
						//$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{"RuleID":ruleID, "NodeID":sd.NodeID, "NodeName":"","Message":str.format("Agent %1 Merging data into 'queue send'. Success.", .fAgentID, mergeRes.errMsg), "Status":"message"})
					end
				end
				// success
				//$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{"RuleID":ruleID, "NodeID":keys[j], "NodeName":"","Message":str.format("Agent %1 (Message successfully sended to adresses {%2})", .fAgentID, Str.Join(s.emails)), "Status":"message"})
			else
				
				//bad news
				ret.ok = false
				ret.errMsg = Str.Format("Err: Can't send message: department = %1 (%2), emails = %2", depNode.pName, departmentID, departments.(departmentID).emails)
				$SSCOMMON.Utils.AgentLog(ret.errMsg, logFile)
				return ret
				//$KPONOTIFICATIONS.LogUtils.putToLog(prgCtx, Assoc{"RuleID":ruleID, "NodeID":keys[j], "NodeName":"","Message":str.format("Agent %1 (Error message sended to adresses {%2}). Error: %3", .fAgentID, Str.Join(s.emails), sendRes.errMsg), "Status":"error"})
			end
		end
		
		$SSCOMMON.Utils.AgentLog(Str.Format("Processed %1 compaunds of %2 departments", length(resCompounds.data), length(Assoc.Keys(departments))), logFile)
		$SSCOMMON.Utils.AgentLog("Agent end ---!", logFile)
		
		return ret
	end
	
	function string getLogicalParent(object prgCtx, integer nodeID, assoc settings)
		
		string sqlStr = "select	a.DataID, " + \
						"		case " + \
						"			when a.AncestorID = %2 then 'Accountant' " + \
						"			when a.AncestorID = %4 then 'User' " + \
						"			when a.AncestorID = %3 then 'For posting' " + \
						"			when a.AncestorID = %5 then 'Registrator' " + \
						"			when a.AncestorID = %6 then 'For Approval' " + \
						"			when a.AncestorID = %7 then 'APM' " + \
						"			when a.AncestorID = %8 then 'Treasury' " + \
						"			when a.AncestorID = %9 then 'Archive' " + \
						"		end LogicalParent " + \
						"from DTreeAncestors a " + \
						"where a.DataID = %1 " + \
						"and (" + \
						"	a.AncestorID = %2/*Accountants*/ " + \
						"	or a.AncestorID = %4/*Departments*/ " + \
						"	or a.AncestorID = %3/*General accountants*/ " + \
						"	or a.AncestorID = %5/*Registrators*/ " + \
						"	or a.AncestorID = %6/*Section Head*/ " + \
						"	or a.AncestorID = %7/*Section APM*/ " + \
						"	or a.AncestorID = %8/*Treasury*/ " + \
						"	or a.AncestorID = %9/*Archive*/ " + \
						")"
		sqlStr = str.format(sqlStr, nodeID, 
			settings.invAccountantsParentID,
			settings.invGeneralAccountantsParentID,
			settings.invDepartmentsParentID,
			settings.invRegistratorsParentID,
			settings.invSHParentID,
			settings.invAPMParentID,
			settings.invTreasureParentID,
			settings.invArchiveParentID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		if (res.ok && length(res.data) > 0)
			
			return res.data[1].LogicalParent
		end
		
		return ""
	end
	
	function assoc parseURL(String url = 'https://wtmdev.kio.kz/action/ParsePDFInvoices')
		
		List urlElements = str.elements(url, ':')
		string protocol = urlElements[1]
		string urlWithoutProtocol = urlElements[2][3:]
		string serverName = Str.Elements(urlWithoutProtocol, "/")[1] 
		string actionPart = urlWithoutProtocol[Length(serverName) + 1:]
		return assoc{'protocol':protocol, 'serverName':serverName, "actionPart":actionPart}
	end
	
	function String guidToString(dynamic _guid)
		
		string strGuid = Str.ValueToString(_guid)
		strGuid = strGuid[3:]
		strGuid = strGuid[:length(strGuid) - 1]
		
		return strGuid
	end
	
	function assoc printProcess(object prgCtx, dapinode mainDoc, integer pos, string color, string txt, Integer userID = Undefined, String top_or_bottom = 'bottom')
		
		string strGuid = .guidToString(mainDoc.pGUID)
		
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined} 
		/*
		delSql = "delete from [SAPDM_DOC_TEMP_AUX] where [Guid] = N'%1'"
		delSql = str.format(delSql, _GUID)
		sqlRes = $SSCOMMON.Utils.execSQL(prgCtx, this, delSql, true)
		
		insSql = "insert into [SAPDM_DOC_TEMP_AUX ] (Guid, Data, CreateDate, Processed, Extension) " + 
						"values(:A1, convert(binary,:A2,0), GETDATE(), :A3, :A4)"
		
		sqlRes = $SSCOMMON.Utils.execSQL(prgCtx, this, insSql, true, {_GUID, "", 0, "pdf"})
		if (!sqlRes.ok ) 
			return assoc{"ok":false, "errMsg":"SQL error"}
		end
		 */
		dynamic settings = $KPOFIN.Utils.getFCApprovalSettings(prgCtx)
		String url
		assoc fields
		if IsDefined(userID) && userID > 0
			
			url = settings.pngPrintServiceURL
			fields = assoc{
				"guid" : strGuid, 
				"docId" : str.String(mainDoc.pID),
				"stampColonTypeStr" : top_or_bottom,
				"userId" : str.String(userID),
				"stampPositionColumn": str.String(pos),
				"newVersionName": txt
				}
		else
			
			url = settings.impPrintServiceURL
			fields = assoc{
				"guid" : strGuid,
				"docId" : str.String(mainDoc.pID),
				"stampColonTypeStr" : top_or_bottom,
				"stampColorStr" : color,
				"stampPositionColumn": str.String(pos),
				"stampBorderWidth": "2",
				"stampText": txt
			}
		end
		assoc headers = assoc{"accept": "*/*"}
		assoc urlParts = .parseURL(url)
		assoc requestRes = $KPOINTEGRATIONS.WebUtils.Request(urlParts.protocol, urlParts.serverName, Undefined, urlParts.actionPart, "POST", headers, fields, assoc{})
		
		if (!requestRes.ok)
			
			return requestRes
		end
		
		if !((requestRes.data.code == 200 && requestRes.data.codeDescr == 'OK') || 
			(requestRes.data.code == 'OK' && requestRes.data.codeDescr == 200))
			
			return assoc{"ok" : false, "errMsg" : Str.Format("Something went wrong. Error code: %1", requestRes.data.code)}
		end
		assoc res = Web.FromJSON(requestRes.data.body)
		retVal.ok = true;
		if (!res.ok)
			
			return assoc{"ok" : false, "errMsg" : res.errorMessage}
		end
		/*
		delSql = "delete from [SAPDM_DOC_TEMP_AUX] where [Guid] = N'%1'"
		delSql = str.format(delSql, _GUID)
		sqlRes = $SSCOMMON.Utils.execSQL(prgCtx, this, delSql, true, {_GUID})
		 */
		return assoc{"ok" : true}
	end
	
	
	function void testPrintProcess() 
		
		object prgCtx = $sscommon.Utils.getAdminPrgCtx() 
		dapinode mainDoc = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, 10368875) //- timesheet
		//dapinode mainDoc = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, 5426745) //- Ã�Â¼Ã�Â¸Ã�Â³Ã‘â‚¬Ã�Â°Ã‘â€ Ã�Â¸Ã�Â¾Ã�Â½Ã�ÂºÃ�Â°
		assoc res
		res = .printProcess(prgCtx, mainDoc, 5, 'red', 'Approwed by AP', Undefined, 'bottom')
		//res = .printProcess(prgCtx, mainDoc, 5, 2, 'blue', 'Reviewed JVA', Undefined, 'top')
		//res = .printProcess(prgCtx, mainDoc, 5, 'blue', 'Ã�â€™Ã‘ï¿½Ã‘â€˜ Ã‘â€žÃ�Â¸Ã�Â³Ã�Â½Ã‘ï¿½! Ã�Å¸Ã�ÂµÃ‘â‚¬Ã�ÂµÃ�Â´Ã�ÂµÃ�Â»Ã�Â°Ã‘â€šÃ‘Å’!', 2501114)
		//res = .printProcess(prgCtx, mainDoc, 5, 4, 'blue', 'Reviewed by SH', Undefined, 'top')
		echo(res)
	end
	
	function assoc relocateAftrerFinishedFCWF(object prgCtx, list copyToAbrs, dapinode mainDoc, string newName)
		
		string sqlStr = "select [Attr_ECMFinishFolder] from [KPO_FIN_Memo_MenagersRoles] where [Attr_Abriviature] in (%1)"
		sqlStr = str.format(sqlStr, "'" + Str.Join(copyToAbrs, "', '") + "'")
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		DAPINODE	srcNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, mainDoc.pParentID)
		dynamic c
		if (res.ok && length(res) > 0)
			for c in res.data
				integer distanationFolderID = c.Attr_ECMFinishFolder
				DAPINode	distNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, distanationFolderID)
				
				// check exist new name
				string sqlCh = "select * from DTree where ParentID = :A1 and Name = :A2"
				//sqlCh = str.format(sqlCh, distanationFolderID, newName)
				dynamic resCh = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlCh, false, {distanationFolderID, newName})
				string err
				if (resCh.ok && length(resCh.data) > 0)
					newName = newName + str.format(" (%1)", mainDoc.pParentID)
				end
				
				
				object _llnode = $LLIAPI.LLNodeSubsystem.GetItem(srcNode.pSubType)
				assoc cRes = _llnode.NodeCopy(srcNode, distNode, DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV, newName)
				if (!cRes.ok)
					err = str.format(	"%1 after SQL: %2; dst folder: %3; src folder: %4; new name: %5",
										Str.String(res.errMsg),
										sqlStr,
										Str.String(distanationFolderID),
										mainDoc.pParentID,
										newName)
					return assoc{"ok" : false, "errMsg" : err}
				end
				
				DAPINode	cNode = cRes.newNode
				
				/*
				DAPINode	cNode = DAPI.CopyNode(srcNode, distNode, DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV, newName)
				
				if isError(cNode)
					
					err = str.format(	"%1 after SQL: %2; dst folder: %3; src folder: %4; new name: %5",
										Str.String(cNode),
										sqlStr,
										Str.String(distanationFolderID),
										mainDoc.pParentID,
										newName)
					return assoc{"ok" : false, "errMsg" : err}
				end
				*/
				res = .getMainDocOfCompound(prgCtx, cNode.pID)
				
				if !res.ok
					return res
				end	
				
				Assoc FCApproveSettings = .getFCApprovalSettings(prgCtx)
				$Classification.ClassificationUtils.RemoveClassifications(prgCtx,	res.data.DataID, FALSE, {FCApproveSettings.FinanceFCMemorandumClassificationID}, {199, 196})
			end
		end
		DAPI.DeleteNode(srcNode)
		
		return assoc{"ok": true}
	end
	
	function void _SortArchiveInvoicesByYearMain()
		
		object prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		._SortArchiveInvoicesByYear(prgCtx, "Received")
		._SortArchiveInvoicesByYear(prgCtx, "Archived")
	end
	
	function void _SortArchiveInvoicesByYear(object prgCtx, String receivedOrArchived)
		
		string	logFile = "C:\OPENTEXT\logs\SortArchiveInvoicesByYear.txt"
		$SSCOMMON.Utils.AgentLog("*** start by " + receivedOrArchived , logFile)
		Assoc settings = .GetSettings(prgCtx)
		
		Integer archiveParentFolderID = settings.invArchiveParentID
		
		assoc archivedFolderData
		archivedFolderData = $KPOFIN.Utils.getStatusFolder(prgCtx, archiveParentFolderID, settings, receivedOrArchived)
		
		if (!archivedFolderData.ok)
			
			echo("*** Cannot get Received folder")
			$SSCOMMON.Utils.AgentLog("*** ERROR: Cannot get Received folder", logFile)
			return
		end
		dapinode archivedNode = archivedFolderData.node
		
		String selectStmt = "select dt.ParentID, dtp.Name as ParentName, dt.DataID, dt.Name, lcd.ValDate as cldate, y.Attr_Year as pydate from DTreeCore dt" +\
						" inner join DTreeAncestors a on a.DataID = dt.DataID" +\
						" inner join LLAttrData lcd on lcd.ID = dt.DataID" +\
						" INNER JOIN (SELECT l2.ID, MAX(l2.VerNum) AS v" +\
						  "   FROM LLAttrData l2" +\
						   "  GROUP BY l2.ID) mrev" +\
						  " ON dt.DataID = mrev.ID AND lcd.VerNum = mrev.v" +\
						" inner join LLAttrData lpy on lpy.ID = dt.DataID" +\
						" INNER JOIN (SELECT l3.ID, MAX(l3.VerNum) AS v" +\
						  "   FROM LLAttrData l3" +\
						   "  GROUP BY l3.ID) mrev2" +\
						  " ON dt.DataID = mrev2.ID AND lpy.VerNum = mrev2.v" +\
						" inner join KPO_FIN_InvoiceYears y on y.Attr_RecordID = lpy.ValInt" +\
						" inner join DTreeCore dtp on dtp.DataID = dt.ParentID" +\
						" where a.AncestorID = %1" +\
						" and dt.SubType = 136" +\
						" and dt.Deleted = 0" +\
						" and lcd.AttrID = %2" +\
						" and lpy.AttrID = %3" + \
						" and dt.ParentID > 0"
		selectStmt = Str.Format(selectStmt, archivedNode.pID, settings.ClearingDateAttributeID, settings.PostingYearAttributeID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, selectStmt, false)
		if !res.ok
			
			echo("*** ", res.errMsg)
			$SSCOMMON.Utils.AgentLog("*** ERROR: " + Str.String(res.errMsg), logFile)
			return
		end
		
		RecArray data = res.data
		
		$SSCOMMON.Utils.AgentLog("Rows selected: " + Str.String(length(data)), logFile)
		Record row
		assoc yearFolderData
		dapinode yearFolder
		DAPINODE node
		dapinode CurencyFolder
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem(136)
		
		for row in data
			
			$SSCOMMON.Utils.AgentLog(Str.TAB + Str.Catenate(RecArray.GetRecord(row), Str.TAB), logFile)
			node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, row.DataID)
			if IsError(node)
				
				$SSCOMMON.Utils.AgentLog("*** ERROR 1: " + Str.String(node), logFile)
				echo("*** ", res.errMsg)
				continue
			end
			
			yearFolderData = $KPOFIN.Utils.getYearFolder(prgCtx, node, settings, archivedNode.pID, true)
		
			if (!yearFolderData.ok)
				
				$SSCOMMON.Utils.AgentLog("*** ERROR 2: " + yearFolderData.errMsg, logFile)
				echo("*** ", res.errMsg)
				continue
			end
			
			yearFolder = yearFolderData.node
			res = $KPOFIN.Utils.getCurencyFolder(prgCtx, node, settings, yearFolder.pID)			
			if (!res.ok)
				
				$SSCOMMON.Utils.AgentLog("*** ERROR 3: " + res.errMsg, logFile)
				echo("*** ", res.errMsg)
				continue
			end
			
			CurencyFolder = res.node
			
			res = llNode.NodeMove(node, CurencyFolder, node.pName)
			if (!res.ok)
				
				$SSCOMMON.Utils.AgentLog("*** ERROR 4: " + res.errMsg, logFile)
				echo("*** ", res.errMsg)
			end
		end
		
		$SSCOMMON.Utils.AgentLog("*** finish", logFile)
		echo("*** finish by " + receivedOrArchived, res.errMsg)
	end
	
	function Assoc getInvoiceByYearAndFI(Object prgCtx, String PostingYear, String FI, Integer subType = 136)
		
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		Assoc settings = .getSettings(prgCtx)
		
		String query = "select dt.DataID, dt.Name from DTreeCore dt " + \
						" inner join LLAttrData llYear on llYear.ID = dt.DataID " + \
						" inner join LLAttrData llFI on llFI.ID = dt.DataID " + \
						" INNER JOIN (SELECT l2.ID, MAX(l2.VerNum) AS v " + \
								" FROM LLAttrData l2 where l2.DefID = %1 " + \
								" GROUP BY l2.ID) mrev " + \
								" ON llFI.ID = mrev.ID AND llFI.VerNum = mrev.v and llYear.ID = mrev.ID and llYear.VerNum = mrev.v " + \
						" inner join KPO_FIN_InvoiceYears y on y.Attr_RecordID = llYear.ValInt "
						
		if subType == 144
			
			// only main document
			query += " inner join LLClassify cl on cl.ID = dt.DataID "
		end 
		
		query += 		" where llYear.DefID = %1 and llYear.AttrID = %2 and y.Attr_Year = '%4' " + \
						" and llFI.DefID = %1 and llFI.AttrID = %3 and llFI.ValStr = N'%5' " + \
						" and dt.SubType = %6 and dt.Deleted = 0"
		
		if subType == 144
			
			// only main document
			query += Str.Format(" and cl.Status = 'accepted' and cl.CID = %1 ", settings.FinanceInvoicesClassificationID)
		end 
		
		query = Str.Format(query, settings.FinanceInvoicesCategoryID, settings.PostingYearAttributeID, settings.FIAttributeID, PostingYear, FI, subType)
		
		Assoc result = $SSCOMMON.Utils.execSQL(prgCtx, this, query, false)
		
		if result.ok && length(result.data) > 0
			
			retVal.data = result.data[1]
		else
			
			retVal.ok = false
			retVal.errMsg = Str.Format("Compound with posting year '%1' and FI '%2' not found.", PostingYear, FI)
		end
		
		return retVal
	end
	
	function Assoc getInvoiceByReference(Object prgCtx, String reference, Integer subType = 136)
		
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		Assoc settings = .getSettings(prgCtx)
		
		String query = "select dt.DataID, dt.Name from DTreeCore dt " + \
						" inner join LLAttrData llref on llref.ID = dt.DataID " + \
						" INNER JOIN (SELECT l2.ID, MAX(l2.VerNum) AS v " + \
								" FROM LLAttrData l2 where l2.DefID = %1 " + \
								" GROUP BY l2.ID) mrev " + \
								" ON llref.ID = mrev.ID AND llref.VerNum = mrev.v"
						
		if subType == 144
			
			// only main document
			query += " inner join LLClassify cl on cl.ID = dt.DataID "
		end 
		
		query += 		" where llref.DefID = %1 and llref.AttrID = %2 and llref.ValStr = '%3' " + \
						" and dt.SubType = %4 and dt.Deleted = 0"
		
		if subType == 144
			
			// only main document
			query += Str.Format(" and cl.Status = 'accepted' and cl.CID = %1 ", settings.FinanceInvoicesClassificationID)
		end 
		
		query = Str.Format(query,
			settings.FinanceInvoicesCategoryID,
			settings.ReferenceAttributeID,
			reference, subType)
		
		Assoc result = $SSCOMMON.Utils.execSQL(prgCtx, this, query, false)
		
		if result.ok && length(result.data) > 0
			
			retVal.data = result.data[1]
		else
			
			retVal.ok = false
			retVal.errMsg = Str.Format("Compound with reference '%1' and FI '%2' not found.", reference)
		end
		
		return retVal
	end
	
	function Assoc getInvoiceByEmployeeIDAndTravelRequestId(Object prgCtx, String EmployeeID, String TravelRequestId, Integer subType = 136)
		
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		dynamic settings = .getSettings(prgCtx)
		if (isUndefined(settings) || isError(settings))
			
			return assoc{"ok":false, "errMsg" : "Incorrect fin settings."}
		end
		
		dynamic	trsettings = $KPOFIN.Utils.getTRSettings(prgCtx)
		if (isUndefined(trsettings) || isError(trsettings))
			
			return assoc{"ok":false, "errMsg" : "Incorrect travel settings."}
		end
		
		//check EmployeeID
		Integer vendorCodeRecID = Undefined
		Assoc res
		if isDefined(EmployeeID)
			
			res = $kpofin.TRUtils.getVendorCode(prgCtx, EmployeeID)
			if !res.ok
				
				return res
			end
			
			vendorCodeRecID = res.data.Attr_RecordID
		end
		
		String query = "select dt.DataID, dt.Name from DTreeCore dt " + \
						" inner join LLAttrData llvend on llvend.ID = dt.DataID " + \
						" inner join LLAttrData llref on llref.ID = dt.DataID " + \
						" INNER JOIN (SELECT l2.ID, MAX(l2.VerNum) AS v " + \
								" FROM LLAttrData l2 where l2.DefID = %1 " + \
								" GROUP BY l2.ID) mrev " + \
								" ON llref.ID = mrev.ID AND llref.VerNum = mrev.v and llvend.ID = mrev.ID and llvend.VerNum = mrev.v "
						
						
		if subType == 144
			
			// only main document
			query += " inner join LLClassify cl on cl.ID = dt.DataID "
		end 
		
		query += 		" where llvend.DefID = %1 and llvend.AttrID = %2 and llvend.ValInt = %4 " + \
						" and llref.DefID = %1 and llref.AttrID = %3 and llref.ValStr = N'%5' " + \
						" and dt.SubType = %6 and dt.Deleted = 0"
		
		if subType == 144
			
			// only main document
			query += Str.Format(" and cl.Status = 'accepted' and cl.CID = %1 ", settings.FinanceInvoicesClassificationID)
		end 
		
		query = Str.Format(query, settings.FinanceInvoicesCategoryID, settings.VendorCodeAttributeID, settings.ReferenceAttributeID, vendorCodeRecID, TravelRequestId, subType)
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, query, false)
		
		if res.ok && length(res.data) > 0
			
			retVal.data = res.data[1]
		else
			
			retVal.ok = false
			retVal.errMsg = Str.Format("Compound with EmployeeID '%1' and TravelRequestId '%2' not found.", EmployeeID, TravelRequestId)
		end
		
		return retVal
	end
	function Assoc getMainDocOfCompound(Object prgCtx, Integer compoundID)
		
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		Assoc settings = .getSettings(prgCtx)
		String query = "select * from DTreeCore dt " + \
						" inner join LLClassify cl on cl.ID = dt.DataID " + \
						" where dt.ParentID = %1 and dt.Deleted = 0 " + \
						" and cl.Status = 'accepted' and cl.CID = %2"
						
		query = Str.Format(query, compoundID, settings.FinanceInvoicesClassificationID)
		
		Assoc result = $SSCOMMON.Utils.execSQL(prgCtx, this, query, false)
		
		if result.ok && length(result.data) > 0
			
			retVal.data = result.data[1]
		else
			
			retVal.ok = false
			retVal.errMsg = Str.Format("Cannot find main document of compound %1", compoundID)
		end
		
		return retVal
	end
	
	function assoc callSAPRFC(Object prgCtx, String RFCName, String postingYear, String FI, String BE = "1000", string outputParam = "ES_RESULT")
		
		Dynamic		settings	=	$KPOFIN.Utils.getSAPSettings(prgCtx)
		if IsUndefined(settings)
			
			return assoc{"ok": false, "errMsg": "Err: Can't read settings"}
		end
		
		assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
									prgCtx, settings.SAPSystem, 
									"", RFCName,
								assoc{	"I_Company_Code": assoc{"name" : "I_Company_Code", "value":BE},
									"I_Document_Number": assoc{"name" : "I_Document_Number", "value":FI},
									"I_Fiscal_Year": assoc{"name" : "I_Fiscal_Year", "value":postingYear}},
									outputParam)
		
		if 	!SAPData.ok
			echo(Str.Format("SAPData: %1", Str.String(SAPData)))
			return SAPData
		end
		
		echo(Str.Format("SAPreturn: %1", Str.String(SAPData.SAPreturn)))
		
		return assoc{"ok": true, "SAPreturn" : SAPData.SAPreturn}
	end
	
	function assoc setDateToSAPRFC(Object prgCtx, String RFCName, String postingYear, String FI, Date theDate, String BE = "1000")
		
		Assoc	retVal = assoc{"ok":true, "errMsg":Undefined}
		Dynamic	settings	=	$KPOFIN.Utils.getSAPSettings(prgCtx)
		if IsUndefined(settings)
			
			return assoc{"ok": false, "errMsg": "Err: Can't read settings"}
		end
		
		echo(Str.Format("setDateToSAPRFC: RFCName=%1, postingYear=%2, FI=%3, theDate=%4, BE=%5", RFCName, postingYear, FI, theDate, BE))
		
		assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
			prgCtx, settings.SAPSystem, 
			"", RFCName,
			assoc{	"I_Company_Code": assoc{"name" : "I_Company_Code", "value":BE},
			"I_Document_Number": assoc{"name" : "I_Document_Number", "value":FI},
			"I_Fiscal_Year": assoc{"name" : "I_Fiscal_Year", "value":postingYear},
			"I_Date": assoc{"name" : "I_Date", "value": (IsDefined(theDate) ? Date.DateToString(theDate, "%d.%m.%Y") : "")}},
			"ES_RESULT")
		
		if !SAPData.ok
			
			echo(Str.Format("SAPData: %1", Str.String(SAPData)))
			return SAPData
		end
		
		echo(Str.Format("SAPreturn: %1", Str.String(SAPData.SAPreturn)))
		
		if SAPData.SAPreturn.status < 0
			
			//error
			retVal.ok = false
			retVal.errMsg = Str.Format("Error setDateToSAPRFC: %1: %2", RFCName, Str.String(SAPData.SAPreturn))
			return retVal
		end
		
		return retVal
	end
	
	script mergeDocuments
		
		function assoc mergeDocuments(object prgCtx, integer targetNodeID, list nodesList)
			
			Assoc retVal = assoc{"ok" : true}
			String logFile = "C:\OPENTEXT\logs\kpofin_mergeDocuments.txt"
			
			if length(nodesList) < 2
				
				nodesList = list.setAdd(nodesList, targetNodeID)
			end
			
			DAPINODE masterNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, targetNodeID)
			if (isError(masterNode))
				
				retVal = assoc{"ok":false, "errMsg" : "Error: Incorrect master nodeID = " + str.string(targetNodeID)}
				retVal.message = generateMessage(retVal)
				
				return retVal
			end
			
			dynamic masterGUID = masterNode.pGUID
			string insSql = "insert into [SAPDM_DOC_TEMP_AUX] (Guid, Data, CreateDate, Processed, Extension) " + 
							"values(:A1, convert(binary,:A2,0), GETDATE(), :A3, :A4)"
			
			assoc sqlRes = $SSCOMMON.Utils.execSQL(prgCtx, this, insSql, true, {masterGUID, "", 0, "pdf"})
			if (!sqlRes.ok )
				
				retVal = assoc{"ok":false, "errMsg":"SQL error insert into [SAPDM_DOC_TEMP_AUX]"}
				$SSCOMMON.Utils.AgentLog(Str.Format("Err: %1 : %2", retVal.errMsg, sqlRes.errMsg), logFile)
				retVal.message = generateMessage(retVal)
				
				return retVal
			end
			
			CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			CAPI.StartTransaction(con)
			
			assoc settings = $KPOFIN.Utils.getSettings(prgCtx)
			
			if !(IsFeature(settings, "MergeServiceUrl") && IsDefined(settings.MergeServiceUrl) && length(settings.MergeServiceUrl) > 8)
				
				retVal = assoc{"ok":false, "errMsg" : "Can't read settings. Please contact ECM Administrator."}
				retVal.message = generateMessage(retVal)
				CAPI.EndTransaction(con, CAPI.rollback)
				
				return retVal
			end
			
			String url = settings.MergeServiceUrl
			integer port
			String protocol, host = url[8:] //cut "http://" 
			host = Str.Elements(host, "/")[1]
			
			assoc urlPartsData = $KPOINTEGRATIONS.WebUtils.parseUrl(url)
			if urlPartsData.ok
				
				protocol = urlPartsData.protocol
				host = urlPartsData.host
				port = urlPartsData.port
				url = urlPartsData.url
			else
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err(str.format("DIGITALCATALOG::Utils::DCUtils::generateWTMDocument->Error: (%1) ",
								urlPartsData.errMsg))
			end
			
			dynamic response
			Assoc headers = assoc{"accept": "*/*"}
			assoc fields = assoc{
				"guid" : Str.ValueToString(masterGUID)[3:-2],
				"targetDocId" : Str.String(targetNodeID)
			}
				
			integer i
			for (i = 1; i<=length(nodesList); i+=1)
				
				fields.("sourceDocIds[" + str.string(i - 1) + "]") = str.string(nodesList[ i ])
			end
			
			response = $KPOINTEGRATIONS.WebUtils.Request(protocol, host, port, url, 'POST', headers, fields, assoc{})
			
			if !response.ok
				
				CAPI.EndTransaction(con, CAPI.rollback)
				retVal.ok = false
				retVal.errMsg = response.errMsg
				retVal.message = generateMessage(retVal)
				return retVal
			end
			
			dynamic _res = web.fromJSON(response.data.body)
			
			if !_res.ok
				
				CAPI.EndTransaction(con, CAPI.rollback)
				retVal.ok = false
				retVal.errMsg = _res.errorMessage
				retVal.message = generateMessage(retVal)
				return retVal
			end
			
			retVal.ok = true
			retVal.errMsg = "Documents successfully merged"
			retVal.message = generateMessage(retVal)
			
			String delSql = "delete from [SAPDM_DOC_TEMP_AUX] where Guid = :A1"
			sqlRes = $SSCOMMON.Utils.execSQL(prgCtx, this, delSql, true, {masterGUID})
			
			CAPI.EndTransaction(con, CAPI.COMMIT)
			
			return retVal
		end
		
		function String generateMessage(Assoc retVal)
			String value
			if IsDefined(retVal.errMsg) && length(retVal.errMsg) > 0
				
				value = retVal.errMsg
			else
				
				if retVal.ok
					
					value = "Success!"
				else
					
					value = "Error!"
				end
			end
			
			Assoc	options = Assoc{"type" : "Messages",
									"style" : retVal.ok ? "success" : "error",
									"values" : {value}}
			
			return HTMLControl(options)
		end
		
		function String HTMLControl(Assoc options)
			
			Assoc	checkVal
			String	outString
			
			checkVal = WEBDSP::HTMLControlPkg.Execute(options)
			outString = checkVal.outputHTML
			
			return outString
		end
	endscript
end
