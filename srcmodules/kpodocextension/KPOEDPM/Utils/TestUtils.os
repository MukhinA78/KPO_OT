package KPOEDPM::Utils

public Object TestUtils inherits KPOEDPM::KPOEDPMRoot
	
	function void test_NodeReposition()
		
		Integer		nodeID = 10220798
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		DAPINODE	node = DAPI.GetNodeByID(prgCtx.DSession().fSession, nodeID)
		//Dynamic		res = $LLIAPI.LLNodeSubsystem.GetItem($ApplTypeCompoundDoc).NodeReposition(node, 1)
		node.pOrdering = 0
		Dynamic status = DAPI.UpdateNode( node )
		String	stop = 'stop'
	end
	
	function void test_File()
		
		String	path = 'C:\temp\filetest\test.docx'
		File	tempFile = File.Open(path, File.WriteMode)
		File.Close( tempFile )
		
	end
	
	function void _testMukh()
		
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Assoc		settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		Assoc res = .getVendorCode( prgCtx, settings, '00049011' )
			if !res.ok
				/*.log( "ERROR: REST/UploadInvoiceDocument->getVendorCode." )
				.result( self, res )
				return*/
			end
		Integer		vendorCodeRecID = res.data.Attr_RecordID
		String		vendorName = res.data.VendorName
		
		String		parentInvoiceName = Str.Format("Travel Request 00%1 | %2 | %3", '00049011', vendorName, '0000015684')
		
		res = $KPOFIN.TRUtils.createParentForTR( prgCtx, settings, parentInvoiceName )
		
		echo( Str.ValueToString(res) )
		
	end
	
	function assoc getVendorCode(object prgCtx, Assoc settings, String EmployeeID)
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
			retVal.errMsg = str.format("getVendorCode: more than one value was found: %1 for EmployeeID '%2'", Str.String(RecArray.ColumnToList(res.data, "Attr_RecordID")), EmployeeID)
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
