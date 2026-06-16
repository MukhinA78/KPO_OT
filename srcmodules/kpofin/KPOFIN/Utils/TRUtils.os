package KPOFIN::Utils

public object TRUtils inherits KPOFIN::KpofinRoot
	
	function dynamic getSettings( Object prgCtx )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofin', 'TRSettings' )
		return settings
	end
	
	function createParentForTR(object prgCtx, Assoc settings, String parentInvoiceName)
		assoc retVal = Assoc{ "ok" : true, "errMsg" : Undefined, "data":Undefined }
		
		Assoc TRsettings = $KPOFIN.Utils.getTRSettings(prgCtx)
		if( !TRsettings.rootfolder_ID )
			return assoc{ "ok" : false, "errMsg" : "Error settings in Root Folder." }
		end
		DAPINODE rootFolder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, TRsettings.rootfolder_ID )
		if( isError( rootFolder ) )
			string err = "Error: " + \
				Str.String( rootFolder ) + \
					str.format( "Error description: getNodeByID ID= %1 ", TRsettings.rootfolder_ID )
			return assoc{ "ok" : false, "errMsg" : err }
		end
		//String parentInvoiceName = Str.Format("Travel Request 00%1_%2", EmployeeID, TravelRequestId)
		Assoc res = $KPOFIN.Utils.getParentInvoice( prgCtx, rootFolder, parentInvoiceName, settings )
		if !res.ok
			return res
		end
		
		retVal.data = res.node
		return retVal
	end
	
	//add category TravelRequest
	function Assoc addTRCategory(Object prgCtx, DAPINODE node, Assoc trsettings)
		assoc retVal = assoc{"ok":true, "errMsg": Undefined}
		Object llnode
		Assoc nodeData
		llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		nodeData = llnode.NodeCategoriesGet( node )
		dynamic attrData, defineDocCategories//, fAttrData
		
		if( nodeData.OK )
			attrData = nodeData.AttrData
			//fAttrData = attrData.fData
			defineDocCategories  = nodeData.AttrData.AttrGroupList()
		else
			retVal.ok = false
			retVal.errMsg = Str.Format("(%1) %2 : Can't get attr data for node", node.pID, node.pName)
			return retVal
		end
		dynamic _cat
		boolean add = true
		for _cat in defineDocCategories
			if( _cat[ 1 ] == trsettings.categoryID )
				add = false
				break
			end
		end
		Dynamic res
		if( add )
			res = attrData.AttrGroupAdd( trsettings.categoryID )
			if( !res.ok )
				retVal.ok = false
				retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
				return retVal
			end
			res = llnode.NodeCategoriesUpdate( node, attrData )
			if( !res.ok )
				retVal.ok = false
				retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
				return retVal
			end
		end
		
		return retVal
	end
	
	function assoc getVendorCode(object prgCtx, String EmployeeID)
		assoc retVal = Assoc{ "ok" : true, "errMsg" : Undefined, "data":Undefined }
		// because in SAP HR EmployeeID - 8 digits, but in ERP - 10 digits
		String vendorCode = '0000000000' + EmployeeID
		vendorCode = vendorCode[-10:]  
		String query = Str.Format("select vend.Attr_RecordID, vend.VendorName from KPO_FIN_InvoiceBinVendors vend where vend.VendorID = N'%1'", vendorCode)
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !res.ok )
			retVal.ok = false
			retVal.errMsg = str.format( "getVendorCode: %1", res.errMsg )
			return retVal
		end
		if( length( res.data ) > 1 )
			retVal.ok = false
			retVal.errMsg = str.format("getVendorCode: More than one value was found: %1 for EmployeeID '%2'", Str.String(RecArray.ColumnToList(res.data, "Attr_RecordID")), EmployeeID)
			return retVal
		end
		if( length( res.data ) == 0 )
			retVal.ok = false
			retVal.errMsg = str.format("getVendorCode: EmployeeID '%1' was not found in the vendor's dictionary", EmployeeID)
			return retVal
		end
		
		retVal.data = res.data[1]
		
		return retVal
	end
end
