package KPOFIN::LLRequestHandlers::Invoices

public object processInvoices2 inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "accountantID", IntegerType, "Accountant ID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		Assoc ret = Assoc{"ok": true, "status":Undefined, "hashKey" : r.hashKey}
		Dynamic res = .check( prgCtx, r )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		
		assoc content = Str.StringToValue( res.data[1].content )
		integer invID = res.data[1].invDataID
		
		res = .getNodeCaregories( prgCtx, invID, r.RegNum )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		
		dynamic itemAttrData = res.AttrData
		dapinode node = res.node
		
		assoc settings = $KPOFIN.Utils.getSettings( prgCtx )
		//update category attrs
		res = .getFillAttributes( prgCtx, settings, content, itemAttrData, r.accountantID, r.RegNum )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		itemAttrData = res.itemAttrData
		ret.data = res.data
		object llNode = $LLIAPI.LLNodeSubSystem.getItem( node.pSubType )
		res = llNode.NodeCategoriesUpdate( node, itemAttrData )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this,
				web.ToJSON( assoc{ "ok" : false, "hashKey" : r.hashKey, "status": "Cant update categories for node " + node.pName + ": " + Str.String( res.errMsg ) } ) )
		end
		
		//update DB info
		$KPOFIN.Utils.UpdateINVStatus( prgCtx, r.RegNum, 1, "OK" )
		
		assoc accounantFolderData = $KPOFIN.Utils.getUserFolder( prgCtx, r.accountantID, settings, settings.invAccountantsParentID )
		if( !accounantFolderData.ok )
			
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this,
				web.ToJSON( assoc{ "ok" : false, "hashKey" : r.hashKey, "status": "Can't get accountant node " + node.pName + ": " + Str.String( accounantFolderData.errMsg ) } ) )
		end
		
		dapinode accountantNode = accounantFolderData.node
		assoc newInvoiceFolderData = $KPOFIN.Utils.getStatusFolder( prgCtx, accountantNode.pID, settings, "New Invoice" )
		if( !newInvoiceFolderData.ok )
			
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this,
				web.ToJSON( assoc{ "ok" : false, "hashKey" : r.hashKey, "status": "Can't get accountant node " + node.pName + ": " + Str.String( newInvoiceFolderData.errMsg ) } ) )
		end
		
		/* ******
		 * Now we no need move compound, because we move it early in Callback
		 * ******
		dapinode statusNode = newInvoiceFolderData.node
		
		// move node
		
		llNode = $LLIAPI.LLNodeSubsystem.GetItem( 136 )
		if isDefined( llNode ) && isNotError( llNode )
			
			DAPINODE nodeParent = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.pPARENTID )
			res = llNode.NodeMove( nodeParent, statusNode, nodeParent.pName)
			if ( IsError( res ) )
				
				CAPI.EndTransaction( con, CAPI.rollback )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "hashKey" : r.hashKey, "status": Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], nodeParent.pName, accountantNode.pName ) } ) )
			end
			if ( !res.ok )
				
				CAPI.EndTransaction( con, CAPI.rollback )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this,
					web.ToJSON( assoc{ "ok" : false, "hashKey" : r.hashKey, "status": res.errMsg } ) )
			end
		else
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this,
				web.ToJSON( assoc{ "ok" : false, "hashKey" : r.hashKey, "status": "Can't get llnode object" } ) )
		end
		* 
		 */
		CAPI.EndTransaction( con, CAPI.COMMIT )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( ret ) )
	end
	
	function assoc getFillAttributes( object prgCtx, assoc settings, assoc content, dynamic itemAttrData, integer accountantID, string regNum )
		
		integer financeInvoicesCategoryID = settings.FinanceInvoicesCategoryID
		dynamic map = settings.mapRows
		
		if!( financeInvoicesCategoryID && map )
			return assoc{"ok":false, "status": "Incorrect settings. Please call to administrator."}
		end
		// fill map data
		string firstRegNumCharacter = regNum[1]
		dynamic chCharacterType = Str.StringToInteger( firstRegNumCharacter )
		integer vIndex = 1
		if( isDefined( chCharacterType ) )
			vIndex = chCharacterType
		end
		integer i = 1
		list attrsForFill
		for( i = 1; i <= length( map ); i += 1)
			
			if( map[i].AttrID )
				attrsForFill = list.setAdd( attrsForFill, map[i].AttrID )
			end
		end
		
		for( i = 1; i <= length( attrsForFill ); i += 1)
			integer aID = attrsForFill[ i ]
			list	values
			assoc aValData = $KPOFIN.XMLUtils.getDataForAttributeByXML( settings, content, aID )
			if( aValData.ok )
				values = aValData.data
			end
			
			dynamic resVal = values[ vIndex ]
			$SSCOMMON.Utils.SetAttrValue(
					itemAttrData,
					financeInvoicesCategoryID, aID, resVal )
		end
		
		// fill other
		integer invoiceType = $KPOFIN.XMLUtils.getInvoiceType( settings, content )
		//string companyName = $KPOFIN.XMLUtils.getCompanyName( settings, content )
		assoc companyNameData = ( isDefined( content ) ) ? $KPOFIN.XMLUtils.getDataForAttributeByXML( settings, content, settings.CompanyNameAttributeID ) : assoc{"ok":false, "errMsg":"Corrupted XML."}
			
		string companyName = ""
		string index = regNum[1]
		
		if( companyNameData.ok )
			if( index != 'E' && length( companyNameData.data ) > 0 )
				companyName = companyNameData.data[ Str.StringToInteger( index ) ]
			else
				companyName = companyNameData.data[ 1 ]
			end
		end
		integer accountantAttrID = settings.AccountantAttributeID
		
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID,  settings.ESFRegNumAttributeID, regNum )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, accountantAttrID, accountantID )
		assoc res = $KPOFIN.Utils.getSAandSHbyAccountant(prgCtx, accountantID)
		if res.ok && IsDefined(res.data)
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.SeniorAccountantAttributeID, res.data.SeniorAcc )
			$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.SectionHeadAttributeID, res.data.SectionHead )
		end
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.InvoicesTypeAttributeID, invoiceType )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.StatusAttributeID, settings.StatusNewInvoice )
		$SSCOMMON.Utils.SetAttrValue( itemAttrData, financeInvoicesCategoryID, settings.IsInvoiceAttributeID, true )
		assoc ret = assoc{"ok":true}
		ret.itemAttrData = itemAttrData
		ret.data = Assoc.CreateAssoc()
		ret.data.invoiceType = invoiceType
		ret.data.companyName = companyName
		return ret
	end
	
	function assoc getNodeCaregories( object prgCtx, integer nodeID, string RegNum )
		DAPINODE node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID)
		string status
		if isUndefined( node ) or isError ( node )
			status = "Cant get node: " + Str.String(node)
			
			$KPOFIN.Utils.UpdateINVStatus( prgCtx, RegNum, -1, status )
			return $SSCOMMON.Utils.sendJSON( assoc{ "ok" : false, "status": status } )
		end
		assoc res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, node, TRUE )
		if !res.OK
			status = "Cant get categories for node " + node.pName + ": " + Str.String(res.errMsg)
			$KPOFIN.Utils.UpdateINVStatus(prgCtx, RegNum, -1, status)
			return $SSCOMMON.Utils.sendJSON( assoc{ "ok" : false, "status": status } )
		end
		
		return assoc{ "ok":true,"status":"", "attrData": res.AttrData, "node": node }
	end
	
	function dynamic check( object prgCtx, record r )
		
		Dynamic res
		String stmt = "select inv.invDataID, inv.content from KPO_FIN_InvoiceAndXml inv" + \
						" inner join DTreeCore dt on dt.DataID = inv.invDataID and dt.Deleted = 0" + \
						" where inv.registrationNumber = N'%1'"
		stmt = Str.Format(stmt, r.RegNum)
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false)
		if !res.ok
			return assoc{ "ok": false, "status":res.errMsg }
		end
		
		if Length(res.data) == 0
			return assoc{ "ok": false, "status":"Something wrong, no data found" }
		end
		return res
	end
	
	function dynamic getAttrsDef( list defs, integer attrID )
		integer i = 1
		for( i = 1; i <= length( defs ); i += 1 )
			
			if( defs[ i ].ID == attrID )
				return defs[ i ]
			end
		end
		return undefined
	end
end
