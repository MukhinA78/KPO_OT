package KPOFIN::NodeCallbacks

public object MoveAstInvoice inherits KPOFIN::NodeCallbacks::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = { 144 }
	/*
	Tracking the status of attributes.
	Logical binding check.
	Checking the "Status" attribute.
	Moving an "invoice" along the hierarchy.
	*/
	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		if dapiCtx.fSession.Login.UserID == 34901641//Test1
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		// Alas we have to read other nodes whatever permission absence.
		// That's why we, unfortunately, forced take Admin context.
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()//dapiCtx.fPrgCtx
		
		Assoc	settings = $KPOFIN.Utils.getAstanaSettings( prgCtx )
		boolean	go = .availabilityAstDocCheck( prgCtx, node, settings )
		
		if( !go )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		go = .checkStatusChange( prgCtx, node, updateInfo, settings )
		
		if( !go )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		if	(	isFeature( updateInfo, 'upgradedCategories' ) && \
				length( updateInfo.upgradedCategories ) > 0 && \
				updateInfo.upgradedCategories[1].OldVersionNum > 0 && \
				updateInfo.upgradedCategories[1].NewVersionNum > 0 && \
				updateInfo.upgradedCategories[1].OldVersionNum != updateInfo.upgradedCategories[1].NewVersionNum \
			)
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		if ( DAPI.NODE_NOT_RESERVED != node.pReserved && $LLIAPI.NodeUtil.UnreservableByID( prgCtx.DSession(), node.pReservedBy ) )
			return assoc{ "ok" : false, "errMsg" : "Document is reserved. Please make unreserve for proceed."}
		end
		
		assoc ch = .checkStatus( prgCtx, settings, node, updateInfo )
		if( !ch.proceed )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		.doCommonLogic( prgCtx, settings, node, updateInfo )
		
		dapiNode	compaundNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.pPARENTID ),
					dstParentNode
		
		go = false
		boolean fillSAP = true 
		
		list catKeys = Assoc.Keys( updateInfo.attrData.fData )
		dynamic catKey = catKeys[1]
		assoc valuesData = updateInfo.attrData.fData.( catKey )
		dynamic attrDataValues = valuesData.Values[ 1 ]
			
		if( ch.status == settings.StatusNewInvoice )
			dstParentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, settings.AstanaNewInvFolderID )
			go = true
		elseif( ch.status == settings.StatusToArchive )
			
			dstParentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, settings.AstanaArchiveFolderID )
			string postingYear = .getStrPostingYear( prgCtx, attrDataValues.( settings.PostingYearAttributeID ).Values[ 1 ] )
			assoc psYa = .getYearFolder( prgCtx, dstParentNode.pID, postingYear )
			if( psYa.ok )
				dstParentNode = psYa.node
			end
			go = true
		elseif( ch.status == settings.StatusToTreasury )
			dstParentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, settings.AstanaTreasuryFolderID )
			go = true
		elseif( ch.status == settings.StatusToCostController )
			dstParentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, settings.AstanaCostControllerFolderID )
			fillSAP = true
			go = true
		elseif( ch.status == settings.StatusToAccountants )
			dstParentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, settings.AstanaAccountantsFolderID )
			fillSAP = true
			go = true
		end
		if( go )
			.nodeMoveByAdmin(
				settings,
				updateInfo,
				node,
				compaundNode, 
				dstParentNode,
				ch.status, prgCtx )
			
			if( fillSAP )
				.setAttrFromSAP( prgCtx, node, settings, attrDataValues, updateInfo )
			end
		end
		return assoc{ "ok":true, "errMsg": "" }
	end
	
	function assoc doCommonLogic( object prgCtx, assoc settings, dapinode node, assoc updateInfo )
		// Update parent (Compound) attributes
		dapinode compoundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID )
		if( isUndefined( compoundNode ) || isError( compoundNode ) )
			return assoc{ "ok":false, "errMsg": "Cannot get compound node" }
		end
		
		if compoundNode.pSubType != 136
			return assoc{ "ok":false, "errMsg": "The document is not located inside the compound" }
		end
		
		object llcompoundNode = $LLIApi.LLNodeSubsystem.GetItem( compoundNode.pSubType )
		dynamic compoundData = llcompoundNode.NodeCategoriesGet( compoundNode )
		if( !compoundData.ok )
			return assoc{ "ok":false, "errMsg": "Cannot get compound category data" }
		end
		
		object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( node )
		
		if( !nodeData.ok )
			return assoc{ "ok":false, "errMsg": "Cannot get node category data" }
		end
		
		compoundData.AttrData.fData = nodeData.AttrData.fData
		//$SSCOMMON.Utils.SetAttrValue( compoundData.AttrData, settings.FinanceInvoicesCategoryID, settings.IsInvoiceAttributeID, false )
		llcompoundNode.NodeCategoriesUpdate ( compoundNode, compoundData.AttrData )
		return assoc{ "ok":true, "errMsg": "" }
	end
	
	function boolean checkStatusChange( object prgCtx, dapinode node, assoc updateInfo, assoc settings )
		
		if( !isFeature( updateInfo, "valueChanges" ) || length( updateInfo.valueChanges ) <= 0 )
			return false
		end
		integer i
		for( i = 1; i<=length( updateInfo.valueChanges ); i+=1 )
			integer attrID = settings.StatusAttributeID
			record item = updateInfo.valueChanges[i]
			if( item.AttrID == attrID && item.Old != item.New)
				return true
			end
		end
		
		return false
	end
	
	function assoc getYearFolder( object prgCtx, integer parentID, string year_str )
		
		string sqlStr = str.format( "select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									parentID, year_str )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if ( !res.ok )
			return res
		end
		dynamic accountantFolder
		if( length( res.data ) > 0 )
			accountantFolder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID )
			if( isError( accountantFolder ) )
				string err = Error.ErrorToString( accountantFolder )
				return assoc{ "ok" : false, "status" : err }
			end
			return assoc{ "ok" : true, "status" : "", "node":accountantFolder }
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID )
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem( 0 )
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc( parentNode, year_str, allocInfo, undefined )
		
		if ( !res.ok )
			return assoc{ "ok" : false, "status" : str.format( "[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String( res.errMsg ) ) }
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			return assoc{ "ok" : false, "status" : str.format( "[KPOFIN_ERRORS.CannotAllocateNode] %1 ",  Str.String( res.errMsg ) ) }
		end
		return assoc{ "ok" : true, "status" : "", "node":newNode }
	end
	
	function assoc setAttrFromSAP(
		object prgCtx,
		dapinode node,
		assoc settings, assoc attrDataValues,
		assoc updateInfo )
		
		string FI = attrDataValues.( settings.FIAttributeID ).Values[ 1 ]
		string postingYear = .getStrPostingYear( prgCtx, attrDataValues.( settings.PostingYearAttributeID ).Values[ 1 ] )
		
		if( postingYear == '' || isUndefined( postingYear ) )
			return assoc{"ok":false, "errMsg":"Attribute Posting year isn't filled."}
		end
		
		assoc sapRes = $kpofin.Utils.getSAPDataByFI( prgCtx, FI, postingYear )
		record sapData
		if( !sapRes.ok )
			return sapRes
		end
		if( length( sapRes.SAPreturn ) == 0 )
			
			return assoc{ "ok":false, "errMsg": str.format("Error. For FI=%1 and Posting Year=%2 could not find matches on SAP side.", FI, postingYear) }
		elseif( length( sapRes.SAPreturn ) > 0 )
			sapData = sapRes.SAPreturn[ 1 ]
			//fill attributes
			// 1) prepare
			string referenceValue = sapData.REFERENCE
			string currencyValue = sapData.CURRENCY_DOC
			string assigment = sapData.ASSIGMENT
			string sapVendorID = sapData.VENDOR
			integer ecmVendorID
			if( sapVendorID )
				ecmVendorID = .getVendorID(prgCtx, sapVendorID )
			end
			string strDueDate = sapData.DUE_DATE
			date dueDate
			if( strDueDate )
				dueDate = Date.StringToDate( strDueDate, "%d.%m.%Y" )
			end
			// 2) fill
			// Reference
			$SSCOMMON.Utils.SetAttrValue(
				updateInfo.attrData,
				settings.AstanaFinanceInvoicesCategoryID,
				settings.ReferenceAttributeID,
				referenceValue )
			// Currency
			$SSCOMMON.Utils.SetAttrValue(
				updateInfo.attrData,
				settings.AstanaFinanceInvoicesCategoryID,
				settings.CurrencyAttributeID,
				currencyValue )
			// Assignment
			$SSCOMMON.Utils.SetAttrValue(
				updateInfo.attrData,
				settings.AstanaFinanceInvoicesCategoryID,
				settings.AssignmentAttributeID,
				assigment )
			// Vendor
			$SSCOMMON.Utils.SetAttrValue(
				updateInfo.attrData,
				settings.AstanaFinanceInvoicesCategoryID,
				settings.VendorCodeAttributeID,
				ecmVendorID )
			// Due Date
			$SSCOMMON.Utils.SetAttrValue(
				updateInfo.attrData,
				settings.AstanaFinanceInvoicesCategoryID,
				settings.DueDateAttributeID,
				dueDate )
			// 3) Update
			object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			assoc res = llNode.NodeCategoriesUpdate( node, updateInfo.attrData )
			if !res.OK
				return assoc{"ok":false, "errMsg": "Cant update categories for node " + node.pName + ": " + Str.String( res.errMsg ) }
			end
			
		end
		
		return assoc{"ok":true, "updateInfo":updateInfo}
	end
	
	override function string getStrPostingYear( object prgCtx, integer dictVal )
		if( isUndefined( dictVal ) )
			return ""
		end
		string sqlStr = "select [Attr_Year] from [KPO_FIN_InvoiceYears] where [Attr_RecordID]=%1"
		sqlStr = str.format( sqlStr, dictVal )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok  || length( res) <= 0 )
			return ""
		end
		return res.data[1].Attr_Year
	end
	
	function integer getVendorID( object prgCtx, string vendorCode )
		
		string sqlStr = "select [Attr_RecordID] from [KPO_FIN_InvoiceBinVendors] where [VendorID]=N'%1'"
		sqlStr = str.format( sqlStr, vendorCode )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok || length( res) <= 0 )
			return undefined
		end
		return res.data[1].Attr_RecordID
	end
	
	function assoc nodeMoveByAdmin(	assoc settings, 
									assoc updateInfo,
									dapinode invoiceNode,
									dapinode compaundNode,
									dapinode dstParentNode,
									integer status, object prgCtx = undefined )
		
		prgCtx = $SSCommon.Utils.getAdminPrgCtxProxy(prgCtx)
		compaundNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, compaundNode.pID ) // for adm session
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( compaundNode.pSubType )
		if isDefined( llNode ) && isNotError( llNode )
			
			assoc res = llNode.NodeMove( compaundNode, dstParentNode, compaundNode.pName )
			if( res.ok )
				
				if( isDefined( settings.TransferDateToTreasuryAttributeID ) &&
					isDefined( settings.DocumentArchivedAttributeID )
				)
					if( dstParentNode.pID == settings.AstanaTreasuryFolderID )
						$SSCOMMON.Utils.SetAttrValue(
							updateInfo.attrData,
							settings.AstanaFinanceInvoicesCategoryID,
							settings.TransferDateToTreasuryAttributeID,
							date.now() )
						
						llnode = $LLIApi.LLNodeSubsystem.GetItem( invoiceNode.pSubType )
						llNode.NodeCategoriesUpdate( invoiceNode, updateInfo.attrData )
					elseif( dstParentNode.pID == settings.AstanaArchiveFolderID )
						$SSCOMMON.Utils.SetAttrValue(
							updateInfo.attrData,
							settings.AstanaFinanceInvoicesCategoryID,
							settings.DocumentArchivedAttributeID,
							date.now() )
						
						llnode = $LLIApi.LLNodeSubsystem.GetItem( invoiceNode.pSubType )
						llNode.NodeCategoriesUpdate( invoiceNode, updateInfo.attrData )
					end
				end
			end
			return res
		else
			return assoc{ "ok":true, "errMsg": "Can't get llnode object." }
		end
	end
	
	function assoc checkStatus( object prgCtx, assoc settings, dapinode node, assoc updateInfo )
		integer i
		record attr
		
		for( i = 1; i<=length( updateInfo.valueChanges ); i += 1)
			attr = updateInfo.valueChanges[ i ]
			
			if ( attr.AttrID == settings.StatusAttributeID && attr.Old != attr.New )
				return assoc{ "proceed":true, "status": attr.New }
			elseif( attr.AttrID == settings.StatusAttributeID && attr.Old == attr.New )
				return assoc{ "proceed":false, "status": attr.New }
			end
		end
		if( length( updateInfo.valueChanges ) == 0 )
			
			integer status
			if( updateInfo.attrData && updateInfo.attrData.fData )
				dynamic catKey = Assoc.Keys( updateInfo.attrData.fData )[1]
				status = updateInfo.attrData.fData.( catKey ).Values[ 1 ].( settings.StatusAttributeID ).Values[ 1 ]
			end
			return assoc{ "proceed":true, "status": status }
		end
		return assoc{ "proceed":false, "status": undefined }
	end
end
