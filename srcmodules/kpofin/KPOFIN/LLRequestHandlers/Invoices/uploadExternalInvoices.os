package KPOFIN::LLRequestHandlers::Invoices

public object uploadExternalInvoices inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "sessionID", StringType, "sessionID", false }, \
				{ "accountantID", IntegerType, "accountantID", true }, \
				{ "SeniorAccountantID", IntegerType, "SeniorAccountantID", true }, \
				{ "SectionHeadID", IntegerType, "SectionHeadID", true } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
			
			
		if( !r.RoleType )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "status": "Type isn't filled." } ) )
		end
		if( !r.AccountantID && \
			!r.SeniorAccountantID && \
			!r.SectionHeadID ) 
			
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "status": "Recipient isn't field" } ) )
		end
		Object		prgCtx = .PrgSession()
		Assoc retVal = Assoc{"ok":false, "status":Undefined}
		
		Assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		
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
													settings.invRegistratorsParentID )
		
		if IsError(parentNode) || IsUndefined(parentNode)
			retVal.status = [KPOFIN_ERRORS.InvParentNotFound] + Str.String(parentNode)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) );
		end
		
		assoc newInvoiceFolderData = $KPOFIN.Utils.getStatusFolder( prgCtx, parentNode.pID, settings, "New Invoice" )
		if( !newInvoiceFolderData.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( newInvoiceFolderData ) )
		end
		
		String nodeName = fileName
		//******* <<< Only create node  >>> *******
		string parentInvoiceName = Str.Elements( r.file_filename, '.' )[1]
		assoc invoiceParent = $KPOFIN.Utils.getParentInvoice( prgCtx, newInvoiceFolderData.node, parentInvoiceName, settings )
		if( !invoiceParent.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( invoiceParent ) )
		end
		Assoc res = $KPOFIN.Utils.CreateNode( prgCtx, invoiceParent.node, nodeName, fileInfo )
		
		if !res.ok
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
		end
		
		dapinode newNode = res.value
		
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newNode.pID, { settings.FinanceInvoicesClassificationID }, { 199, 196 } )
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
		end
		
		res = .getNodeCaregories( prgCtx, newNode )
		
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "status": res.errMsg } ) )
		end
		
		dynamic itemAttrData = res.AttrData
		integer financeInvoicesCategoryID = settings.FinanceInvoicesCategoryID
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.IsInvoiceAttributeID, true )
		
		if( r.accountantID )
			
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.AccountantAttributeID, r.accountantID )
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.StatusAttributeID, settings.StatusNewInvoice )
			
			res = $KPOFIN.Utils.getSAandSHbyAccountant(prgCtx, r.accountantID)
			if res.ok && IsDefined(res.data)
				$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.SeniorAccountantAttributeID, res.data.SeniorAcc )
				$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.SectionHeadAttributeID, res.data.SectionHead )
			end
			
		end
		
		if( r.SeniorAccountantID )
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.SeniorAccountantAttributeID, r.SeniorAccountantID )
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.StatusAttributeID, settings.StatusForPosting )
			
			res = $KPOFIN.Utils.getSHbySeniorAcc(prgCtx, r.SeniorAccountantID)
			if res.ok && IsDefined(res.data)
				$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.SectionHeadAttributeID, res.data.SectionHead )
			end
		end
		
		if( r.SectionHeadID )
			
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.SectionHeadAttributeID, r.SectionHeadID )
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.StatusAttributeID, settings.StatusForApproval )
		end
		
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
