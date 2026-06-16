package KPOFIN::LLRequestHandlers::Invoices

public object uploadUrgentInvoices inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	dynamic	fCtxOut
	dynamic	fCon
	override	List fPrototype =\
			{\
				{ "sessionID", StringType, "sessionID", false }, \
				{ "departmentNodeID", IntegerType, "departmentNodeID", false }, \
				{ "departmentName", StringType, "departmentName", true }, \
				{ "CatType", IntegerType, "CatType", true }, \
				{ "DocType", IntegerType, "DocType", true }, \
				{ "IsInvoice", BooleanType, "DocType", true }, \
				{ "invoiceName", StringType, "invoiceName", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	llNode
		Object	originPrgCtx = .PrgSession()
		Object	prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		
		.fCon = prgCtx.fDbConnect.fConnection
		.fCtxOut = ctxOut
		
		CAPI.StartTransaction( .fCon )
		
		Assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		dynamic FCApproveSettings = $KPOFIN.Utils.getFCApprovalSettings( prgCtx )
		
		if !(IsFeature(r, "file") && IsDefined(r.file) && Length(r.file) > 0)
			return ._error( [KPOFIN_ERRORS.FileNotUploadToServer] )
		end
		
		boolean isInvoice = false, isMemo = true
		String fileName = r.file_filename
		
		if( $KPOFIN.Utils.unescapeHTML( r.invoiceName ) == fileName )
			isInvoice = true
		end
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : fileName }
		
		DAPINODE parentNode
		
		parentNode = DAPI.GetNodeById(	prgCtx.DapiSess(),\
											DAPI.BY_DATAID,\
											r.departmentNodeID )
		
		string departmentName = $KPOFIN.Utils.unescapeHTML( Web.Unescape( r.departmentName ))
		assoc res, depCodeData = $Kpofin.Utils.getDepartmentIDByName( prgCtx, departmentName )
		integer depCodeAttrValue
		if( depCodeData.ok && length( depCodeData.data ) > 0 )
			depCodeAttrValue = depCodeData.data[ 1 ].Attr_RecordID
		end
		
		if IsError( parentNode ) || IsUndefined( parentNode )
			return ._error( [KPOFIN_ERRORS.InvParentNotFound] + Str.String( parentNode ) )
		end
		
		String nodeName = fileName
		
		string strPriority = "2: Medium"
		if( r.DocType && r.CatType )
			string sqlStr = str.format( "select [Attr_Priority], [Attr_IsMemo] from [KPO_FIN_CategoriesOfMemo] where Attr_RecordID = %1", r.CatType )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if( res.ok && length( res.data ) > 0 )
				if( res.data[1].Attr_IsMemo )
					isMemo = true
				else
					isMemo = false
				end
				//isMemo = !!( res.data[1].Attr_IsMemo ) ? !!true : !!false
				integer priority = res.data[1].Attr_Priority
				if( priority == 1 )
					strPriority = "1: High"
				elseif( priority == 3 )
					strPriority = "3: Low"
				end
			end
		end
		
		//******* <<< Only create node  >>> *******
		string parentInvoiceName = Str.Join(Str.Elements( $KPOFIN.Utils.unescapeHTML( r.invoiceName ), '.' )[:-2], '.') //crop file extension
		
		assoc invoiceParent
		
		invoiceParent = $KPOFIN.Utils.getParentForApprovalMemorandum( originPrgCtx, parentNode, parentInvoiceName, settings )
		
		if( !invoiceParent.ok )
			return ._error( invoiceParent.status )
		end
		res = $KPOFIN.Utils.CreateNode( originPrgCtx, invoiceParent.node, nodeName, fileInfo )
		
		if !res.ok
			return ._error( res.errMsg )
		end
		
		dapinode newNode = res.value
		
		res = .getNodeCaregories( prgCtx, newNode )
		
		if( !res.ok )
			return ._error( res.errMsg )
		end
		
		dynamic itemAttrData = res.AttrData
			
		// add memo category
		integer memoTemplateID = FCApproveSettings.MemoTemplateID
		
		if( !isDefined( FCApproveSettings ) )
			return ._error( "Settings no performed." )
		end
		
		DAPINODE memoTemplate = DAPI.GetNodeById(
			prgCtx.DapiSess(),\
			DAPI.BY_DATAID,\
			memoTemplateID )
			
		if( !isDefined( memoTemplate ) )
			return ._error( "Settings for 'Template memorandum' no performed. " )
		end
		
		llNode = $LLIApi.LLNodeSubsystem.GetItem( memoTemplate.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( memoTemplate )
		
		if( !isMemo )
			dynamic _key
			for _key in assoc.keys( nodeData.attrData.fData )
				if( _key[1] == FCApproveSettings.FinanceMemoCategoryID )
					Assoc.Delete( nodeData.attrData.fData, _key )
					Assoc.Delete( nodeData.attrData.fDefinitions, _key )
				end
			end
		end
		
		itemAttrData.fData = nodeData.attrData.fData
		itemAttrData.fDefinitions = nodeData.attrData.fDefinitions
		
		DAPINODE parentCNode = DAPI.GetNodeById(
			prgCtx.DapiSess(),\
			DAPI.BY_DATAID,\
			newNode.pParentID )
		if( !isDefined( memoTemplate ) )
			return ._error( "Can't get compaund node. " )
		end
		
		integer financeInvoicesCategoryID = settings.FinanceInvoicesCategoryID
		if( isInvoice )
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.IsInvoiceAttributeID, true )
		else
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.IsInvoiceAttributeID, false )
		end
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.DepartamentPerformerAttributeID, originPrgCtx.fUserID )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.PriorityAttributeID, strPriority )
		
		if( depCodeAttrValue )
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.DepartmentCodeAttributeID, depCodeAttrValue )
		end
		
		// set memo attrs
		if( isMemo )
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, FCApproveSettings.FinanceMemoCategoryID, FCApproveSettings.DocTypeAttributeID, r.DocType )
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, FCApproveSettings.FinanceMemoCategoryID, FCApproveSettings.CatTypeAttributeID, r.CatType )
		end
		llNode = $LLIApi.LLNodeSubsystem.GetItem( parentCNode.pSubType )
		nodeData = llnode.NodeCategoriesGet( parentCNode )
		if( Assoc.Keys( nodeData.attrData.fData ) != Assoc.Keys( itemAttrData.fData ) )
			// only first iteration (opdate categories for compaund)
			nodeData.attrData.fData = itemAttrData.fData
			nodeData.attrData.fDefinitions = itemAttrData.fDefinitions
			llNode.NodeCategoriesUpdate( parentCNode, nodeData.attrData )
		end
		
		llNode = $LLIAPI.LLNodeSubSystem.getItem( newNode.pSubType )
		res = llNode.NodeCategoriesUpdate( newNode, itemAttrData )
		if( !res.ok )
			return ._error( "Cant update categories for node " + newNode.pName + ": " + Str.String( res.errMsg ) )
		end
		
		//intiate WF
		CAPI.EndTransaction( .fCon, CAPI.COMMIT )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, 
			web.ToJSON( assoc{	"ok" : true,
								"isInvoice":isInvoice,
								"node":assoc{	"id":newNode.pID,
								"url": $KPOFIN.Utils.getNodeCatUrl(newNode.pID, .Url())},
								"status": "OK" } ) )
	end
	function dynamic _error( string errorMessage )
		CAPI.EndTransaction( .fCon, CAPI.rollback )
		return $SSCOMMON.Utils.sendJSON( .fCtxOut, this,
				web.ToJSON( assoc{ "ok" : false, "status": Str.String( errorMessage ) } ) )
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
