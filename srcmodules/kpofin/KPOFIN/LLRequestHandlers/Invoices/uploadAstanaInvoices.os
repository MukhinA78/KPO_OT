package KPOFIN::LLRequestHandlers::Invoices

public object uploadAstanaInvoices inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "sessionID", StringType, "sessionID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Assoc retVal = Assoc{"ok":false, "status":Undefined}
		
		Assoc settings = $KPOFIN.Utils.getAstanaSettings( prgCtx )
		
		if !(IsFeature(r, "file") && IsDefined(r.file) && Length(r.file) > 0)
			retVal.status = [KPOFIN_ERRORS.FileNotUploadToServer]
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		String fileName = r.file_filename
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : fileName }
		
		DAPINODE parentNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													settings.AstanaNewInvFolderID )
		
		if IsError(parentNode) || IsUndefined(parentNode)
			retVal.status = [KPOFIN_ERRORS.InvParentNotFound] + Str.String(parentNode)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) );
		end
		
		String nodeName = fileName
		//******* <<< Only create node  >>> *******
		string parentInvoiceName = Str.Elements( r.file_filename, '.' )[1]
		assoc invoiceParent = $KPOFIN.Utils.getAstInvoiceCompaund( prgCtx, parentNode, parentInvoiceName, settings )
		
		if( !invoiceParent.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( invoiceParent ) )
		end
		
		Assoc res = $KPOFIN.Utils.CreateNode( prgCtx, invoiceParent.node, nodeName, fileInfo )
		
		if !res.ok
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
		end
		
		dapinode newNode = res.value
		
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newNode.pID, { settings.FinanceAstanaInvoicesClassificationID }, { 199, 196 } )
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
		end
		
		res = .getNodeCaregories( prgCtx, newNode )
		
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
		end
		
		dynamic itemAttrData = res.AttrData
		integer financeInvoicesCategoryID = settings.AstanaFinanceInvoicesCategoryID
		
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.ESFRegNumAttributeID, parentInvoiceName )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.StatusAttributeID, settings.StatusNewInvoice )
		
		object llNode = $LLIAPI.LLNodeSubSystem.getItem( newNode.pSubType )
		res = llNode.NodeCategoriesUpdate( newNode, itemAttrData )
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this,
				web.ToJSON( assoc{ "ok" : false, "status": "Cant update categories for node " + newNode.pName + ": " + Str.String( res.errMsg ) } ) )
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true, "node":assoc{"id":newNode.pID, "url": $KPOFIN.Utils.getNodeCatUrl(newNode.pID, .Url())}, "status": "OK" } ) )
	end
	
	function assoc getNodeCaregories( object prgCtx, DAPINODE node )
		string status
		if isUndefined( node ) or isError ( node )
			status = "Cant get node: " + Str.String(node)
			return $SSCOMMON.Utils.sendJSON( assoc{ "ok" : false, "status": status } )
		end
		assoc res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, node, TRUE )
		if !res.OK
			status = "Cant get categories for node " + node.pName + ": " + Str.String(res.errMsg)
			return $SSCOMMON.Utils.sendJSON( assoc{ "ok" : false, "status": status } )
		end
		
		return assoc{ "ok":true,"status":"", "attrData": res.AttrData, "node": node }
	end
end
