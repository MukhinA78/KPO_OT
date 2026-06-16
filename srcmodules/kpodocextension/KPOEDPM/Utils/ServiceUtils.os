package KPOEDPM::Utils

public Object ServiceUtils inherits KPOEDPM::KPOEDPMRoot
	
	function Assoc getKIniSettings( Object prgCtx, String IniSection, String IniKeyword )
		
		Assoc		rtnVal = Assoc{ "ok": true, "errMsg": "", "data": undefined }
		Dynamic		kiniRes
		
		kiniRes = CAPI.IniGet( prgCtx.fDbConnect.fLogin, IniSection, IniKeyword )
		
		if isNotError( kiniRes )
			
			if isUndefined( kiniRes )
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format( "Empty settings for IniSection '%1', IniKeyword '%2'", IniSection, IniKeyword )
			else
				rtnVal.data = kiniRes
			end
			
		else
			rtnVal.ok = false
			rtnVal.errMsg = Str.Format( "Error getting settings for IniSection '%1', IniKeyword '%2': '%3'", IniSection, IniKeyword, Error.ErrorToString( kiniRes ) )
		end
		
		return rtnVal
	end
	
	function Assoc getFolderStructureByID( Object prgCtx, Integer folderID )
		
		Assoc		rtnVal = Assoc{ "ok": true, "errMsg": "", "data": undefined }
		Dynamic		dbRes
		String		strSQL
		String		logFileName = "edpm_dpg_api.log"
		
		.LOG( Str.Format( "call function getFolderStructureByID(%1)", Str.String(folderID) ), logFileName )
		
		strSQL = "DECLARE @ParentID BIGINT = %1; DECLARE @CatID    BIGINT; DECLARE @AttrID   BIGINT; " + \
				"SELECT @CatID  = c.CatID, @AttrID = CAST(RIGHT(c.RegionName, CHARINDEX('_', REVERSE(c.RegionName)) - 1) AS BIGINT) FROM dbo.CatRegionMap c " + \
				"WHERE c.CatName = 'Contractor Folder' AND c.AttrName = 'Status'; " + \
				";WITH LatestVersion AS (SELECT ID, DefID, MAX(VerNum) AS MaxVerNum FROM dbo.LLAttrData WHERE DefID = @CatID GROUP BY ID, DefID) " + \
				"SELECT D.DataID as Id, D.ParentID as ParentId, D.Name as Name, 1 as IsContainer, D.ModifyDate as Modified, 0 as NodeType, NULL as MimeType " + \
				", D.ChildCount as Size, CASE WHEN l.ValStr IS NOT NULL THEN 1 ELSE 0 END AS IsPackage, l.ValStr AS Status " + \
				"FROM dbo.DTree D " + \
				"LEFT JOIN LatestVersion lv ON lv.ID = D.DataID " + \
				"LEFT JOIN dbo.LLAttrData l ON l.ID = D.DataID AND l.DefID  = @CatID AND l.AttrID = @AttrID AND l.VerNum = lv.MaxVerNum " + \
				"WHERE D.ParentID = @ParentID  AND D.SubType  = 0;"
		
		strSQL = Str.Format( strSQL, Str.String(folderID) )
		dbRes = CAPI.Exec( prgCtx.fDbConnect.fConnection, strSQL )
		
		if IsError( dbRes )
			.LOG( Str.Format( "Error getting subfolders for folder ID %1: %2", Str.String(folderID), Error.ErrorToString(dbRes) ), logFileName )
			return Assoc{ "ok": false, "errMsg": Error.ErrorToString(dbRes), "data": undefined }
		else
			rtnVal.data = dbRes
		end
		
		.LOG( Str.Format( "finish function getFolderStructureByID(%1), data: %2", Str.String(folderID), Str.ValueToString(rtnVal) ), logFileName )
		return rtnVal
	end
	
	function Assoc getSettingsByUserLogin( Object prgCtx, String userLogin )
		
		Assoc		rtnVal = Assoc{ "ok": true, "errMsg": "", "data": undefined }
		Dynamic		res, dbRes
		Assoc		data = Assoc.CreateAssoc()
		Assoc		props, dictionaryRes
		Record		rec
		String		strSQL
		String		logFileName = "edpm_dpg_api.log"
		//constants
		String		IniSection = 'KPOEDPM',
					IniKeywordUsers = 'ContractUsersSettings',
					IniKeywordFolders = 'ContractFoldersSettings'
		
		.LOG( Str.Format( "call function getSettingsByUserLogin(%1)", userLogin ), logFileName )
		
		//get Contractor for Login
		res = .getKIniSettings( prgCtx, IniSection, IniKeywordUsers )
		if !(res.ok)
			.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): %2", userLogin, res.errMsg ), logFileName )
			return res
		end
		
		if isFeature( res.data, "mapRows" ) && isDefined( res.data.mapRows ) && ( Type(res.data.mapRows) == ListType )
			
			props = .getListValue( res.data.mapRows, 'login', Str.lower(userLogin) )
			
			if props.ok
				data.Contractor = Assoc.CreateAssoc()
				
				if isFeature( props.data, "contractorID") && isDefined( props.data.contractorID )
					data.Contractor.Id = props.data.contractorID
					dictionaryRes = .getDictionaryRecordValue( prgCtx, "KPO_EDPM_SupplierNames", "Attr_RecordID", Str.SQLString( props.data.contractorID ), "Attr_Description" )
					
					if !( dictionaryRes.ok )
						.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): Invalid data - %2", userLogin, Str.ValueToString( dictionaryRes ) ), logFileName )
						return Assoc{ "ok": false, "errMsg": Str.Format( "Can't get settings for user %1", userLogin ), "data": undefined }
					end
					
					data.Contractor.Name = dictionaryRes.value
					
				else
					.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): Invalid data - %2", userLogin, Str.ValueToString( props ) ), logFileName )
					return Assoc{ "ok": false, "errMsg": Str.Format( "Can't get settings for user %1", userLogin ), "data": undefined }
				end
			else
				.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): %2", userLogin, props.errMsg ), logFileName )
				return Assoc{ "ok": false, "errMsg": Str.Format( "Can't get settings for user %1", userLogin ), "data": undefined }
			end
		else
			.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): Incorrect data into ECM Settings (KPOEDPM/ContractUsersSettings)", userLogin ), logFileName )
			return Assoc{ "ok": false, "errMsg": "Incorrect data into ECM Settings (KPOEDPM/ContractUsersSettings)", "data": undefined }
		end
		
		//get Folders for Contractor
		res = .getKIniSettings( prgCtx, IniSection, IniKeywordFolders )
		if !(res.ok)
			.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): %2", userLogin, res.errMsg ), logFileName )
			return res
		end
		
		if isFeature( res.data, "mapRows" ) && isDefined( res.data.mapRows ) && ( Type(res.data.mapRows) == ListType )
			
			props = .getListValue( res.data.mapRows, 'contractorID', data.Contractor.Id )
			
			if props.ok
				
				if isFeature( props.data, "ongoingFolderID") && isDefined(props.data.ongoingFolderID)
					
					data.ContractorIncomingFolderId = props.data.ongoingFolderID
					
				else
					.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): Invalid data - %2", userLogin, Str.ValueToString( props ) ), logFileName )
					return Assoc{ "ok": false, "errMsg": Str.Format( "Can't get settings for user %1", userLogin ), "data": undefined }
				end
				
				if isFeature( props.data, "outgoingFolderID") && isDefined(props.data.outgoingFolderID)
					
					data.ContractorOutgoingFolderId = props.data.outgoingFolderID
					
				else
					.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): Invalid data - %2", userLogin, Str.ValueToString( props ) ), logFileName )
					return Assoc{ "ok": false, "errMsg": Str.Format( "Can't get settings for user %1", userLogin ), "data": undefined }
				end
				
			else
				.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): %2", userLogin, props.errMsg ), logFileName )
				return Assoc{ "ok": false, "errMsg": Str.Format( "Can't get settings for user %1", userLogin ), "data": undefined }
			end
		else
			.LOG( Str.Format( "Error function getSettingsByUserLogin(%1): Incorrect data into ECM Settings (KPOEDPM/ContractFoldersSettings)", userLogin ), logFileName )
			return Assoc{ "ok": false, "errMsg": "Incorrect data into ECM Settings (KPOEDPM/ContractFoldersSettings)", "data": undefined }	
		end
		
		//get Contracts for Contractor
		data.Contracts = RecArray.Create( { "Id", "ContractNumber", "Closed", "Projects" } )
		
		strSQL = "select * from KPO_EDPM_PurchaseOrders where Attr_Description = %1"
		strSQL = Str.Format( strSQL, data.Contractor.Id )
		dbRes = CAPI.Exec( prgCtx.fDbConnect.fConnection, strSQL )
		
		if IsError( dbRes )
			.LOG( Str.Format( "Error getting conracts for contractor getSettingsByUserLogin(%1): %2", userLogin, Error.ErrorToString(dbRes) ), logFileName )
		else
			for rec in dbRes
				RecArray.AddRecord( data.Contracts, { rec.Attr_RecordID, rec.Attr_Code, ( isUndefined( rec.Attr_Closed )|| ( Str.ValueToString(rec.Attr_Closed) != '1' ) )? 0 : 1, undefined } )
			end
		end
		
		//get Projects for Contracts
		strSQL = " select P.Attr_RecordID as Id, P.Attr_Description as Name, P.Attr_DescriptionRU as NameRus, case when P.Attr_Closed=1 then 1 else 0 end as Closed " + \
				" from KPO_EDPM_ProjectNames P inner join KPO_EDPM_PO_Project POD on POD.Attr_Description=P.Attr_RecordID inner join KPO_EDPM_PurchaseOrders PO on PO.Attr_Code=POD.Attr_Dependency " + \
				" where PO.Attr_RecordID=:A1 "
		
		for rec in data.Contracts
			//rec.Projects = RecArray.Create( { "Id", "Name", "NameRus", "Closed" } )
			dbRes = CAPI.Exec( prgCtx.fDbConnect.fConnection, strSQL, Str.SQLString( rec.Id ) )
			if IsError( dbRes )
				.LOG( Str.Format( "Error getting projects for contract getSettingsByUserLogin(%1): %2", userLogin, Error.ErrorToString(dbRes) ), logFileName )
				rec.Projects = RecArray.Create( { "Id", "Name", "NameRus", "Closed" } )
			else
				rec.Projects = RecArray.Copy( dbRes )
			end
		end
		
		rtnVal.data = data
		.LOG( Str.Format( "finish function getSettingsByUserLogin(%1), data: %2", userLogin, Str.ValueToString(rtnVal) ), logFileName )
		return rtnVal
		
	end
	
	function Assoc getDictionaryRecordValue( Object prgCtx, String dictionaryTable, String sourceAttr, String sourceValue, String targetAttr )
		
		Assoc		rtnVal = Assoc{ "ok": false, "errMsg": Str.Format( "Can't get dictionary '%1' attribute '%2' value with '%3'='%4'", dictionaryTable, targetAttr, sourceAttr, sourceValue ), "value": undefined }
		String		sqlStr = "Select %1 from %2 where %3 = '%4'"
		Dynamic		dbRes
		
		sqlStr = Str.Format( sqlStr, targetAttr, dictionaryTable, sourceAttr, sourceValue )
		dbRes = CAPI.Exec( prgCtx.fDbConnect.fConnection, sqlStr )
		
		if IsNotError( dbRes ) && ( Length(dbRes) > 0 )
			rtnVal = Assoc{ "ok": true, "errMsg": "", "value": dbRes[1].(targetAttr) }
		end
		
		return rtnVal
		
	end
	
	function Assoc getListValue( List sourceList, String fieldName, Dynamic fieldValue )
		//searching in List of Assocs
		Assoc		rtnVal = Assoc{ "ok": false, "errMsg": Str.Format( "Can't find element with '%1'='%2'", fieldName, Str.ValueToString(fieldValue) ), "data": undefined }
		Dynamic		val
		
		for val in sourceList
			if !( Type(val) == Assoc.AssocType )
				rtnVal = Assoc{ "ok": false, "errMsg": "Element of List is not Assoc Type", "data": undefined }
				return rtnVal
			end
			
			if !( isFeature(val, fieldName ) )
				continue
			end
			
			if !( Type( val.(fieldName) ) == Type( fieldValue ) )
				continue
			end
			
			if Str.Lower( Str.Trim( Str.ValueToString(val.(fieldName)) ) ) == Str.Lower( Str.Trim( Str.ValueToString(fieldValue) ) )
				rtnVal = Assoc{ "ok": true, "errMsg": "", "data": val }
				break
			end
			
		end
		
		return rtnVal
	end
	
	function void _testTest()
		
		Assoc		res
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		String		login = 'tatare'
		Dynamic		resp
		
		res = .getSettingsByUserLogin( prgCtx, login )
		
		resp = Web.ToJSON( res )
					
		echo( Str.String(res) )
		
	end
	
	function void _testFolderStructure()
		
		Assoc		res
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Integer		folderID = 9747362
		Dynamic		resp
		
		res = .getFolderStructureByID( prgCtx, folderID )
		
		resp = Web.ToJSON( res )
					
		echo( Str.String(res) )
		
	end
	

end
