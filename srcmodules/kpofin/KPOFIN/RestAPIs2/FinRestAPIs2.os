package KPOFIN::RestAPIs2

public Object FinRestAPIs2 inherits RESTIMPL::RestAPIs2
	override string fResource = 'fin'
	override boolean fEnabled = true
	Assoc fSettings
	
	function void result( objRef self, assoc res )
		if ( res.ok )
			self.fResult = res
			//self.fStatusCode = 200
		else
			self.SetError( res.errMsg, "", 400)
			//self.fStatusCode = 400
			//$Kpofin.log( res.errMsg )
		end
	end
	
	function void log( Dynamic errMsg, string fileName = $Kpofin.fLogFileName )
		
		$Kpofin.log( errMsg, fileName )
	end
	
	function String getInputParamsAsString(ObjRef self)
		
		String retVal = ""
		List protopypes = .GetPrototypes()
		List prototype
		String value
		if IsFeature(self, "fRequest")
			for prototype in protopypes
				if IsFeature(self.fRequest, prototype[1])
					value = Str.String(self.fRequest.(prototype[1]))
					if prototype[1] == 'fileContent'
						value = "[" + value[:10] + "..." + value[-10:] + "]"
					elseif length(value) > 128
						value = value[:125] + "..."
					end
					retVal += prototype[1] + ": " + value + ", "
				end
			end
		end
		
		if Length(retVal) > 2
			retVal = retVal[:-3]
		end
		
		return retVal
	end
	
	function Assoc CreateAttachment( Object prgCtx,
									 Dynamic parent,
									 String name,
									 String mimeType,
									 Bytes data 
									 )
									 
		Dynamic res
		
		Object	dapiCtx = prgCtx.DSession()
		Dynamic parentNode
		
		If Type(parent) == IntegerType
			parentNode = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, parent )
		else		
			parentNode = parent
		end
		
		if IsUndefined(parentNode) || IsError(parentNode)
			return assoc{ "ok":false, "errMsg": str.format( "Can`t get parent node. Error: %1", Error.ErrorToString( parentNode ) ) }
		end
		
		Dynamic newNode = DAPI.GetNode( name, parentNode, false)
		
		if( isUndefined( newNode) || isError( newNode ) || newNode.pSUBTYPE == 136 )
			// add first version
			Assoc fileInfo = Assoc.CreateAssoc()
			
			fileInfo.file_filename = name
			fileInfo.file_content_type = mimeType
			
			res = .bytesToTempFile(data)
			if !res.ok
				return res
			end
			
			fileInfo.file = res.data
			
			res = $KPOFIN.Utils.CreateNode(prgCtx, parentNode, name, fileInfo)
			
			File.Delete( fileInfo.file )
			
			if( !res.ok )
				return res
			end
			
			newNode = res.value
		else
			//add next version
			res = .bytesToTempFile(data)
			if !res.ok
				return res
			end
			
			Assoc versionInfo  = Assoc.CreateAssoc()
			versionInfo.filename = name
			versionInfo.mimeType = mimeType
			versionInfo.VersionFile =  res.data
			versionInfo.platform = DAPI.PLATFORM_WINDOWS
			
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
			
			res = llnode.NodeAddVersion( newNode, versionInfo )
			File.Delete( versionInfo.VersionFile )
			if (!res.ok)
				return assoc{ "ok" : false, "errMsg" : res.errMsg }
			end
		end
		
		return assoc{ "ok" : true, "data" : newNode }
	end
	
	function Assoc bytesToTempFile(Bytes data)
		Assoc retVal = assoc{"ok": true, "errMsg":Undefined, "data":Undefined}
		
		string LLPath = $Kernel.SystemPreferences.GetPref( 'general', 'OTHOME' )
				
		if ( IsError ( LLPath ) )
			return assoc{ "ok" : false, "errMsg" : [RecMan_Errors.CouldNotFindInstallationDirectory] }
		end
		string tmpDir = LLPath + "temp" + File.Separator()
		if ( !File.IsDir( tmpDir ) )
		
			if ( !File.Create( tmpDir ) )
				return assoc{ "ok" : false, "errMsg" : [RecMan_Errors.CouldNotCreateTheDirectory1] }
			end	
		end
		
		string tmpFile = tmpDir + str.string( Math.Random(100000) ) + str.format("_%1", Date.Systime() )
		File.Create( tmpFile )
		object fileHandle = File.Open( tmpFile, File.WriteBinMode )
		if ( IsNotError( fileHandle ) )
			if ( File.WriteBytes( fileHandle, data ) )
				File.Close( fileHandle )
			end
		end
		
		retVal.data = tmpFile
		
		return retVal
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
	
	function test22()
		string EmployeeID = "00022055"
		if( length( EmployeeID ) == 8 )
			EmployeeID = "00" + EmployeeID
		end
		echo(EmployeeID )
	end
	function assoc checkParentExists(object prgCtx, Assoc settings, String EmployeeID, String TravelRequestId)
		
		if( length( EmployeeID ) == 8 )
			EmployeeID = "00" + EmployeeID
		end
		
		assoc retVal = Assoc{ "ok" : true, "errMsg" : Undefined, "dataID":Undefined }
		
		String query = "select distinct dt.DataID, dt.Name from DTreeCore dt " + \
					" inner join LLAttrData llref on llref.ID = dt.DataID and llref.DefID = %1 and llref.AttrID = %2 " + \
					" inner join LLAttrData llven on llven.ID = dt.DataID and llven.DefID = %1 and llven.AttrID = %3 " + \
					" INNER JOIN (SELECT llmax.ID, MAX(llmax.VerNum) AS v " + \
							" FROM LLAttrData llmax where llmax.DefID = %1 " + \
							" GROUP BY llmax.ID) mrev " + \
							" ON llref.ID = mrev.ID AND llref.VerNum = mrev.v " + \ 
							" and llven.ID = mrev.ID and llven.VerNum = mrev.v " + \
					" inner join KPO_FIN_InvoiceBinVendors vend on vend.Attr_RecordID = llven.ValInt " + \
					" where llref.ValStr = N'%4' and vend.VendorID = N'%5' " + \
					" and dt.SubType = 136 and dt.Deleted = 0"
					
		query = Str.Format(query, 
							settings.FinanceInvoicesCategoryID, 
							settings.ReferenceAttributeID, 
							settings.VendorCodeAttributeID, 
							TravelRequestId,
							EmployeeID)
		
							
							
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !res.ok )
			retVal.ok = false
			retVal.errMsg = str.format( "checkParentExists: %1", res.errMsg )
			return retVal
		end
		if( length( res.data ) > 1 )
			retVal.ok = false
			retVal.errMsg = str.format("checkParentExists: More than one parent was found: %1", Str.String(RecArray.ColumnToList(res.data, "DataID")))
			return retVal
		end
		
		if( length( res.data ) == 1 )
			retVal.DataID = res.data[1].DataID
		end
		
		return retVal
	end
	
	function assoc checkDocumentType(object prgCtx, Integer DocumentType)
		assoc retVal = Assoc{ "ok" : true, "errMsg" : Undefined }
		String query = Str.Format("select * from KPO_FIN_TRDocTypes t where t.Attr_RecordID = %1", DocumentType)
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !res.ok )
			retVal.ok = false
			retVal.errMsg = str.format( "checkDocumentType: %1", res.errMsg )
			return retVal
		end
		if( length( res.data ) == 0 )
			retVal.ok = false
			retVal.errMsg = str.format("checkDocumentType: Document type '%1' was not found in the dictionary", DocumentType)
			return retVal
		end
		return res
	end
	
	function String getBTPInputValuesStr(Dynamic envelope, List attrsMapping)
		String retVal = ""
		Assoc attrMap
		for attrMap in attrsMapping	
			if IsFeature(envelope, attrMap.Name)
				retVal += attrMap.Name + ": " + envelope.(attrMap.Name) + ", "
			end
		end
		if Length(retVal) > 2
			retVal = retVal[:-3]
		end
		return retVal 
	end
	
	function Assoc fillAttrData(object prgCtx, dynamic AttrData, Dynamic envelope, List attrsMapping)
		assoc retVal = Assoc{ "ok" : false, "errMsg":Undefined}
		if IsUndefined(.fSettings)
			.fSettings = $KPOFIN.Utils.getSettings( prgCtx )
		end
		Assoc settings = .fSettings
		Assoc attrMap
		String attrName
		Assoc res
		Assoc attrsDef = $sscommon.Utils.GetAttrDefAndValues(AttrData, settings.financeInvoicesCategoryID)
		for attrMap in attrsMapping	
			if IsFeature(envelope, attrMap.Name)
				attrName = attrMap.name + "AttributeID"
				if !isFeature(settings, attrName)
					retVal.errMsg = Str.Format("Incorrect settings for '%1' attribute", attrMap.name)
					return retVal
				end
				switch attrMap.type 
					case 'text'
						$SSCOMMON.Utils.SetAttrValue( AttrData, settings.financeInvoicesCategoryID, settings.(attrName), envelope.(attrMap.name) )
					end
					case 'popup'
						if envelope.(attrMap.name) in attrMap.validValues
							$SSCOMMON.Utils.SetAttrValue( AttrData, settings.financeInvoicesCategoryID, settings.(attrName), envelope.(attrMap.name) )
						else
							retVal.errMsg = Str.Format("The value of the '%1' attribute is not included in the list of valid values", attrMap.name)
							return retVal
						end
					end
					case 'date'
						Date dateVal = Date.StringToDate(envelope.(attrMap.name), attrMap.dateFormat)
						if IsUndefined(dateVal)
							retVal.errMsg = Str.Format("Incorrect date in '%1' attribute", attrMap.name)
							return retVal
						end
						$SSCOMMON.Utils.SetAttrValue( AttrData, settings.financeInvoicesCategoryID, settings.(attrName), dateVal )
					end
					case 'dictionary'
						String tableName = attrsDef.(settings.(attrName)).DictionaryTableName
						String primaryKey = attrsDef.(settings.(attrName)).CurrentPrimaryKey
						res = $kpofin.Utils.getRecordIDByColumnValue(prgCtx, tableName, attrMap.column, envelope.(attrMap.name), primaryKey)
						if !res.ok
							retVal.errMsg = Str.Format("Error in dictionary for '%1' attribute: %2", attrMap.name, res.errMsg)
							return retVal
						end
						if length(res.data) == 0
							retVal.errMsg = Str.Format("Not found record in dictionary for '%1' attribute", attrMap.name)
							return retVal
						end
						if length(res.data) > 1
							retVal.errMsg = Str.Format("Found more than one record in the dictionary for '%1' attribute, value: %2", attrMap.name, envelope.(attrMap.name))
							return retVal
						end
						Integer newVal = res.data[1].(primaryKey)
						$SSCOMMON.Utils.SetAttrValue( AttrData, settings.financeInvoicesCategoryID, settings.(attrName), newVal )
					end
					case 'user'
						res = $kpofin.Utils.getUserIDbyName( prgCtx, envelope.(attrMap.name) )
						if !res.ok
							retVal.errMsg = Str.Format("Can't get user for '%1' attribute and value '%2': %3", attrMap.name, envelope.(attrMap.name), res.errMsg)
							return retVal
						end
						if length(res.data) == 0
							retVal.errMsg = Str.Format("Not found active user for '%1' attribute and value '%2'", attrMap.name, envelope.(attrMap.name))
							return retVal
						end
						Integer userID = res.data[1].ID 
						if attrsDef.(settings.(attrName)).Type == 614 //UserOfGroup
							if !($kpofin.Utils.checkUserInGroup(prgctx, userID, attrsDef.(settings.(attrName)).SelectGroup))
								retVal.errMsg = Str.Format("The user '%1' is not allowed to fill in the '%2' attribute", envelope.(attrMap.name), attrMap.name )
								return retVal
							end
						end
												
						$SSCOMMON.Utils.SetAttrValue( AttrData, settings.financeInvoicesCategoryID, settings.(attrName), userID )
					end
				end
			end
		end
		retVal.ok = true
		return retVal
	end
end
