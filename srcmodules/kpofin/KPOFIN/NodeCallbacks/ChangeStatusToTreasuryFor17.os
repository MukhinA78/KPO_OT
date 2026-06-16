package KPOFIN::NodeCallbacks

public object ChangeStatusToTreasuryFor17 inherits KPOFIN::NodeCallbacks::MoveInvoice::MoveInvoiceTravelRequest
	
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
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		// Alas we have to read other nodes whatever permission absence.
		// That's why we, unfortunately, forced take Admin context.
		// object orignPrgCtx = dapiCtx.fPrgCtx
		object prgCtx = $sscommon.Utils.getAdminPrgCtxProxy(dapiCtx.fPrgCtx)
		
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		dynamic	trSettings = $KPOFIN.TRUtils.getSettings(prgCtx)
		Dynamic sapSettings	=	$KPOFIN.Utils.getSAPSettings(prgCtx)
		if IsUndefined(settings)
			return assoc{ "ok" : false, "errMsg" : ""}
		end
		
		assoc doContinue = .checkPrerequisites(prgCtx, updateInfo, node, settings, trSettings)
		
		if (!doContinue.('continue'))
			return assoc{ "ok" : true, "errMsg" : ""}
		end
		
		// Bussiness body
		// 1) Get FI and PostingYear
		
		List	itemCat
		Dynamic fiVal, pyVal
		for itemCat in Assoc.Keys(updateInfo.AttrData.fData)
			
			if settings.FinanceInvoicesCategoryID in itemCat
				
				fiVal = updateInfo.AttrData.fData.(itemCat).Values[1].(settings.FIAttributeID).Values[1]
				pyVal = updateInfo.AttrData.fData.(itemCat).Values[1].(settings.PostingYearAttributeID).Values[1]
			end
		end
		
		if (!isDefined(fiVal) || fiVal == "")
			
			return assoc{ "ok" : false, "errMsg" : "FI Attribute isn't filled."}
		end
		
		String fiNumber = str.string(fiVal)
		
		String postingYear = .getStrPostingYear(prgCtx, pyVal)
		if (!isDefined(postingYear) || postingYear == "")
			
			return assoc{ "ok" : false, "errMsg" : "PostingYear Attribute isn't filled."}
		end
		
		node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pID )
		object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		dynamic nodeData = llnode.NodeCategoriesGet( node )
		
		if( !nodeData.ok )
			return assoc{ "ok":false, "errMsg": "Cannot get node category data" }
		end
		
		dynamic attrData = nodeData.attrData
		
		String currency = $SSCOMMON.Utils.GetAttributeValueFromCategory(attrData, settings.FinanceInvoicesCategoryID,	settings.CurrencyAttributeID)[1]

		if IsUndefined(currency)
		
			RecArray IT_DOCUMENTS = RecArray.Create({"BUKRS", "BELNR", "GJAHR"})
			RecArray.AddRecord(IT_DOCUMENTS, {1000, fiNumber, postingYear})
			assoc SAPData = $SSCommon.Utils.CallSAPRFCMultiParams(
					prgCtx, sapSettings.SAPSystem,
					"", sapSettings.SAPFM,
					assoc{
						sapSettings.InputParamName: assoc{"name" : sapSettings.InputParamName,
						"value":IT_DOCUMENTS
					}
				},
				sapSettings.OutputParamName)
			
			if (Length(SAPData.SAPreturn)>0)
				currency = SAPData.SAPreturn[1].('CURRENCY_DOC')
			end
			
			if (!isDefined(currency) || currency == "")
				return assoc{"ok" : false, "errMsg" : "SAP not return Currency value."}
			end
			$SSCOMMON.Utils.SetAttrValue(
				attrData,
				settings.FinanceInvoicesCategoryID,
				settings.CurrencyAttributeID,
				currency)
		end		
		
		$SSCOMMON.Utils.SetAttrValue(
			attrData,
			settings.FinanceInvoicesCategoryID,
			settings.PriorityAttributeID,
			"1: High")
		$SSCOMMON.Utils.SetAttrValue(
			attrData,
			settings.FinanceInvoicesCategoryID,
			settings.CommentAttributeID,
			"URGENT Trip advance")
		assoc res = llNode.NodeCategoriesUpdate(node, attrData)
			
		if !res.ok
			return assoc{"ok":false, "errMsg": "Cant update categories for node " + node.pName + ": " + Str.String( res.errMsg ) }
		end
		
		return assoc{ "ok" : true, "errMsg" : ""}//1: High
	end
	
	private function Assoc checkPrerequisites(Object prgCtx, Assoc updateInfo, DAPINODE	node, dynamic settings, dynamic trSettings)
		
		boolean	go = .availabilityDocCheck(prgCtx, node, settings)
		
		if(!go)
			
			return assoc{ "ok":true, "continue" : false, "errMsg": "" }
		end
		if	(	isFeature(updateInfo, 'upgradedCategories') && \
				length(updateInfo.upgradedCategories) > 0 && \
				updateInfo.upgradedCategories[1].OldVersionNum > 0 && \
				updateInfo.upgradedCategories[1].NewVersionNum > 0 && \ 
				updateInfo.upgradedCategories[1].OldVersionNum != updateInfo.upgradedCategories[1].NewVersionNum \
			)
			return assoc{ "ok":true, "continue" : false, "errMsg": "" }
		end
		
		if (DAPI.NODE_NOT_RESERVED != node.pReserved && $LLIAPI.NodeUtil.UnreservableByID(prgCtx.DSession(), node.pReservedBy))
			return assoc{ "ok" : false, "continue" : false, "errMsg" : "Document is reserved. Please unreserve to proceed."}
		end
		
		// check isTravel by category
		List	itemCat
		Boolean	is17Travel = false
		
//		for itemCat in Assoc.Keys(updateInfo.AttrData.fData)
//			
//			if trSettings.categoryID in itemCat
//				
//				Dynamic fi17attrVal = updateInfo.AttrData.fData.(itemCat).Values[1].(trSettings.FI_17_AttributeID).Values
//				if (isDefined(fi17attrVal) && Type(fi17attrVal) == ListType && length(fi17attrVal)>0 && isDefined(fi17attrVal[1]))
//					
//					is17Travel  = true
//				end
//			end
//		end
		
		for itemCat in Assoc.Keys(updateInfo.AttrData.fData)
			
			if settings.FinanceInvoicesCategoryID in itemCat
				
				Dynamic fiAttrVal = updateInfo.AttrData.fData.(itemCat).Values[1].(settings.FIAttributeID).Values
				if (isDefined(fiAttrVal) && Type(fiAttrVal) == ListType && length(fiAttrVal)>0 && isDefined(fiAttrVal[1]))
					
					if( Length(fiAttrVal[1])>1 && fiAttrVal[1][1:2] == "17" )
						
						is17Travel  = true
					end
				end
			end
		end
		
		Boolean doContinue = false
		if is17Travel
			// check status value
			for itemCat in Assoc.Keys(updateInfo.AttrData.fData)
				
				if settings.FinanceInvoicesCategoryID in itemCat
					
					Dynamic statusVal = updateInfo.AttrData.fData.(itemCat).Values[1].(settings.StatusAttributeID).Values
					if (isDefined(statusVal) \
						&& Type(statusVal) == ListType \
						&& length(statusVal)>0 \
						&& isDefined(statusVal[1])\
						&& statusVal[1] == settings.StatusToTreasury)
						
						doContinue = true
					end
				end
			end
		end
		
		if (doContinue)
			
			Record rec
			RecArray changes = updateInfo.valueChanges
			Integer i = 1
			for (i = 1; i<=Length(changes); i+=1)
				
				rec = changes[i]
				if (rec.CatID == settings.FinanceInvoicesCategoryID \
					&& rec.AttrID == settings.StatusAttributeID \
					&& rec.Old != rec.New)
					
					return assoc{ "ok":true, "continue" : true, "errMsg": "" }
				end
			end
		end
		
		return assoc{ "ok":true, "continue" : false, "errMsg": "" }
	end
end