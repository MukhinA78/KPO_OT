package KPOFIN::LLRequestHandlers::Invoices

public Object processInvoices3 inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "invDataID", IntegerType, "invDataID", false },
				{ "accountantID", IntegerType, "accountantID", false }\
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()		
		
		Assoc retVal = Assoc{"ok": true, "errMsg":Undefined, "invDataID": .fArgs.invDataID}
		dapinode	mainDoc = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, .fArgs.invDataID)
		
		if(isUndefined(mainDoc) || isError(mainDoc))
			retVal.ok = false
			retVal.errMsg = str.format("Error getting node by ID = ", .fArgs.invDataID)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem(mainDoc.pSubType)
		assoc nodeData = llnode.NodeCategoriesGet(mainDoc)
		
		Assoc	settings = $KPOFIN.Utils.getSettings(prgCtx)
		
		Boolean isUpdateRequired = false				

		Integer accountantCurrent = $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.attrData, settings.FinanceInvoicesCategoryID, settings.AccountantAttributeID)[1]
				
		if (.fArgs.accountantID != accountantCurrent)
			$SSCOMMON.Utils.SetAttrValue(
				nodeData.attrData,
				settings.FinanceInvoicesCategoryID,
				settings.AccountantAttributeID,
				.fArgs.accountantID)			
			isUpdateRequired = true
		end
		
		if isUpdateRequired
			assoc updateRes =  llnode.NodeCategoriesUpdate(mainDoc, nodeData.attrData)
			if(!updateRes.ok)
				retVal.ok = false
				retVal.errMsg = updateRes.errMsg
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
			end
			assoc res = $kpofin.Utils.changeInvoiceStatus(prgCtx, mainDoc.pID, "New Invoice")
			if !res.ok
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
			end
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
	end
		
end
