package KPOFIN::LLRequestHandlers::Invoices

public object invChangeAccountant inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "invDataID", IntegerType, "Invoice node ID", false }, \
				{ "accoutantID", IntegerType, "Accountant ID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Assoc		retVal, res,
					settings = $KPOFIN.Utils.getSettings( prgCtx )
		integer financeInvoicesCategoryID = settings.FinanceInvoicesCategoryID,
				invID = r.invDataID
		
		DAPINODE node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, invID)
		if isUndefined( node ) or isError ( node )
			retVal.ok = false
			retVal.status = "Cant get node: " + Str.String(node)
			
			$KPOFIN.Utils.UpdateINVStatus( prgCtx, r.RegNum, -1, retVal.status )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, node, TRUE )
		if !res.OK
			retVal.ok = false
			retVal.status = "Cant get categories for node " + node.pName + ": " + Str.String(res.errMsg)
			$KPOFIN.Utils.UpdateINVStatus(prgCtx, r.RegNum, -1, retVal.status)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal))
		end
		
		dynamic itemAttrData = res.AttrData
		integer accountantAttrID = settings.AccountantAttributeID
		
		$SSCOMMON.Utils.SetAttrValue(itemAttrData, financeInvoicesCategoryID, accountantAttrID, r.accoutantID )
		
		Object llNode = $LLIAPI.LLNodeSubSystem.getItem( node.pSubType )
		res = llNode.NodeCategoriesUpdate( node, itemAttrData )
		
			if !res.OK
			retVal.ok = false
			retVal.status = "Cant update categories for node " + node.pName + ": " + Str.String( res.errMsg )
			$KPOFIN.Utils.UpdateINVStatus(prgCtx, r.RegNum, -1, retVal.status )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		res = assoc{"ok":true}
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
