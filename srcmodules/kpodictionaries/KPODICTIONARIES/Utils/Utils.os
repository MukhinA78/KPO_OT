package KPODICTIONARIES::Utils

public object Utils inherits KPODICTIONARIES::Root
	
	function Assoc CreateNode(object prgCtx, Dynamic parentNode, String nodeName, Assoc fileInfo)
		
		if (isUndefined(nodeName) || nodeName == '')
			nodeName = str.string(Math.Random(10000)) + "_" + str.string(Math.Random(10000))+ "_" + str.string(Math.Random(10000))+ "_" + str.string(Math.Random(10000))
		end
		Assoc retVal = Assoc{"ok":false, "errMsg":Undefined}
		Dynamic res
		
		if Type(parentNode) == IntegerType
			parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentNode)
		end
		DAPINODE inheritNode = parentNode
		Assoc createInfo
		
		DAPINODE newNode
		Object WebNode = $WebNode.WebNodes.GetItem(144)
		Object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc(parentNode, nodeName, allocInfo, undefined)
		
		if (res.ok)
			
			newNode = res.node
			inheritNode = res.inheritNode
		else
			
			retVal.errMsg = [KPOFIN_ERRORS.CannotAllocateNode] + " " + Str.String(res.errMsg)
			return retVal
		end
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate(newNode, parentNode, createInfo, FALSE, undefined)
		if (!res.ok)
			
			retVal.errMsg = [KPOFIN_ERRORS.CannotCreateNode] + " " + Str.String(res.errMsg)
			return retVal
		end
		
		retVal.value = newNode
		
		//Add version
		Assoc versionInfo = Assoc.CreateAssoc()
		versionInfo.filename = fileInfo.file_filename
		//versionInfo.fileType = fileInfo.pFileType //determined automatically
		versionInfo.mimeType = fileInfo.file_content_type
		versionInfo.VersionFile = fileInfo.file
		versionInfo.platform = DAPI.PLATFORM_WINDOWS
		/*
		if (llNode.IsMajorMinorNode(prgCtx.DSession(), newNode))
			
			versionInfo.IsMajorVersion = TRUE
		end
		*/
		res = llNode.NodeAddVersion(newNode, versionInfo)
		if (!res.ok)
			DAPI.DeleteNode(newNode) 
			retVal.errMsg = [KPOFIN_ERRORS.CannotCreateVersion] + " " + Str.String(res.errMsg)
			return retVal
		end
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc getUserSession(Object prgCtx, String userAcc)
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined, "data":Undefined}
		
		String validUserAcc = .checkUser(prgCtx, userAcc)
		
		if IsUndefined(validUserAcc)
			
			retVal.ok = false
			retVal.errMsg = Str.Format("Cannot find active user '%1' account", userAcc)
			return retVal
		end
		
		assoc resPrgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx(validUserAcc)
		if (resPrgCtx.ok)
			
			//get user session
			retVal.data = resPrgCtx.pSession
		else
			
			retVal.ok = false
			retVal.errMsg = Str.Format("Cannot allocate user '%1' session", validUserAcc)
			return retVal
		end
		
		return retVal
	end
	
	function String checkUser(Object prgCtx, String userName)
		
		String stmt = Str.Format("select k.Name from KUAF k where UPPER(k.Name) = UPPER('%1') and k.Type = 0 and k.Deleted = 0", userName)
		Assoc result = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt, false)
		
		if result.ok && length(result.data) > 0
			
			return result.data[1].Name
		else
			
			return Undefined
		end
	end
	
	function Assoc getIntegrationSettings(Object prgCtx) 
		
		Dynamic res = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'KPODICTIONARIES', 'IntegrationSettings')
		if (res)
			return assoc{"ok":true, "data":res}
		end
		
		return assoc{"ok":false, "data":undefined}
	end
	
	public function Assoc ParseXMLFile(object prgCtx, String xmlFileName)
				
		Object data = .ReadXML(xmlFileName).data
		
		if IsUndefined(data) || isError(data)
			
			return assoc{"ok" : false ,"errMsg": "Error reading undefined data of xml file " + xmlFileName}
		end
		
		dynamic child, nameChild, attrChild, key
		assoc dictHeader = assoc{
			"id":data.fAttributes.id.value,
			"type":data.fAttributes.type.value,
			"table":data.fAttributes.table.value
		}
		for child in data.fChildren
			if (child.fName == "name")
				
				dictHeader.names = assoc{}
				for nameChild in child.fChildren
					
					dictHeader.names.(nameChild.fAttributes.code.value) = assoc{
						"name":nameChild.fAttributes.name.value,
						"description":nameChild.fAttributes.description.value
					}
				end
			end
			
			if (child.fName == "attributes")
				
				dictHeader.attributes = assoc{}
				for attrChild in child.fChildren
					
					dictHeader.attributes.(attrChild.fAttributes.name.value) = assoc{"names":assoc{}}
					for nameChild in attrChild.fChildren
						
						dictHeader.attributes.(attrChild.fAttributes.name.value).names.(nameChild.fAttributes.code.value) = assoc{
							"name":nameChild.fAttributes.name.value
						}
					end
					list attrsKeys = assoc.keys(attrChild.fAttributes)
					for key in attrsKeys
						
						dictHeader.attributes.(attrChild.fAttributes.name.value).(key)= \
							attrChild.fAttributes.(key).value
					end
				end
			end
		end
		
		return assoc{"ok" :true, "data" : dictHeader}
	end
	
	public function Assoc ReadXML(String fileName)
		
		SAXParser 	parser = SAXParser.New()
		
		Object sax = $Xml.Import.New()
		parser.SetCharactersHandler(sax, sax.Characters)
		parser.SetEndDocumentHandler(sax, sax.EndDocument)
		parser.SetEndElementHandler(sax, sax.EndElement)
		parser.SetIgnorableWhitespaceHandler(sax, sax.IgnorableWhitespace)
		parser.SetProcessingInstructionHandler(sax, sax.ProcessingInstruction)
		parser.SetResetDocumentHandler(sax, sax.ResetDocument)
		parser.SetStartDocumentHandler(sax, sax.StartDocument)
		parser.SetStartElementHandler(sax, sax.StartElement)
		
		// setup customizations
		parser.SetDoValidation(false)
		parser.SetDoNamespaces(false)
		parser.SetExitOnFirstFatalError(false)
		
		parser.Parse(fileName)
		Dynamic root = sax.fNodeStack.Top()
		
		return assoc{"ok":true, "data":root}
	end
	
	function assoc exportDictionaryToFile(Object prgCtx, Integer dictionaryID)
		
		boolean		isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			
			return .err("You dont have permissions for this operation.")
		end
		
		File	expFile
		string filePath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + "DictionatyExportFile_" + str.string(Date.TimeInteger(date.now())) + ".xml"
		
		expFile = file.Open(filePath, File.WriteMode)
		File.Write(expFile, "<?xml version=""1.0"" encoding=""utf-8""?>" + Str.EOL())
		
		string sqlStr = str.format("select * from PMEDocs_DictionariesList where ID=%1", dictionaryID)
		assoc res	= $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if (!res.ok || length(res.data) == 0)
			return .err(str.format("Error reading data from DB by DictionaryID = ", dictionaryID))
		end
		string dTableName = res.data[1].TableName
		File.Write(expFile, str.format("<%1 id=""%2"" type=""%3"" table=""%4"">",
			"dictionary",
			dictionaryID, 
			res.data[1].DictType, 
			dTableName) + Str.EOL())
			
		sqlStr = "SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH, IS_NULLABLE, COLUMN_DEFAULT " + \
			"FROM INFORMATION_SCHEMA.COLUMNS " + \
			"WHERE TABLE_NAME = '%1'"
		sqlStr = str.format(sqlStr, dTableName)
		res	= $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if (!res.ok || length(res.data) == 0)
			
			return .err(str.format("Error reading Columns Specifications by DictionaryID = ", dictionaryID))
		end
		assoc columnsSpec
		record rec
		for rec in res.data
			
			columnsSpec.(rec.COLUMN_NAME) = assoc{}
			columnsSpec.(rec.COLUMN_NAME).isNull = rec.IS_NULLABLE
			columnsSpec.(rec.COLUMN_NAME).defaultValue = (rec.COLUMN_DEFAULT)?(rec.COLUMN_DEFAULT):'NULL'
			if (rec.DATA_TYPE == 'nvarchar')
				columnsSpec.(rec.COLUMN_NAME).dataType = str.format("%1(%2)", rec.DATA_TYPE, rec.CHARACTER_MAXIMUM_LENGTH)
			elseif (rec.DATA_TYPE == 'numeric')
				columnsSpec.(rec.COLUMN_NAME).dataType = "numeric(10, 0)"
			else
				columnsSpec.(rec.COLUMN_NAME).dataType = rec.DATA_TYPE
			end
		end
		
		File.Write(expFile, str.format("<%1>", "name") + Str.EOL())
		sqlStr = str.format("select * from PMEDocs_DictNames where ID=%1", dictionaryID)
		res	= $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if (!res.ok || length(res.data) == 0)
			
			return .err(str.format("Error reading data from DB:[PMEDocs_DictNames] by DictionaryID = ", dictionaryID))
		end
		
		for rec in res.data
			
			File.Write(expFile, str.format("<%1 code=""%2"" name=""%3"" description=""%4"">", "lang", rec.languageCode, rec.DictName, rec.DictDescr) + Str.EOL())
			File.Write(expFile, str.format("</%1>", "lang") + Str.EOL())
		end
		File.Write(expFile, str.format("</%1>", "name") + Str.EOL())
		
		File.Write(expFile, str.format("<%1>", "attributes") + Str.EOL())
		sqlStr = str.format("select * from PMEDocs_DictionariesAttrs where DictId=%1", dictionaryID)
		res	= $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if (!res.ok || length(res.data) == 0)
			
			return .err(str.format("Error reading data from DB:[PMEDocs_DictionariesAttrs] by DictionaryID = ", dictionaryID))
		end
		
		for rec in res.data
			
			File.Write(expFile, str.format("<%1 name=""%2"" type=""%3"" displayOrder=""%4"" " +
				"required=""%5"" filtering=""%6"" showInTable=""%7"" showInChoice=""%8"" " + 
				"showInAttribute=""%9"" displayType=""%(10)"" divider=""%(11)"" ordering=""%(12)"" " +
				"pk=""%(13)"" refDict=""%(14)"" refSubType=""%(15)"" " + 
				"showInFacet=""%(16)"" sortOrder=""%(17)"" dateFormat=""%(18)"" rootRef=""%(19)"" " +
				"dbDataType=""%(20)"" defaultValue=""%(21)"" isNull=""%(22)"" >",
				"attribute", rec.InternalAttrName/*2*/, rec.InternalDataType/*3*/, rec.DisplayOrder/*4*/,
				rec.IsRequired/*5*/, rec.IsFiltering/*6*/, rec.IsShowInTable/*7*/, rec.IsShowInChoice/*8*/,
				rec.IsShowInAttribute/*9*/, \
				rec.AttrDisplayType/*10*/, \
				rec.AttrValuesDivider/*11*/, \
				rec.IsOrdering/*12*/,
				rec.IsAPrimaryKey/*13*/, \
				(rec.RefDictID) ? rec.RefDictID : "",/*14*/ \
				(rec.RefSubTypeID) ? rec.RefSubTypeID : ""/*15*/,
				rec.IsShowInFacet/*16*/, \
				rec.SortOrder/*17*/, \
				(rec.DateFormat) ? rec.DateFormat : ""/*18*/, \
				(rec.RootRef) ? rec.RootRef : ""/*19*/,
				columnsSpec.(rec.InternalAttrName).dataType/*20*/, \
				columnsSpec.(rec.InternalAttrName).defaultValue,/*21*/ \
				columnsSpec.(rec.InternalAttrName).isNull/*22*/
				) + Str.EOL())
			integer attrID = rec.ID
			sqlStr = str.format("select * from PMEDocs_AttrNames where ID=%1", attrID)
			assoc aRes	= $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
			if (!aRes.ok || length(aRes.data) == 0)
				
				return .err(str.format("Error reading data from DB:[PMEDocs_AttrNames] by DictionaryID = ", dictionaryID))
			end
			
			record aRec
			for aRec in aRes.data
				
				File.Write(expFile, str.format("<%1 code=""%2"" name=""%3"">", "lang", aRec.languageCode, aRec.AttrName) + Str.EOL())
				File.Write(expFile, str.format("</%1>", "lang") + Str.EOL())
			end
			
			File.Write(expFile, str.format("</%1>", "attribute") + Str.EOL())
		end
		File.Write(expFile, str.format("</%1>", "attributes") + Str.EOL())
		
		File.Write(expFile, str.format("</%1>", "dictionary") + Str.EOL())
		file.Close(expFile)
		
		return .ok(assoc{"filePath":filePath, "newFileName": str.format("Dictionary_%1_%2.xml", dictionaryID, dTableName)})
	end
	
	function assoc SaveCascadeFilters(Object prgCtx, String jsonStrData)
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			return .err("You dont have permissions for this operation.")
		end
		
		Dynamic	filtersData =	Web.FromJSON(jsonStrData)
		if (!IsDefined(filtersData) || type(filtersData) != Assoc.AssocType)
			
			return .err("Data for save is incorrect.")
		end
		
		recArray dataArray = recarray.create({'SecondaryDictID', 'SecondaryAttributeID', 'Condition', 'PrimaryDictID', 'PrimaryAttributeID', 'AndOr', 'Order'})
		integer i, secondaryDictID = (type(filtersData.SecondaryDictID) == StringType) ? str.stringToInteger(filtersData.SecondaryDictID) : filtersData.SecondaryDictID,
				primaryDictID = (type(filtersData.PrimaryDictID) == StringType) ? str.stringToInteger(filtersData.PrimaryDictID) : filtersData.PrimaryDictID
		dynamic c
		if (length(filtersData.conditions) > 0)
			
			for (i = 1; i <= length(filtersData.conditions); i+=1)
				
				c = filtersData.conditions[i]
				if (!isDefined(secondaryDictID) \
					|| !isDefined(c.SecondaryAttributeID) \
					|| !isDefined(c.Condition) \
					|| !isDefined(primaryDictID) \
					|| !isDefined(c.PrimaryAttributeID) \
				)
					return .err("Data for save is incorrect, step 2.")
				end
				recarray.addRecord(dataArray, {secondaryDictID, c.SecondaryAttributeID, c.Condition, primaryDictID, c.PrimaryAttributeID, c.AndOr, c.Order})
			end
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction(con)
		
		string sqlDel = str.format("delete from [KPO_DictsFilters] where [SecondaryDictID]=%1 and [PrimaryDictID]=%2", secondaryDictID, primaryDictID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlDel, true)
		if (!res.ok)
			
			return .err(res.errMsg + " SQL: " + sqlDel)
		end
		string sqlIns = "insert into [KPO_DictsFilters] ( [SecondaryDictID], [SecondaryAttributeID], [Condition], [PrimaryDictID], [PrimaryAttributeID], [AndOr], [Order] ) values ( :A1, :A2, :A3, :A4, :A5, :A6, :A7 )"
		res = $SSCOMMON.Utils.execSQLN(prgCtx, this, sqlIns, dataArray, true)
		if (!res.ok)
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err(res.errMsg + " SQL: " + sqlIns)
		end
		CAPI.EndTransaction(con, CAPI.COMMIT)
		return .ok()
	end
	
	function assoc SaveCascadeStructure(Object prgCtx, Integer dictionaryID, String jsonStrData)
		
		boolean		isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			return .err("You dont have permissions for this operation.")
		end
		Dynamic		dictsData =	Web.FromJSON(jsonStrData)
		if (!IsDefined(dictsData) || type(dictsData) != ListType)
			return .err("Data for save is incorrect.")
		end
		
		recArray dataArray = recarray.create({'SecondaryDictID', 'PrimaryDictID', 'AndOr', 'Order'})
		integer i, secondaryDictID
		dynamic d
		if (length(dictsData) > 0)
			for (i = 1; i <= length(dictsData); i+=1)
				
				d = dictsData[i]
				if (!IsDefined(d.secondaryDictID) \
					|| !IsDefined(d.primaryDictID) \
				)
					return .err("Data for save is incorrect, step 2.")
				end
				
				secondaryDictID = d.secondaryDictID
				recarray.addRecord(dataArray, {d.secondaryDictID, d.primaryDictID, d.AndOr, d.Order})
			end
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction(con)
		
		string sqlDel = str.format(
			"delete from [KPO_MainDictsForFilters] where [SecondaryDictID]=%1",
				(secondaryDictID) ? secondaryDictID : dictionaryID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlDel, true)
		if (!res.ok)
			
			return .err(res.errMsg + " SQL: " + sqlDel)
		end
		if (length(dictsData) > 0)
			
			string sqlIns = "insert into [KPO_MainDictsForFilters] ( [SecondaryDictID], [PrimaryDictID], [AndOr], [Order] ) values ( :A1, :A2, :A3, :A4 )"
			res = $SSCOMMON.Utils.execSQLN(prgCtx, this, sqlIns, dataArray, true)
			if (!res.ok)
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err(res.errMsg + " SQL: " + sqlIns)
			end
		end
		
		CAPI.EndTransaction(con, CAPI.COMMIT)
		return .ok()
	end
	
	function assoc GetDictionaryAttrs(Object prgCtx, Integer dictionaryID)
		
		String actualLocale = "_en_US"
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		String	sqlGetDictionaryAttrsTmpl = "select dnam.AttrName as AttrName_%2, datr.InternalDataType as AttrType, datr.*, datr.ID AttributeID from PMEDocs_DictionariesAttrs as datr left join PMEDocs_AttrNames as dnam on datr.ID = dnam.ID where datr.DictId = %1 and dnam.languageCode = N'%2'",\
				sqlGetDictionaryAttrs = Str.Format(sqlGetDictionaryAttrsTmpl, dictionaryID, actualLocale)
		
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDictionaryAttrs)
	end
	
	function assoc GetCascadeFilters(Object prgCtx, Integer primaryDictionaryID, Integer secondaryDictionaryID)
		
		string sqlStm = str.format("select f.ID, f.SecondaryDictID, n2.DictName SecondaryDictName, f.SecondaryAttributeID, f.Condition, f.PrimaryDictID, n.DictName PrimariDictName, f.PrimaryAttributeID, f.AndOr, f.[Order] from [KPO_DictsFilters] f " + \
			"inner join PMEDocs_DictNames n on n.ID = f.[PrimaryDictID] and n.languageCode = '_en_US' " + \
			"inner join PMEDocs_DictNames n2 on n2.ID = f.[SecondaryDictID] and n2.languageCode = '_en_US' " + \
			"where f.[SecondaryDictID] = %1 and f.[PrimaryDictID] = %2 order by f.[Order] asc", secondaryDictionaryID, primaryDictionaryID)
		
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, true)
		if (!res.ok)
			
			return res
		end
		
		return Assoc{"ok":true, "GridData":res.data}
	end
	
	function assoc GetMainDictionaries(Object prgCtx, Integer dictID)
		
		string sqlStm = str.format(
			"select d.[SecondaryDictID], d.[PrimaryDictID] ID, n.DictName, d.[AndOr], d.[Order] from [KPO_MainDictsForFilters] d " +
			"left join PMEDocs_DictNames n on n.ID = d.[PrimaryDictID] and n.languageCode = '_en_US' " +
			"where [SecondaryDictID] = %1 order by [Order] asc", dictID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, true)
		if (!res.ok)
			
			return res
		end
		
		return Assoc{"ok":true, "GridData": res.data}
	end
	
	function assoc DeleteDictionary(Object prgCtx, Integer dictID, String tableName)
		
		boolean		isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			
			return .err("You dont have permissions for this operation.")
		end
		Dynamic		dbResults
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction(con)
		
		String	sqlDeleteDictlListTmpl	= "delete from PMEDocs_DictionariesList where ID = %1",\
				sqlDeleteDictlList = Str.Format(sqlDeleteDictlListTmpl, dictID),\
				\
				sqlDeleteAttrsTmpl	= "delete from PMEDocs_DictionariesAttrs where DictId = %1",\
				sqlDeleteAttrs = Str.Format(sqlDeleteAttrsTmpl, dictID),\
				\
				sqlDeleteAttrsNamesTmpl	= "delete FROM PMEDocs_AttrNames where ID IN ( select ID from PMEDocs_DictionariesAttrs where DictId = %1 )",\
				sqlDeleteAttrsNames = Str.Format(sqlDeleteAttrsNamesTmpl, dictID),\
				\
				sqlDeleteDictNamesTmpl	= "delete from PMEDocs_DictNames where ID = %1",\
				sqlDeleteDictNames = Str.Format(sqlDeleteDictNamesTmpl, dictID),\
				\
				sqlCheckDependsDictionaryTmpl = "select * from [PMEDocs_DictionariesAttrs] where [refDictId] = %1",\
				sqlCheckDependsDictionary = Str.Format(sqlCheckDependsDictionaryTmpl, dictID)
		
		String sqlDropTableValues
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlCheckDependsDictionary)
		if (!dbResults.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorCheckedDeleteLinkedDictXLATEMsg])
		end
		
		if (Length(dbResults.data) > 0)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorCanNDeleteLinkedDictXLATEMsg])
		end
		
		sqlDropTableValues	=	"IF EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('%1') AND type = 'U') " + \
								"BEGIN " + \
								"	EXEC(' " + \		
								"		DROP TABLE [%1] " + \
								"	') " + \
								"END "
		sqlDropTableValues	= str.format("drop table %1", tableName)
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlDeleteAttrsNames)
		if (!dbResults.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorCanTDelAtrNXLATEMsg])
		end
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlDeleteDictNames)
		if (!dbResults.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorCanTDelDictNXLATEMsg])
		end
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlDeleteAttrs)
		if (!dbResults.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorCanTDelDictAttrsNXLATEMsg])
		end
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlDeleteDictlList)
		if (!dbResults.ok)
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorCanTDelDictLXLATEMsg])
		end
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlDropTableValues)
		if (!dbResults.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorCanTDelDictTabLXLATEMsg])
		end
		
		CAPI.EndTransaction(con, CAPI.COMMIT)
		return .ok()
	end
	
	function assoc SaveDictionaryStructure(Object prgCtx, String dictJsonData)
		
		boolean		isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			return .err("You dont have permissions for this operation.")
		end
		
		Dynamic		item, item1, DictData =	Web.FromJSON(dictJsonData)
		Assoc		dbResults, installed
		Boolean		pkKeyFinding = FALSE
		String		PKName, DictTableName = Web.DecodeForURL(DictData[1].DictTableName)
		
		Integer		DictyonaryType = (Type(DictData[1].DictType) == StringType) ? Str.StringToValue(DictData[1].DictType) : DictData[1].DictType, \
					DictDisplayNameID = undefined, DictionaryID = undefined
		
		if (DictyonaryType == undefined)
			DictyonaryType = 0
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction(con)
		
		String	CreatedStr = "",\
				SqlInsertDictionariesNamesTmpl = "INSERT INTO PMEDocs_DictNames ( ID, DictName, DictDescr, languageCode ) VALUES( %1, N'%2', N'%3', N'%4' )",\
				SqlInsertDictionariesNames = "", \
				SqlInsertDictionariesAttrsTmpl = "INSERT INTO PMEDocs_DictionariesAttrs ( " + \
													"DictId, InternalAttrName, InternalDataType, DisplayOrder, " + \
													"IsRequired, IsFiltering, IsShowInTable, IsShowInChoice, " + \
													"IsShowInAttribute, AttrDisplayType, AttrValuesDivider, " +\
													"IsOrdering, IsAPrimaryKey, " + \
													"refDictId, refSubtypeId, RootRef " + \
													",IsShowInFacet, SortOrder, DateFormat ) " + \
													" VALUES( " + \
													"%1, N'%2', N'%3', %4,%(12) ,%5, %6, %7, %8, " + \
													"%(11), N%(14), %9, " + \
													"%(19), %(18), %(17), %(10), " + \
													"%(16), %(15), N'%(13)' )",\
				SqlInsertDictionariesAttrs = "",\
				SqlReadInsertedAttrTmpl = "SELECT ID FROM PMEDocs_DictionariesAttrs WHERE DictId = %1 AND InternalAttrName = N'%2'",\
				SqlReadInsertedAttr = "", \
				SqlInsertAttrsNamesTmpl = "INSERT INTO PMEDocs_AttrNames ( ID, AttrName, languageCode) VALUES ( %1, N'%2', N'%3')", \
				SqlInsertAttrsNames = "", \
				sqlCreateDictionaryTableTmpl = "CREATE TABLE [" + DictTableName + "] %1", \
				sqlCreateDictionaryTable = "",\
				SqlInsertDictionariesListTmpl = "INSERT INTO PMEDocs_DictionariesList ( TableName, DictType ) VALUES( N'%1', %2 )",\
				SqlInsertDictionariesList = Str.Format(SqlInsertDictionariesListTmpl, DictTableName, DictyonaryType), \
				SqlGetDisplayNameID = "select ID from PMEDocs_DictionariesList where TableName = N'" + DictTableName + "'"
				
		List	locales
		
		// Obtain a list of all the currently installed languages
		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		for item in installed.installedLanguages
			
			locales = List.SetAdd(locales, item.langCode)
		end
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlInsertDictionariesList)
		if (!dbResults.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorCreateDictXLATEMsg])
		end
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlGetDisplayNameID)
		if!(dbResults.ok && Length(dbResults.data) > 0)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorDictDisplayNameIDXLATEMsg])
		end
		
		DictDisplayNameID = dbResults.data[1].ID
		DictionaryID = dbResults.data[1].ID
		
		for item in locales
			
			SqlInsertDictionariesNames = Str.Format(	SqlInsertDictionariesNamesTmpl, DictDisplayNameID, \
														Web.DecodeForURL(DictData[1].("DictName"+ item)), \
														Web.DecodeForURL(DictData[1].("DictDescription" + item)), item)
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlInsertDictionariesNames)
			if (!dbResults.ok)
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err([KPODICTIONARIES.ErrorInsertDictionaryNamesXLATEMsg])
			end
		end
		
		integer ii = 1
		CreatedStr = "( "
		for item in DictData[1].AttrsData
			if (ii > 1)
				CreatedStr += ","
			end
			switch item.AttrType
				
				case 'String'
					CreatedStr += "[" + item.InternalAttrName + "] [nvarchar](256) NULL"
				end
				
				case 'Integer'
					if (!item.IsAPrimaryKey)
						
						CreatedStr += "[" + item.InternalAttrName + "] [int] NULL"
					else
						
						pkKeyFinding = true
						CreatedStr += "[" + item.InternalAttrName + "] [numeric](10, 0) IDENTITY(1,1) NOT NULL"
						PKName = item.InternalAttrName
					end
				end
				
				case 'LongString'
					
					CreatedStr += "[" + item.InternalAttrName + "] [nvarchar](1028) NULL"
				end
				
				case 'ObjectRef'
					CreatedStr += "[" + item.InternalAttrName + "] [int] NULL"
					CreatedStr += ","
					CreatedStr += "[" + item.InternalAttrName + "_DisplayAttrValue" + "] [nvarchar](256)"
				end
				
				case 'UserAndGroups'
					CreatedStr += "[" + item.InternalAttrName + "] [int] NULL"
					CreatedStr += ","
					CreatedStr += "[" + item.InternalAttrName + "_DisplayAttrValue" + "] [nvarchar](256)"
				end
				
				case 'DictRef'
					CreatedStr += "[" + item.InternalAttrName + "] [int] NULL"
					CreatedStr += ","
					CreatedStr += "[" + item.InternalAttrName + "_DisplayAttrValue" + "] [nvarchar](256)"
				end
				
				case 'Date'
					CreatedStr += "[" + item.InternalAttrName + "] [datetime] NULL"
				end
			end
			
			integer DisplayNameID = -1
			if (item.DisplayOrder)
				
				item.DisplayOrder = 1
			else
				
				item.DisplayOrder = 0
			end
			
			if (item.IsFiltering)
				
				item.IsFiltering = 1
			else
				
				item.IsFiltering = 0
			end
			
			if (item.IsShowInTable)
				
				item.IsShowInTable = 1
			else
				
				item.IsShowInTable = 0
			end
			if (item.IsShowInChoice)
				
				item.IsShowInChoice = 1
			else
				item.IsShowInChoice = 0
			end
			
			if (item.IsShowInAttribute)
				
				item.IsShowInAttribute = 1
			else
				
				item.IsShowInAttribute = 0
			end
			
			if (item.IsOrdering)
				
				item.IsOrdering = 1
			else
				
				item.IsOrdering = 0
			end
			
			if (item.IsAPrimaryKey)
				
				item.IsAPrimaryKey = 1
			else
				item.IsAPrimaryKey = 0
			end
			
			if (item.IsRequired)
				
				item.IsRequired = 1
			else
				
				item.IsRequired = 0
			end
			
			if (item.refRootObj && Type(item.refRootObj) == StringType)
				
				item.refRootObj = Str.StringToInteger(item.refRootObj)
			end
			
			SqlInsertDictionariesAttrs = Str.Format(SqlInsertDictionariesAttrsTmpl,
				DictionaryID,															//1
				item.InternalAttrName,													//2
				item.AttrType,															//3
				item.DisplayOrder,														//4
				item.IsFiltering,														//5
				item.IsShowInTable,														//6
				item.IsShowInChoice,													//7
				item.IsShowInAttribute,													//8
				item.IsOrdering,														//9
				(item.refRootObj && item.refRootObj > 0) ? item.refRootObj : "null",	//10
				Str.ValueToString(item.AttrDisplayType),								//11
				Str.ValueToString(item.IsRequired),										//12
				(item.DateFormat)? item.DateFormat : "",								//13
				Str.ValueToString(Web.DecodeForURL(item.AttrValuesDivider)),			//14
				(item.SortOrder || item.SortOrder == '0') ? item.SortOrder : 10000,		//15
				(item.IsShowInFacet) ? 1 : 0,											//16
				(item.refSubtypeId) ? item.refSubtypeId : 'null',						//17
				(item.refDictId) ? item.refDictId : 'null',								//18
				item.IsAPrimaryKey														//19
			)
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlInsertDictionariesAttrs, true)
			if (!dbResults.ok)
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err([KPODICTIONARIES.ErrorInsertDictionaryAttrsXLATEMsg])
			end
			
			SqlReadInsertedAttr = Str.Format(SqlReadInsertedAttrTmpl, DictionaryID, item.InternalAttrName)
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlReadInsertedAttr)
			if!(dbResults.ok && Length(dbResults.data) > 0)
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err([KPODICTIONARIES.ErrorReadDictionaryAttrsXLATEMsg])
			end
			
			DisplayNameID = dbResults.data[1].ID
				
			for item1 in locales
				SqlInsertAttrsNames = Str.Format(SqlInsertAttrsNamesTmpl, DisplayNameID, Web.DecodeForURL(item.("AttrName" + item1)), item1)
				dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlInsertAttrsNames)
				if (!dbResults.ok)
					CAPI.EndTransaction(con, CAPI.rollback)
					return .err([KPODICTIONARIES.ErrorInsertDictionaryAttrsXLATEMsg])
				end
			end
			ii+=1
		end
		
		if (!pkKeyFinding)
			CreatedStr += ", TablePrimaryKey" + " [numeric](10, 0) IDENTITY(1,1) NOT NULL, CONSTRAINT PK_" + DictTableName + " PRIMARY KEY CLUSTERED ( TablePrimaryKey ASC) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]"
		else
			CreatedStr += " ,CONSTRAINT PK_" + DictTableName + " PRIMARY KEY CLUSTERED ( " + PKName+" ASC ) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]"
		end
		//
		CreatedStr += ", showInAttr [int] NULL "
		CreatedStr += ", "
		CreatedStr += " showInSearch [int] NULL "
		//
		CreatedStr += " ) ON [PRIMARY]"
		CreatedStr += " ALTER TABLE [" + DictTableName + "] ADD CONSTRAINT [DF_" + DictTableName + "_showInAttr] DEFAULT ((1)) FOR [showInAttr]"
		CreatedStr += " ALTER TABLE [" + DictTableName + "] ADD CONSTRAINT [DF_" + DictTableName + "_showInSearch] DEFAULT ((1)) FOR [showInSearch]"
		
		sqlCreateDictionaryTable = Str.Format(sqlCreateDictionaryTableTmpl, CreatedStr)
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlCreateDictionaryTable)
		
		if (!dbResults.ok)
			
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err([KPODICTIONARIES.ErrorCreateDictionaryTableXLATEMsg])
		end
		
		CAPI.EndTransaction(con, CAPI.COMMIT)
		return .ok()
	end
	
	function assoc UpdateDictionaryStructure(Object prgCtx, Integer dictId, String dictJsonData, String oldDictJsonData)
		
		boolean		isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (!isAdmin)
			return .err("You dont have permissions for this operation.")
		end
		List		locales
		Integer		i = 1
		Assoc		installed, ChangeChanged, dbResults
		Dynamic		ChangedData, AttrsData, OldData, OldAttrsData, item
		String		ChangedDataStr = '', \
					OldDataStr = '', \
					UpdateSqlStr = '', updateWhereStr = ''
		Boolean		AttrCountSetIsChanged = false
		
		if !(IsDefined(dictJsonData))
			
			return .err([KPODICTIONARIES.ErrorChangedDictDataIsEmpty])
		end
		
		ChangedDataStr = dictJsonData
		OldDataStr = oldDictJsonData
		ChangedData = web.FromJSON(ChangedDataStr)
		OldData = web.FromJSON(OldDataStr)
			
		if (!IsDefined(ChangedData) || !IsDefined(OldData))
			return .err([KPODICTIONARIES.ErrorGetIncorrectDataForChangeDictionary])
		end
		
		AttrsData = ChangedData.AttrsData
		OldAttrsData = OldData.AttrsData
		ChangedData = ChangedData
		//OldData = OldData
		if (!IsDefined(AttrsData) || Length(AttrsData) <= 0)
			
			return .err([KPODICTIONARIES.BlockEditDictionaryWhithOutAttrs])
		end
		
		if (Length(OldAttrsData) == Length(AttrsData))
			
			for (i = 1; i<=length(AttrsData); i += 1)
				
				if (!IsDefined(AttrsData[i].AttributeID))
					
					AttrCountSetIsChanged = true
					break
				end
			end
		else
			
			AttrCountSetIsChanged = true
		end
		
		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		for item in installed.installedLanguages
			
			locales = List.SetAdd(locales, item.langCode)
		end	
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction(con)
		
		if (length(locales) > 0)
			for item in locales
				
				if (ChangedData.('DictName' + item) != OldData.('DictName' + item))
					
					if (UpdateSqlStr != '')
						
						UpdateSqlStr += ','
					end
					
					UpdateSqlStr += '[DictName] = ' + 'N' + '''' + Web.UnEscape(ChangedData.('DictName' + item)) + ''''
				end
				
				if (ChangedData.('DictDescription' + item) != OldData.('DictDescription' + item))
					
					if (UpdateSqlStr != '')
						
						UpdateSqlStr += ',' 
					end
					
					UpdateSqlStr += '[DictDescr] = ' + 'N' + '''' + Web.UnEscape(ChangedData.('DictDescription' + item)) + ''''
				end
				
				updateWhereStr = " WHERE [languageCode] = N'" + item + "' AND ID = " + Str.ValueToString(dictID)
				if (UpdateSqlStr != '')
				
					UpdateSqlStr = ' UPDATE PMEDocs_DictNames SET ' + UpdateSqlStr + updateWhereStr
				end		
				
				if (UpdateSqlStr != '')
					
					dbResults = $SSCommon.Utils.execSQL(prgCtx, this, UpdateSqlStr, true)
					if (!dbResults.ok)
						
						CAPI.EndTransaction(con, CAPI.rollback)
						return .err([KPODICTIONARIES.ErrorChangeDictionaryHeader])
					end
				end
				UpdateSqlStr = ''
			end
		end
		
		if (ChangedData.DictTableName != OldData.DictTableName)
			
			UpdateSqlStr += 'EXEC sp_rename ''' + OldData.DictTableName + ''', ''' + ChangedData.DictTableName + ''';'
			dbResults = $SSCommon.Utils.execSQL(prgCtx, this, UpdateSqlStr, true)
			if (!dbResults.ok)
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err([KPODICTIONARIES.ErrorTableRename])
			end
			
			UpdateSqlStr = ''
			updateWhereStr = ''
			UpdateSqlStr += '[TableName] = ' + 'N' + '''' + Web.UnEscape(ChangedData.DictTableName) + ''''
			
			if (ChangedData.DictType != OldData.DictType)
				
				UpdateSqlStr += ','
				UpdateSqlStr += str.format('[DictType] = %1', ChangedData.DictType)
			end
			
			updateWhereStr = " WHERE ID = " + Str.ValueToString(dictID)
			UpdateSqlStr = ' UPDATE PMEDocs_DictionariesList SET ' + UpdateSqlStr + updateWhereStr
			
			dbResults = $SSCommon.Utils.execSQL(prgCtx, this, UpdateSqlStr, true)
			if (!dbResults.ok)
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err([KPODICTIONARIES.ErrorTableRename])
			end
		else
			UpdateSqlStr = ''
			updateWhereStr = ''
			boolean _chenged = false
			if (ChangedData.DictType != OldData.DictType)
				
				_chenged = true
				UpdateSqlStr += str.format('[DictType] = %1', ChangedData.DictType)
			end
			if (_chenged)
				
				updateWhereStr = " WHERE ID = " + Str.ValueToString(dictID)
				UpdateSqlStr = ' UPDATE PMEDocs_DictionariesList SET ' + UpdateSqlStr + updateWhereStr
				
				dbResults = $SSCommon.Utils.execSQL(prgCtx, this, UpdateSqlStr, true)
				if (!dbResults.ok)
					
					CAPI.EndTransaction(con, CAPI.rollback)
					return .err(dbResults.errMsg)
				end
			end
		end
		
		if (AttrCountSetIsChanged)
			
			Dynamic deleteAttrs = .deleteAttrs(prgCtx, dictID, ChangedData, OldData)
			if (deleteAttrs.ok)
				
				ChangeChanged = .changeChangedAttrs(prgCtx, dictID, ChangedData, ChangedData)
				if (!ChangeChanged.ok)
					
					CAPI.EndTransaction(con, CAPI.rollback)
					return .err(ChangeChanged.errMsg)
				end
			else
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err(deleteAttrs.errMsg)
			end
		else
			
			ChangeChanged = .changeChangedAttrs(prgCtx, dictID, ChangedData, OldData)
			if (!ChangeChanged.ok)
				
				CAPI.EndTransaction(con, CAPI.rollback)
				return .err(ChangeChanged.errMsg)
			end
		end
		
		CAPI.EndTransaction(con, CAPI.COMMIT)
		return .ok()
	end
	
	public function addChangedAttribute(object prgCtx, Integer DictID, Assoc ChangedData, Assoc OldData, Dynamic OldAttr, Dynamic NewAttr)
		
		Assoc				installed, dbResults
		Integer				DisplayNameID
		String				sqlInsertColumn = '', \
							SqlInsertAttrsNamesTmpl = "INSERT INTO PMEDocs_AttrNames ( ID, AttrName, languageCode) VALUES ( %1, N'%2', N'%3')", \
							SqlInsertAttrsNames = "", \
							SqlInsertDictionariesAttrsTmpl = "" + \
								"INSERT INTO PMEDocs_DictionariesAttrs " + \
								"( DictId, InternalAttrName, InternalDataType, DisplayOrder, " +\
								"IsRequired, IsFiltering, IsShowInTable, IsShowInChoice, IsShowInAttribute, AttrDisplayType, AttrValuesDivider, " +\
								"IsOrdering, IsAPrimaryKey, refDictId, refSubtypeId, RootRef, IsShowInFacet, SortOrder, DateFormat ) " + \
								"VALUES( " + \ 
								"%1, N'%2', N'%3', %4, %(13) ,%5, %6, %7, %8, " + \
								"N'%(12)', N%(15), %9, %(19), %(18), %(11), %(17), %(16), %10, N'%(14)' )",\
							SqlInsertDictionariesAttrs = "", \
							SqlReadInsertedAttrTmpl = "SELECT ID FROM PMEDocs_DictionariesAttrs WHERE DictId = %1 AND InternalAttrName = N'%2'",\
							SqlReadInsertedAttr = ""
							
		Dynamic				item
		List				locales
		
		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		
		for item in installed.installedLanguages
			locales = List.SetAdd(locales, item.langCode)
		end
		
		sqlInsertColumn = " ALTER TABLE " + ChangedData.DictTableName + " "
		switch(NewAttr.AttrType)
			
			case 'String'
				
				sqlInsertColumn += " ADD " + "[" + NewAttr.InternalAttrName + "]" + " [nvarchar](256) NULL "
			end
			case 'Integer'
				
				sqlInsertColumn += " ADD " + "[" + NewAttr.InternalAttrName + "]" + " [int] NULL "
			end
			case 'LongString'
				
				sqlInsertColumn += " ADD " + "[" + NewAttr.InternalAttrName + "]" + " [nvarchar](1028) NULL "
			end
			case 'DictRef'
				
				sqlInsertColumn += " ADD " + "[" + NewAttr.InternalAttrName + "]" + " [int] NULL "
				sqlInsertColumn += ","
				sqlInsertColumn += "[" + NewAttr.InternalAttrName + "_DisplayAttrValue" + "] [nvarchar](256)"
			end
			case 'ObjectRef'
				
				sqlInsertColumn += " ADD " + "[" + NewAttr.InternalAttrName + "]" + " [int] NULL "
				sqlInsertColumn += ","
				sqlInsertColumn += "[" + NewAttr.InternalAttrName + "_DisplayAttrValue" + "] [nvarchar](256)"
			end
			case 'Date'
				
				sqlInsertColumn += " ADD " + "[" + NewAttr.InternalAttrName + "]" + " [nvarchar](64) NULL"
			end
		end 
		
		dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlInsertColumn, true)
		if (!dbResults.ok)
			
			return .err([KPODICTIONARIES.ErrorCreateColumXLATEMsg] + " " + NewAttr.InternalAttrName)
		end
		
		SqlInsertDictionariesAttrs = Str.Format(SqlInsertDictionariesAttrsTmpl, 
			DictID,																			//1
			NewAttr.InternalAttrName,														//2
			NewAttr.AttrType,																//3
			NewAttr.DisplayOrder,															//4
			(NewAttr.IsFiltering)?1:0,														//5
			(NewAttr.IsShowInTable)?1:0,													//6
			(NewAttr.IsShowInChoice)?1:0,													//7
			(NewAttr.IsShowInAttribute)?1:0,												//8
			(NewAttr.IsOrdering)?1:0,														//9
			(NewAttr.SortOrder || NewAttr.SortOrder == '0')?NewAttr.SortOrder:10000,		//10
			(NewAttr.refRootObj && NewAttr.refRootObj > 0) ? NewAttr.refRootObj : "null",	//11
			Str.ValueToString(NewAttr.AttrDisplayType),										//12
			(NewAttr.IsRequired) ? 1 : 0,													//13
			(NewAttr.DateFormat) ? NewAttr.DateFormat : "",									//14
			Str.ValueToString(Web.DecodeForURL(NewAttr.AttrValuesDivider)),					//15
			(NewAttr.IsShowInFacet) ? 1 : 0,												//16
			(NewAttr.refSubtypeId || NewAttr.refSubtypeId == 0) ? NewAttr.refSubtypeId : "null",	//17
			(NewAttr.refDictId) ? NewAttr.refDictId : "null",								//18
			(NewAttr.IsAPrimaryKey) ? 1 : 0													//19
		)
		
		dbResults = $SSCommon.Utils.execSQL(prgCtx, this, SqlInsertDictionariesAttrs, true)
		if (!dbResults.ok)
			
			return .err([KPODICTIONARIES.ErrorInsertDictionaryAttrsXLATEMsg])
		end
		
		SqlReadInsertedAttr = Str.Format(SqlReadInsertedAttrTmpl, DictID, NewAttr.InternalAttrName)
		dbResults = $SSCommon.Utils.execSQL(prgCtx, this, SqlReadInsertedAttr, true)
		if!(dbResults.ok && Length(dbResults.data) > 0)
			
			return .err([KPODICTIONARIES.ErrorReadDictionaryAttrsXLATEMsg])
		end
		DisplayNameID = dbResults.data[1].ID
			
		for item in locales
			
			SqlInsertAttrsNames = Str.Format(SqlInsertAttrsNamesTmpl, DisplayNameID, Web.DecodeForURL(NewAttr.("AttrName" + item)), item)
			dbResults = $SSCommon.Utils.execSQL(prgCtx, this, SqlInsertAttrsNames, true)
			if (!dbResults.ok)
				
				return .err([KPODICTIONARIES.ErrorInsertDictionaryAttrsXLATEMsg])
			end
		end
		
		return .ok()
	end
	
	public function changeChangedAttrs(object prgCtx, Integer DictID, Assoc ChangedData, Assoc OldData)
		
		Assoc		ret
		String		sqlDel
		List		OldAttr, NewAttr
		Integer		i,j
		
		OldAttr = OldData.AttrsData
		NewAttr = ChangedData.AttrsData
		
		for (i = 1; i <= length(NewAttr); i += 1)
			
			for (j = 1; j <= length(NewAttr); j += 1)
				
				if (Type(NewAttr[i].AttributeID) == StringType)
					
					NewAttr[i].AttributeID = Str.StringToInteger(NewAttr[i].AttributeID)
				end
				
				if (Type(OldAttr[i].AttributeID) == StringType)
					
					OldAttr[i].AttributeID = Str.StringToInteger(OldAttr[i].AttributeID)
				end
				
				if (NewAttr[i].AttributeID != OldAttr[j].AttributeID)
					
					continue
				end
					
				if (NewAttr[i].AttrType == 'DictRef' && NewAttr[i].refDictId != OldAttr[j].refDictId)
					sqlDel =	"update " + ChangedData.DictTableName + \
								" set " + NewAttr[i].InternalAttrName + " = NULL"
					$SSCommon.Utils.execSQL(prgCtx, this, sqlDel)
				end
				if (NewAttr[i].AttrType == 'ObjectRef' && NewAttr[i].refSubtypeId != OldAttr[j].refSubtypeId)
					
					sqlDel =	"update " + ChangedData.DictTableName + \
								" set " + NewAttr[i].InternalAttrName + " = NULL"
					$SSCommon.Utils.execSQL(prgCtx, this, sqlDel)
				end
				
				if (!IsDefined(NewAttr[i].AttributeID))
					
					ret = .addChangedAttribute(prgCtx, DictID, ChangedData, OldData, OldAttr[i], NewAttr[i])
					if (!ret.ok)
						
						return .err(ret.errMsg)
					end
				else
					
					if (OldAttr[j].AttrType != NewAttr[i].AttrType)
					
						ret = .changeColumnType(prgCtx, DictID, ChangedData, NewAttr[i])
						if (!ret.ok)
							
							return .err(ret.errMsg)
						end
					end
					
					ret = .updateChangedAttribute(prgCtx, DictID, ChangedData, OldData, OldAttr[i], NewAttr[i], NewAttr[i].AttributeID)			
					if (!ret.ok)
						
						return .err(ret.errMsg)
					end
				end
			end
		end
		
		return .ok()
	end
	
	public function changeColumnType(object prgCtx, Integer DictID, Assoc ChangedData, Assoc changedAttr)
		
		String	sqlDeleteDataFromColumn = " update [" + ChangedData.DictTableName + "] SET [" + changedAttr.InternalAttrName + "] = null", \
				sqlChangeTypeColumn = "ALTER TABLE [" + ChangedData.DictTableName + "] ALTER COLUMN [" + changedAttr.InternalAttrName + "] %1", \
				sqlDeleteDisplayColumn = "ALTER TABLE [" + ChangedData.DictTableName + "] DROP COLUMN [" + changedAttr.InternalAttrName + "_DisplayAttrValue] ", \
				sqlDeleteColumn = "ALTER TABLE [" + ChangedData.DictTableName + "] DROP COLUMN [" + changedAttr.InternalAttrName + "] ", \
				sqlAddDisplayColumn = "ALTER TABLE [" + ChangedData.DictTableName + "] ADD[" + changedAttr.InternalAttrName + "_DisplayAttrValue] [nvarchar](256) NULL"
				
		assoc dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlDeleteDataFromColumn, true)
		
		if (!dbResults.ok)
			
			return .err([KPODICTIONARIES.ErrorUpdatingAttrTypeXLATEMsg])
		end
		dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlDeleteColumn, true)
		dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlDeleteDisplayColumn, true)
		//if (!dbResults.ok)
			
		//	return .err(dbResults.errMsg + "SQL :" + sqlDeleteDisplayColumn)
		//end
		switch(changedAttr.AttrType)
			
			case 'String'
				
				sqlChangeTypeColumn = Str.Format(sqlChangeTypeColumn, " [nvarchar](256) ")
			end
			
			case 'Integer'
				
				sqlChangeTypeColumn = Str.Format(sqlChangeTypeColumn, " [int] ")
			end
			
			case 'UserAndGroups'
				
				sqlChangeTypeColumn = Str.Format(sqlChangeTypeColumn, " [int] ")
			end
			
			case 'LongString'
				
				sqlChangeTypeColumn = Str.Format(sqlChangeTypeColumn, " [nvarchar](1028) ")
			end
			
			case 'DictRef'
				
				sqlChangeTypeColumn = Str.Format(sqlChangeTypeColumn, " [int] ")
				dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlAddDisplayColumn, true)
				if (!dbResults.ok)
					
					return .err(dbResults.errMsg + "SQL :" + sqlAddDisplayColumn)
				end
			end
			
			case 'ObjectRef'
				
				sqlChangeTypeColumn = Str.Format(sqlChangeTypeColumn, " [int] ")
				dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlAddDisplayColumn, true)
				if (!dbResults.ok)
					
					return .err(dbResults.errMsg + "SQL :" + sqlAddDisplayColumn)
				end
			end
		end
		
		dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlChangeTypeColumn, true)
		if (!dbResults.ok)
			
			return .err([KPODICTIONARIES.ErrorUpdatingAttrTypeXLATEMsg])
		end
		
		return .ok()
	end
	
	script deleteAttrs
		
		function deleteAttrs(object prgCtx, Integer DictID, Assoc ChangedData, Assoc OldData)
			
			boolean delOK = false
			Dynamic		new, old
			
			for old in OldData.AttrsData
				delOK = true
				for new in ChangedData.AttrsData
					if (IsDefined(old.AttributeID) && new.AttributeID == old.AttributeID)
						delOK = false
						break
					end
				end
				
				if (delOK)
					
					// Deleting attribute
					deleteAttr(prgCtx, DictID, old.AttributeID, ChangedData.DictTableName, old.InternalAttrName)
				end
			end
			return .ok()
		end
		
		function String StringBooleanToInteger(Boolean Val)
		
			if (Val)
				
				return '1'
			else
				
				return '0'
			end
		end
		
		function Assoc deleteAttr(object prgCtx, Integer DictID, Integer AttributeID, String DictTableName, String AttrName)
		
			Assoc	dbResults
			String	sqlDelColumn = "alter table " + DictTableName + " drop column " + AttrName, \
					sqlDelColumnRow_1 = "delete from PMEDocs_AttrNames where ID=" + Str.ValueToString(AttributeID), \
					sqlDelColumnRow_2 = "delete from PMEDocs_DictionariesAttrs where ID=" + Str.ValueToString(AttributeID) + " AND DictId=" + Str.ValueToString(DictID)
			
			dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlDelColumn)
			if (!dbResults.ok)
				return .err([KPODICTIONARIES.ErrorCreateColumXLATEMsg] + " " + AttrName)
			end
			
			dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlDelColumnRow_1, true)
			if (!dbResults.ok)
				return .err([KPODICTIONARIES.ErrorUpdatingAttrsNamesTableXLATEMsg])
			end
		
		
			dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlDelColumnRow_2, true)
			if (!dbResults.ok)
				return .err([KPODICTIONARIES.ErrorUpdatingAttrsTableXLATEMsg])
			end
			
			return .ok()
		end
	endscript
	
	script updateChangedAttribute
		
		function addChangedAttribute(object prgCtx, Integer DictID, Assoc ChangedData, Assoc OldData, Dynamic OldAttr, Dynamic NewAttr, Integer AttrID)
			
			Assoc	installed
			String	sqlUpdateDataTmpl = " update PMEDocs_DictionariesAttrs SET %2 where DictId = " + Str.ValueToString(DictID) + " and InternalAttrName = N'%1'", \
					sqlUpdateData = "", \
					SETTmpl = "", \
					sqlUpdateAttrNamesTmpl = " update PMEDocs_AttrNames SET AttrName = N'%1' where ID = " + Str.ValueToString(AttrID) + " and languageCode = N'%2'", \
					sqlUpdateAttrNames = ""
					
			Dynamic	dbResults, item
			List	locales
			
			installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
			
			for item in installed.installedLanguages 
				
				locales = List.SetAdd(locales, item.langCode)
			end
			
			SETTmpl = " InternalDataType = N'" + NewAttr.AttrType + "'"
			
			if (IsFeature(NewAttr, 'DisplayOrder') && NewAttr.DisplayOrder != undefined && NewAttr.DisplayOrder != 'null' && NewAttr.DisplayOrder != '')
				
				SETTmpl += " ,DisplayOrder = " + Str.ValueToString(NewAttr.DisplayOrder) + " "
			end
			if (IsFeature(NewAttr, 'SortOrder') && NewAttr.SortOrder != undefined && NewAttr.SortOrder != 'null' && NewAttr.SortOrder != '')
				
				SETTmpl += " ,SortOrder = " + Str.ValueToString(NewAttr.SortOrder) + " "
			end
			if (IsFeature(NewAttr, 'IsRequired') && NewAttr.IsRequired != undefined && NewAttr.IsRequired != 'null' && NewAttr.IsRequired != '')
				
				SETTmpl += " ,IsRequired = " + StringBooleanToInteger(NewAttr.IsRequired) + " "
			end
			if (IsFeature(NewAttr, 'IsFiltering') && NewAttr.IsFiltering != undefined && NewAttr.IsFiltering != 'null' && NewAttr.IsFiltering != '')
				
				SETTmpl += " ,IsFiltering = " + StringBooleanToInteger(NewAttr.IsFiltering) + " "
			end
			if (IsFeature(NewAttr, 'IsOrdering') && NewAttr.IsOrdering != undefined && NewAttr.IsOrdering != 'null' && NewAttr.IsOrdering != '')
				
				SETTmpl += " ,IsOrdering = " + StringBooleanToInteger(NewAttr.IsOrdering) + " "
			end
			if (IsFeature(NewAttr, 'IsShowInAttribute') && NewAttr.IsShowInAttribute != undefined && NewAttr.IsShowInAttribute != 'null' && NewAttr.IsShowInAttribute != '')
				SETTmpl += " ,IsShowInAttribute = " + StringBooleanToInteger(NewAttr.IsShowInAttribute) + " "
			end
			if (IsFeature(NewAttr, 'IsShowInChoice') && NewAttr.IsShowInChoice != undefined && NewAttr.IsShowInChoice != 'null' && NewAttr.IsShowInChoice != '')
				
				SETTmpl += " ,IsShowInChoice = " + StringBooleanToInteger(NewAttr.IsShowInChoice) + " "
			end
			if (IsFeature(NewAttr, 'IsShowInTable') && NewAttr.IsShowInTable != undefined && NewAttr.IsShowInTable != 'null' && NewAttr.IsShowInTable != '')
				
				SETTmpl += " ,IsShowInTable = " + StringBooleanToInteger(NewAttr.IsShowInTable) + " "
			end
			if (IsFeature(NewAttr, 'IsShowInFacet') && NewAttr.IsShowInFacet != undefined && NewAttr.IsShowInFacet != 'null' && NewAttr.IsShowInFacet != '')
				
				SETTmpl += " ,IsShowInFacet = " + StringBooleanToInteger(NewAttr.IsShowInFacet) + " "
			end
			
			if (IsFeature(NewAttr, 'AttrDisplayType') && NewAttr.AttrDisplayType != undefined && NewAttr.AttrDisplayType != 'null' && NewAttr.AttrDisplayType != '')
				
				SETTmpl += " ,AttrDisplayType = " + Str.ValueToString(NewAttr.AttrDisplayType) + " "
			end
			
			if (	IsFeature(NewAttr, 'AttrValuesDivider') &&
					NewAttr.AttrValuesDivider != undefined && 
					NewAttr.AttrValuesDivider != 'null')
				
				SETTmpl += " ,AttrValuesDivider = N'" + Web.Unescape(NewAttr.AttrValuesDivider) + "' "
			end
			
			if (IsFeature(NewAttr, 'refDictId') && NewAttr.refDictId != undefined && NewAttr.refDictId != 'null' && NewAttr.refDictId != '')
				
				SETTmpl += " ,refDictId = " + Str.ValueToString(NewAttr.refDictId) + " "
			end
			if (IsFeature(NewAttr, 'refSubtypeId') && NewAttr.refSubtypeId != undefined && NewAttr.refSubtypeId != 'null' && NewAttr.refSubtypeId != '')
				
				SETTmpl += " ,refSubtypeId = " + Str.ValueToString(NewAttr.refSubtypeId) + " "
			end
			
			if (IsFeature(NewAttr, 'refRootObj') && NewAttr.refRootObj != undefined && NewAttr.refRootObj != 'null' && NewAttr.refRootObj != '')
				
				SETTmpl += " ,RootRef = " + Str.ValueToString(NewAttr.refRootObj) + " "
			end
			
			if (	IsFeature(NewAttr, 'DateFormat') && 
					NewAttr.DateFormat != undefined && 
					NewAttr.DateFormat != 'null' && 
					NewAttr.DateFormat != '')
				
				SETTmpl += " ,DateFormat = " + Str.ValueToString(NewAttr.DateFormat) + " "
			end
			
			sqlUpdateData = Str.Format(sqlUpdateDataTmpl, Web.Unescape(NewAttr.InternalAttrName), SETTmpl)
			
			dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlUpdateData, true)
			if (!dbResults.ok)
				
				return .err([KPODICTIONARIES.ErrorUpdatingAttrsTableXLATEMsg])
			end
			
			for item in locales
				
				sqlUpdateAttrNames = Str.Format(sqlUpdateAttrNamesTmpl, Web.Unescape(NewAttr.("AttrName" + item)), Web.Unescape(item))
				dbResults = $SSCommon.Utils.execSQL(prgCtx, this, sqlUpdateAttrNames, true)
				if (!dbResults.ok)
					
					return .err([KPODICTIONARIES.ErrorUpdatingAttrsNamesTableXLATEMsg])
				end
			end
			
			return .ok()
		end
		
		function String StringBooleanToInteger(Boolean Val)
			
			if (Val) 
				return '1'
			else 
				return '0'
			end
		end
	endscript
	
	
	
	
	function assoc DeleteRecordOfDictionary(Object prgCtx, String dictTableName, String pk, dynamic recordID)
		Dynamic				dbResults
		Boolean				OK = TRUE
		Assoc				result
		
		String		SqlDeleteRecordTmpl = "Delete from " + dictTableName + " where " + pk + " = %1",\
					SqlDeleteRecord = Str.Format(SqlDeleteRecordTmpl, recordID),\
					refPKAttr, refTableName,\
					SqlGetReferenceData = 	"select dl.TableName, da.InternalAttrName, da.ID, da.DictId from PMEDocs_DictionariesAttrs as da " + \
											"left join PMEDocs_DictionariesList as dl on da.DictId = dl.ID " + \
											"left join PMEDocs_DictionariesAttrs as dlpk on dlpk.DictId = dl.ID and dlpk.IsAPrimaryKey = 1 " + \
											"where da.refDictId = ( select ID from PMEDocs_DictionariesList as dl1 where dl1.TableName = N'" + dictTableName + "' )" ,\
					sqlExistReferenceRecord = ""
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlGetReferenceData)
		if (dbResults.ok && Length(dbResults.data) > 0)
			
			refPKAttr = dbResults.data[1].InternalAttrName
			refTableName = dbResults.data[1].TableName
			sqlExistReferenceRecord = "select * from " + refTableName + " where " + refPKAttr + " = " + Str.ValueToString(recordID);
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlExistReferenceRecord)
			if (dbResults.ok && Length(dbResults.data) > 0)
				OK = FALSE
				result.OK = OK;
				result.errMsg = [KPODICTIONARIES.CantDelRefRecXLATEMsg]
			else
				OK = true
			end
		else
			OK = true
		end
		if (OK)
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlDeleteRecord)
			if (dbResults.ok)
				result.OK = true;
				result.errMsg = "";
			else
				result.OK = false;
				result.errMsg = [KPODICTIONARIES.CantDelRecXLATEMsg]
			end
		end
		
		return result
	end
	
	function assoc GetDictionaryFieldsForUI(Object prgCtx, Integer dictID, String pk, String pkValue, string dictTableName)
		
		Dynamic		dbResults, item
		Assoc		result, \
					RefDictionaryAttrs, \
					DictionaryAttrs	= $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, dictID), \
					dictType = $KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, dictID)
		
		if (dictType.type == 'compound')
			RefDictionaryAttrs = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, dictID)
			if (RefDictionaryAttrs.OK)
				result.refAttrsStructure = RefDictionaryAttrs.value
				result.refDictID = dictType.refDictId
			end
		end
		
		if (DictionaryAttrs.OK)
			result.OK = TRUE
			result.attrsStructure = DictionaryAttrs.value
			result.attrsValue = Assoc.CreateAssoc()
			result.attrsValue.showInAttr = 0
			result.attrsValue.showInSearch = 0
		else
			result.OK = false
			Result = DictionaryAttrs
		end
		
		if (result.OK &&
			IsDefined(pk) && !isError(pk) &&
			IsDefined(pkValue) && !isError(pkValue) &&
			pk != '' && 
			pkValue != '')
			
			String SqlGetValue = "select * from " + dictTableName + " where " + pk + " = " + pkValue
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, SqlGetValue)
			if (dbResults.ok)
				result.OK = TRUE
				for item in DictionaryAttrs.value
					if (item.InternalDataType == 'Date') 
						dynamic v = dbResults.data[1].(item.InternalAttrName)
						string dsting
						switch Type(v)
							case stringType
								date d = Date.StringToDate(v, '%Y-%m-%d')
								dsting = Date.DateToString(d, '%Y-%m-%d')
							end
							default
								dsting = Date.DateToString(v, '%Y-%m-%d')
							end
						end
						dbResults.data[1].(item.InternalAttrName) = dsting
					end
					if (item.InternalDataType == 'ObjectRef')
						
						Integer objID = dbResults.data[1].(item.InternalAttrName)
						if (IsDefined(objID))
						
							Dynamic	dNode = DAPI.GetNodeByID(prgCtx.fDSession.fSession, objID)
							if IsDefined (dNode) && IsNotError (dNode)
								
								dbResults.data[1].(item.InternalAttrName +"_DisplayAttrValue") = dNode.pName
							end
						end
					else
						
						if (dbResults.data[1].(item.InternalAttrName) == 'NULL')
							dbResults.data[1].(item.InternalAttrName) = ''
						end
					end
				end
				result.attrsValue = dbResults.data[1]
			else
				result.OK = FALSE
				result.errMsg = 'Error. Can`t get values of dictionary.'
			end
		end
		return result
	end

		
	function GetAttrDisplayValue(
		object prgCtx,
		integer currentDictionaryID,
		integer RecordID,
		string dictionaryTableName,
		string CurrentPrimaryKey,
		string TableFieldName)
		
		Dynamic				dbResults, DictAtributes, DictValues, item, Ses = prgCtx.fDSession.fSession, dNode
		Assoc				retValue
		if (!isDefined(TableFieldName))
			
			assoc cdD = .getDictDef(prgCtx, currentDictionaryID)
			dictionaryTableName = cdD.data[1].TableName
			CurrentPrimaryKey = .getPk(prgCtx, currentDictionaryID)
		end
		
		String				actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)\
							,errMsg, strResult = "", fieldName, fieldValue, fieldDiv
		Boolean				OK = FALSE
		Integer				i = 1, countAttrs = 0
		List				AddTo = {}
		String				sqlGetGridAttrs	=	"select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
									"left join PMEDocs_AttrNames as an on da.ID = an.ID " + \
									"where da.DictId = :A1 AND da.IsAPrimaryKey = 0 and IsShowInAttribute = 1 and an.languageCode = N'" + actualLocale + "' order by da.DisplayOrder asc", \
							sqlGetGridValues	=	"select * from " + dictionaryTableName + " where " + CurrentPrimaryKey + " = " + Str.ValueToString(RecordID)
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetGridAttrs, false, {currentDictionaryID})
		if (dbResults.ok && Length(dbResults.data) > 0)
			countAttrs = Length(dbResults.data)
			
			OK = TRUE
			DictAtributes = dbResults.data
		else
			
			OK = FALSE
			errMsg = [KPODICTIONARIES.NotVisibleValueForAttrXLATEMsg]
		end
		if (OK)
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetGridValues)
			if (dbResults.ok && Length(dbResults.data) > 0)
				
				OK = true
				DictValues = dbResults.data
			elseif (!dbResults.ok)
				
				OK = FALSE
				errMsg = [KPODICTIONARIES.ErrorGetDictionaryValue]
			else
				
				OK = FALSE
				errMsg = [KPODICTIONARIES.NotDictValuesXLATEMsg] + str.format(" for DictionaryID = %1, ValueID = %2, TableFieldName = %3", currentDictionaryID, RecordID, dictionaryTableName)
			end
		end
		
		if (OK)
			for item in DictAtributes
				if (Type(DictValues[1].(item.InternalAttrName)) == IntegerType)
					if (item.InternalDataType == 'ObjectRef')
						dNode = DAPI.GetNodeByID(Ses, DictValues[1].(item.InternalAttrName))
						if IsDefined (dNode) && IsNotError (dNode)
							
							string _url = $Kernel.SystemPreferences.GetPref('kponotifications', 'frontURL', undefined) 
							fieldValue	= "<a href='#' title='" +
								[KPODICTIONARIES.OpenObjectXLATEMsg] +
								"' onclick='window.open( """ +
								Str.Format('%1?func=ll&objId=%2&objAction=browse&NextUrl=', _url, DictValues[1].(item.InternalAttrName)) +
								""", ""_blank"", ""toolbar=no, scrollbars=yes, resizable=yes, top=50, left=50, width=800, height=600"" )' >" + dNode.pNAME + " </a>"
						else
							fieldValue	= Str.ValueToString(DictValues[1].(item.InternalAttrName))
						end
					else
						fieldValue	= Str.ValueToString(DictValues[1].(item.InternalAttrName))
					end
				else
					if (item.InternalDataType == 'LongString')
						
						if (countAttrs > 2 && item.AttrDisplayType == 0)
							
							fieldValue	= "\n" + DictValues[1].(item.InternalAttrName)
							fieldValue	= Str.ReplaceAll(fieldValue, "\n", "</br>")
						else
							
							fieldValue	= "\n" + DictValues[1].(item.InternalAttrName)
							fieldValue	= Str.ReplaceAll(fieldValue, "\n", "")
						end
					else
						fieldValue	= str.string(IsDefined(DictValues[1].(item.InternalAttrName))? DictValues[1].(item.InternalAttrName) : '') 
					end	
				end
				
				switch item.AttrDisplayType
					case 0
						fieldName	=	item.DisplayAttrName
						if (i>1)
							strResult	+=	 "\n"
						end
						strResult	+=	fieldName + " : " + fieldValue + " "
					end
					case 1
						fieldDiv	=	item.AttrValuesDivider
						strResult	+=	fieldDiv + " " + fieldValue + " "
					end
				end
				
				i += 1
			end
		end
		
		if (OK)
			
			if IsDefined(TableFieldName)
				
				if IsFeature(DictValues[1], TableFieldName)
					
					AddTo = {@AddTo, Assoc{TableFieldName:DictValues[1].(TableFieldName)}}
				end
			end
		end
		if (OK)
			
			retValue.OK = TRUE
			retValue.value = strResult
			retValue.countAttrs = countAttrs
			retValue.RecordID = RecordID
			retValue.AddTo = AddTo
		else
			
			retValue.OK = FALSE
			retValue.errMsg = errMsg
			retValue.value = undefined
		end
		
		return retValue
	end
	
	function assoc returnHistoryData(
				Object prgCtx, \
				integer attrValue \
	)
		string delSql, insSql
		assoc	ret
		
		delSql = "delete from [KPO_MDicts_Values] where [Value]=%1"
		insSql = "insert into [KPO_MDicts_Values] ( [Value], [RecordID], [Binded])"
		insSql += " ( select [Value], [RecordID], 1 as [Binded] from [KPO_MDicts_HistValues] where [Value]=%1 )"
		delSql = str.format(delSql, attrValue)
		insSql = str.format(insSql, attrValue)
		ret = $SSCOMMON.Utils.execSQL(prgCtx, this, delSql, true)
		if (ret.ok)
			
			ret = $SSCOMMON.Utils.execSQL(prgCtx, this, insSql, true)
		end
		
		return ret
	end
	
	function assoc deleteAllAttrMultiValue(
				Object prgCtx, \
				integer dictId, \
				integer attrValue, \
				string	filtersSql \
	)
		String		delSql, _delSql
		
		filtersSql = Web.Unescape(filtersSql)
		
		Dynamic		dbRes
		string 		tablename, pk
		string		sqlGetTableName = str.format(
			"select dl.TableName, da.InternalAttrName from PMEDocs_DictionariesList dl " + \
			"left join PMEDocs_DictionariesAttrs da on dl.ID = da.DictId " + \
			"where dl.[ID] = %1 and da.IsAPrimaryKey = 1", dictId)
		dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetTableName)
		if (!dbRes.ok)
			return dbRes
		end
		
		tablename = dbRes.data[1].TableName
		pk = dbRes.data[1].InternalAttrName
		
		_delSql =	"delete [KPO_MDicts_Values] from [KPO_MDicts_Values] " +
					"left join " + tablename +" on " + tablename + "." + pk + " = [KPO_MDicts_Values].RecordID " + \
					"where " + \ 
					"[KPO_MDicts_Values].[Value] = %1 and [KPO_MDicts_Values].[RecordID] = "+ tablename +"." + pk + " " + \
					"and [KPO_MDicts_Values].RecordID is not null"
		delSql = filtersSql + str.format(_delSql, attrValue)
		dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, delSql, true)
		return dbRes
	end
	
	function assoc deleteAttrMultiValue( \
				Object prgCtx, \
				integer dictId, \
				integer attrValue, \
				list data)
		Dynamic		id, dbRes
		RecArray	delData
		String		delSql
		
		if (attrValue)
			delData = RecArray.Create({"Value", "RecordID"})
			delSql = "delete from [KPO_MDicts_Values] where [Value] = :A1 and RecordID = :A2"
			if (length(data) > 0)
				for id in data
					
					RecArray.AddRecord(delData, {attrValue, id})
				end
				
				dbRes = $SSCOMMON.Utils.execSQLN(prgCtx, this, delSql, delData)
			else
				
				dbRes = Assoc.CreateAssoc()
				dbRes.ok = false
				dbRes.errMsg = "Records is not selected"
			end
		else
			return assoc{"ok" : false, "errMsg" : "error: Empty value."}
		end
		return dbRes
	end
	
	function assoc putValuesToMultiDictAttribute(
				object prgCtx,
				integer dictId,
				integer attrValue,
				list data,
				String filtersSql = undefined)
				
		filtersSql = (filtersSql) ? Web.Unescape(filtersSql): ""
		
		Dynamic		id
		string		sqlGetTableName = str.format(
					"select dl.TableName, da.InternalAttrName from PMEDocs_DictionariesList dl " + \
					"left join PMEDocs_DictionariesAttrs da on dl.ID = da.DictId " + \
					"where dl.[ID] = %1 and da.IsAPrimaryKey = 1", dictId),
					tablename, pk,
					delSql, _delSql,
					insSql, _insSql
		RecArray	insData
		assoc dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetTableName)
		if (!dbRes.ok)
			return dbRes
		end
		
		tablename = dbRes.data[1].TableName
		pk = dbRes.data[1].InternalAttrName
		
		if (attrValue) 
			insData = RecArray.Create({"Value", "RecordID", "DictID", "Binded"})
			RecArray delData = RecArray.Create({"Value", "RecordID"})
			delSql = "delete from [KPO_MDicts_Values] where [Value] = :A1 and [RecordID] = :A2"
			insSql = "insert into [KPO_MDicts_Values]( [Value], [RecordID], [DictID], [Binded] ) values ( :A1, :A2, :A3, :A4 )"
			
			if (filtersSql)
				_delSql = " delete from [KPO_MDicts_Values] where [Value] = %1 and RecordID in ( " + \
																	"select " + pk + " from " +tablename +"_tmp )"
				delSql = filtersSql + str.format(_delSql, attrValue) 
				
				_insSql = " insert into [KPO_MDicts_Values]( [Value], [RecordID], [DictID], [Binded] ) ( " +
					"( select %1 as [Value], t.id as [RecordID], %2 as [DictID], 1 as [Binded] " + \
					"from ( select " + pk + " [id] from " + tablename + "_tmp ) as t )" +
				")"
				
				insSql = filtersSql + str.format(_insSql, attrValue, dictId)
				dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, delSql, true)
				if (dbRes.ok)
					
					dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, insSql, true)
				end
			else
				if (length(data) > 0)
					for id in data
						
						RecArray.AddRecord(insData, {attrValue, id, dictId, 1})
						RecArray.AddRecord(delData, {attrValue, id})
					end
					
					dbRes = $SSCOMMON.Utils.execSQLN(prgCtx, this, delSql, delData)
					if (dbRes.ok)
						
						dbRes = $SSCOMMON.Utils.execSQLN(prgCtx, this, insSql, insData)
					end
				else
					
					dbRes = Assoc.CreateAssoc()
					dbRes.ok = false
					dbRes.errMsg = "Records is not selected"
				end	
			end
			return dbRes
		end
		return assoc{"ok":true}
	end
	
	function void LogToFile(String errMsg="test", String logFileName="C:\OPENTEXT\logs\IndexingMultiDictAttr\test.txt")
		
		File			logFile
		Dynamic			result
		String 			writeStr
		// check wether the file exists
		if (File.Exists(logFileName))
			
			logFile = File.OpenStream(logFileName, File.AppendMode)
		else
			
			if (File.Create(logFileName))
				
				logFile = File.OpenStream(logFileName, File.WriteMode)
			end	
		end
		
		writeStr = Date.DateToString(Date.Now(), "%d.%m.%Y %H:%M:%S ") + Str.Tab() + errMsg + Str.EOL()
		
		// write to log file
		if IsDefined(logFile) && !IsError(logFile)
			result = File.Write(logFile, writeStr)
			if !IsError(result)
				if !(File.Close(logFile))
					
					echo(Str.Format([DbWizAPI_ErrMsg.ErrorClosingLogFile1] , logFileName))
				end
			else
				
				File.Close(logFile)
				echo(Str.Format([DbWizAPI_ErrMsg.ErrorWritingToLogFile1], logFileName))
				echo(result)
			end
		else
			echo(Str.Format([DbWizAPI_ErrMsg.ErrorWritingToTheLogFileUnableToOpenFile1], logFileName))
			echo(logFile)
		end
	end
	/*
		This method full emulated run ( distributed agent "PopulateColumn") on Back-end side
	*/
	function Assoc _testRunPopulateColumn(Assoc taskData = Assoc{"ColumnID":2719887, "MaxDataID":2719887, "MinDataID":1})
		
		Assoc 		rtnVal
		String		errMsg
		Dynamic		checkVal
		DAPINODE	columnNode
		Frame		dataSource
		Assoc		data
		
		Integer		columnID	= taskData.columnID
		Object		prgCtx		= $sscommon.Utils.GetAdminPrgCtx()
		Object		dapiCtx		= prgCtx.DSession() 
		RecArray	errDetail	= Undefined
		Integer		max			= taskData.maxDataID
		Integer		min			= taskData.minDataID 
		Boolean		ok			= TRUE
	
		// Set the count of the number of columns populated
		data.count = 0
		if (IsUndefined(min) || IsUndefined(max) || IsUndefined(columnID))
			
			ok = FALSE
			errMsg = [DISTRIBUTEDAGENT_ERRMSG.RequiredParametersAreMissing]
		end
		
		// Get the column node
		if (ok)
			data.columnID = columnID
			checkVal = DAPI.GetNodeByID(dapiCtx.fSession, columnID)
			if (IsNotError(checkVal))
				
				columnNode = checkVal
			else
				
				ok = FALSE
				errMsg = [DISTRIBUTEDAGENT_ERRMSG.CouldNotGetColumnNode]
			end
		end
		if (ok)
			// Get the data source
			if (IsDefined(columnNode.pExtendedData) && Assoc.IsKey(columnNode.pExtendedData, 'DataSource') && IsDefined(columnNode.pExtendedData.DataSource))
				
				checkVal = $LLIAPI.ColumnUtil.GetValidDataSource(prgCtx, columnNode.pExtendedData.DataSource)
				if (checkVal.OK == TRUE)
					dataSource = checkVal.DataSource
				else
					ok = FALSE
					errMsg = checkVal.ErrMsg
				end
			else
				ok = FALSE
				errMsg = [DISTRIBUTEDAGENT_ERRMSG.CouldNotGetDataSource]
			end
			
			// Fill the database table
			if (ok)
				prgCtx.SetSessionProperty('PopulateColumnCount', 0)
				checkVal = dataSource.PopulateColumnTable(prgCtx, columnNode, min, max)
				if (checkVal.OK == TRUE)
					data.count = prgCtx.GetSessionProperty('PopulateColumnCount')
				else
					ok = FALSE
					errMsg = checkVal.ErrMsg
				end
			end
		end
		rtnVal.ok = ok
		rtnVal.errDetail = errDetail
		rtnVal.errMsg = errMsg
		rtnVal.data = data
		return rtnVal
	end
	
	function List getDisplayValue(object prgCtx, Integer DictionaryID, String DictionaryTableName, String CurrentPrimaryKey, List values) 
		List ret = {}
		Assoc res, Attributes = .GetCurrentDictionaryAttrs(prgCtx, DictionaryID)
		String displayValue
		if (Attributes.ok && DictionaryTableName && length(Attributes.value) > 0)
			string sqlStr = str.format("select * from [%1] where %2 in ( %3 )", DictionaryTableName, CurrentPrimaryKey, Str.Join(values, ', '))
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		end
		if (res.ok && length(res.data) > 0)
			
			string locale = .GetUserLocale(prgCtx)
			Dynamic attr
			integer i
			for (i = 1; i<=length(res.data); i+=1)
				
				displayValue = ''
				for attr in Attributes.value
					if (attr.IsShowInAttribute == 1 && isFeature(res.data[1], attr.InternalAttrName))
						
						string s1 = attr.('AttrName_' + locale)
						string s2 = str.string(res.data[i].(attr.InternalAttrName))
						displayValue += '<span style=''font-weight: bold;''>' + s1 + '</span> : ' + s2 + '</br>'
					end
				end
				ret = {@ret, displayValue}
			end
		end
		return ret
	end
	
	function List getDisplayText(object prgCtx, Integer DictionaryID, String DictionaryTableName, String CurrentPrimaryKey, List values) 
		List ret = {}
		Assoc res, Attributes = .GetCurrentDictionaryAttrs(prgCtx, DictionaryID)
		String displayValue
		if (Attributes.ok && DictionaryTableName && length(Attributes.value) > 0)
			string sqlStr = str.format("select * from [%1] where %2 in ( %3 )", DictionaryTableName, CurrentPrimaryKey, Str.Join(values, ', '))
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		end
		if (res.ok && length(res.data) > 0)
			
			//string locale = .GetUserLocale(prgCtx)
			Dynamic attr
			integer i
			for (i = 1; i<=length(res.data); i+=1)
				
				displayValue = ''
				for attr in Attributes.value
					
					if (attr.IsShowInAttribute == 1 && isFeature(res.data[1], attr.InternalAttrName))
						//string s1 = attr.('AttrName_' + locale)
						string s2 = str.string(res.data[i].(attr.InternalAttrName))
						displayValue += s2 + ' '
					end
				end
				ret = {@ret, displayValue}
			end
		end
		return ret
	end
	
	function Boolean checkUserInGroupForEditDictsContent(object prgCtx, integer userID, integer dictID)
		
		Boolean ret = false
		Assoc	ugAssoc	= .GetGroupsForUserID(prgCtx, userID)
		Assoc	agAssoc	= $KPODICTIONARIES.Utils.getAccesGroupForEditDictsContentSettings(prgCtx, dictID)
		List	ugList, agList
		
		dynamic	g, g1
		if (ugAssoc.ok)
			for g in ugAssoc.data
				ugList = List.setAdd(ugList, g.ID)
			end
		end
		if (agAssoc.ok)
			for g in agAssoc.data
				agList = List.setAdd(agList, Str.StringToInteger(g.groupID))
			end
		end
		
		for g in agList
			for g1 in ugList
				if (g == g1)
					ret = true
					break
				end
			end
			if (g == g1)
				break
			end
		end
		return ret
	end
	
	/*
		This method provides a part ("Significant") of the SCL when the value in the column is formed (attribute of the directory type)/
	*/
	function Assoc getSQLPartsForColumnUpgarade(Integer dictID, Object LLConnect)
		
		String query, TableName, AttrCode, AttrShow
		Dynamic dbResults
		
		query = " select dict.TableName, da.InternalAttrName AttrCode, da2.InternalAttrName AttrShow, da2.AttrValuesDivider AttrDevider " 
		query += " from PMEDocs_DictionariesList dict "
		query += " inner join PMEDocs_DictionariesAttrs as da on dict.ID = da.DictId AND da.IsAPrimaryKey = 1 "
		query += " inner join PMEDocs_DictionariesAttrs as da2 on dict.ID = da2.DictId AND da2.IsShowInFacet = 1 "
		query += Str.Format(" where dict.ID = %1 order by da2.DisplayOrder asc", dictID)
		
		dbResults = CAPI.Exec(LLConnect, query) 
		
		if !(IsUnDefined(dbResults) || IsError(dbResults)) && (Length(dbResults) > 0)
			
			TableName = dbResults[1].TableName
			AttrCode = 	dbResults[1].AttrCode
			String divider = ' | '
			dynamic	attr
			integer i, len = Length(dbResults)
			AttrShow = ''
			for (i = 1; i <= len; i+=1)
				attr = dbResults[i]
				divider = (attr.AttrDevider)?attr.AttrDevider:' '
				AttrShow += "CAST( dict. " + attr.AttrShow + " as nvarchar(max) )"
				
				if (i >= 1 && i < len)
					AttrShow += " + "
				end
				if (i < len)
					AttrShow += " '" + divider + "' + "
				end 
			end	
		end
		
		if (AttrShow <> "") && (TableName <> "") && (AttrCode <> "")
			
			return Assoc{"ok":true, "AttrShow":AttrShow, "TableName":TableName, "AttrCode":AttrCode}
		else
			
			return Assoc{"ok":false}
		end	
	end
	
	function Assoc getGroupsForUserID(object prgCtx, Integer userID)
	
		RecArray	recs, contents
		Record		rec
		String		errorStr
		Assoc		ret
		//override prgCtx, because regular user have not permissions to get permissions for themselves
		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		if prgCtx.fDBConnect.HasByPassPerm()
			
			recs = UAPI.RightsListByID(prgCtx.USession().fSession, userID)
			if IsError(recs)
				
				errorStr = Str.Format([WebUser_ErrMsg.CouldNotLoadUserRightsListForUser1], userID)
			else
				
				contents = RecArray.Create(RecArray.FieldNames(recs))
				for rec in recs
				
					if rec.Type in {UAPI.GROUP, UAPI.EXTERNALGROUP}
						
						RecArray.InsertRecordAt(contents, rec, length(contents) + 1)
					end
				end
				
				// add "Modifiable" field to the recarray.
				
				RecArray.AddField(contents, "Modifiable")
				
				for rec in contents
					
					rec.Modifiable = (UAPI.CheckAlterPrivs(prgCtx.USession().fSession, rec) == 0)
				end
				
				recs = UAPI.GetUserByID(prgCtx.USession().fSession, userID)
				
				if IsError(recs)
					
					errorStr = Str.Format([WebUser_ErrMsg.CouldNotLoadDepartmentIDForUser1], userID)
				else
					
					ret.data = contents
				end
			end
		else
			
			errorStr = [WebUser_ErrMsg.YouDoNotHavePrivilegesForThisOperation]
		end
		
		if (errorStr)
			
			ret.ok = false
			ret.errMsg = errorStr
		else
			
			ret.ok = true
			ret.errMsg = ""
		end
		
		return ret
	end
	
	function Assoc getAccesGroupForEditDictsContentSettings(object prgCtx, integer dictID = undefined)
		
		Assoc		ret
		List		resList = {}
		Dynamic		setData, settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PMEDOCSDICTIONARYS', 'AccesGroupForEditDictsContentSettings')
		if (dictID)
			for setData in settings
				if (setData.dictionaryID == dictID)
					
					resList = setData.groupsData
					break
				end
			end
		else
			
			resList = settings
		end
		
		if (settings)
			
			ret = Assoc{'ok':true, 'data':resList, 'errMsg':''}
		else
			
			ret = Assoc{'ok':true, 'data':{}, 'errMsg':'Can not get settings data.'}
		end
		
		return ret
	end
	
	function String	GetDisplayValueForSearch(
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx(), \
		Assoc attr/*attr definition*/ = Assoc{
			'CurrentPrimaryKey':'Attr_RecordID',
			'DictionaryID':39009,
			'DictionaryTableName':'KPO_Vendors',
			'DisplayName':'Projects',
			'FixedRows':true,'ID':17,
			'MaxRows':1,'NumRows':1,
			'Required':false,
			'Search':true,
			'Type':600}, 
		Integer value = 3)
		
		String	fields= "", \
				displayValue	= "", \
				sqlGetFields
		sqlGetFields = "select [InternalAttrName] from [PMEDocs_DictionariesAttrs] where DictId = " + Str.String(attr.DictionaryID) + " and IsShowInAttribute = 1"
		Integer	i = 1
		Dynamic	field
		Assoc	retv, ret = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetFields)
		if (ret.ok && length(ret.data) > 0)
			for field in ret.data
				
				if (IsFeature(field, 'InternalAttrName'))
					
					if (i > 1 && i <= length(ret.data))
						
						fields += ", "
					end
					
					fields += "[" + field.InternalAttrName+ "]"
				end
				
				i+=1
			end
			
			String	sqlGetValue = "select " + fields + " from " + attr.DictionaryTableName + " where " + attr.CurrentPrimaryKey + " = " + Str.String(value)
			retv = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetValue)
			if (retv.ok && length(retv.data) > 0)
				i = 1
				for field in ret.data
					String f = field.InternalAttrName
					if (IsFeature(retv.data[1], f))
						
						displayValue += Str.String(retv.data[1].(f))
						if (i< length(ret.data))
							displayValue += " "
						end
					end
					i+=1
				end
			end
		end
		return displayValue
	end
	
	function Assoc	getLiveSearchDataForAttribute(
		Object	prgCtx, 
		Integer	currentDictionaryID, 
		String	query = "",
		String	DictionaryTableName = undefined,
		String	CurrentPrimaryKey = undefined,
		string	cascadeSql = undefined,
		string	instanceType = undefined,
		dynamic currentValue = undefined,
		integer totalValuesCount = undefined,
		integer isReport = undefined)
		RecArray userG
		
		String		searchData = query, tabIndex, actualLocale = "_en_US", sumcolums = ""
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		
		String		sqlStr
		Assoc		ret, dbRes
		Dynamic		attr
		
		boolean isEditable = .checkUserInGroupForEditDictsContent(prgCtx, prgCtx.USession().fUserID,currentDictionaryID)
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (isReport == 1)
			isAdmin = true
		end
		if (DictionaryTableName == undefined || CurrentPrimaryKey == undefined || isError(DictionaryTableName) || isError(CurrentPrimaryKey)) 
			dbRes = $KPODICTIONARIES.Utils.GetCurrentDictionaryStructure(prgCtx, currentDictionaryID)
			if (IsFeature(dbRes.value.HeaderData, actualLocale))
				DictionaryTableName = dbRes.value.HeaderData.(actualLocale).TableName
				CurrentPrimaryKey = dbRes.value.Type.currentPK
			end
		end
		
		if (currentDictionaryID && DictionaryTableName)
			dbRes = $KPODICTIONARIES.Utils.GetDictionaryFieldsForLiveSearch(prgCtx, currentDictionaryID)
			if (dbRes.OK)
				
				userG = UAPI.RightsListByID(prgCtx.USession().fSession, prgCtx.USession().fUserID)
				//UAPI.MembershipListByID(prgCtx.USession().fSession, prgCtx.USession().fUserID, UAPI.Any)
				list	groupsList
				dynamic ugr
				if (length(userG) > 0)
					
					for ugr in userG
						
						groupsList = list.setAdd(groupsList, ugr.ID)
					end
				end
				sqlStr = "WITH "
				sqlStr += "KPO_DictsRecordsRights_tmp as ( "
				sqlStr += "select * from KPO_DictsRecordsRights where DictionaryID = " + str.string(currentDictionaryID) + " "
				sqlStr += "), "
				if (cascadeSql)
					
					sqlStr += str.format("CascadeData as ( %1 ),", cascadeSql)
				end
				sqlStr += " Data ( id, name ) AS ( SELECT "
				if (!currentValue)
					
					sqlStr += " TOP 50 "
				end
				sqlStr += CurrentPrimaryKey + " as id, ("
				for attr in dbRes.value
					tabIndex = attr.InternalAttrName
					if (attr.InternalDataType != 'String')
						if (attr.isSearch)
							
							if (sumcolums)
								
								sumcolums += " + ' ' + "
							end
							
							sumcolums += " CASE "
							sumcolums += " WHEN ( [" + tabIndex + "] is null ) THEN '' "
							sumcolums += " ELSE CONVERT(nvarchar, [" + tabIndex + "]) "
							sumcolums += " END "
						end
					else
						if (attr.isSearch)
							
							if (sumcolums)
								sumcolums += " + ' ' + "
							end
							
							sumcolums += " CASE "
							sumcolums += " WHEN ( [" + tabIndex + "] is null or [" + tabIndex + "] = 'NULL' ) THEN '' "
							sumcolums += " ELSE [" + tabIndex + "] "
							sumcolums += " END "
						end
					end
				end
				
				sqlStr += sumcolums
				sqlStr += " ) as name "
				
				//sqlStr += " FROM [" + DictionaryTableName + "] t "
				if (cascadeSql)
					sqlStr += "FROM CascadeData t "
				else
					sqlStr += " FROM [" + DictionaryTableName + "] t "
				end
				
				if (!isEditable && !isAdmin)
					sqlStr += " left join [KPO_DictsRecordsRights_tmp] as r on "
					sqlStr += " 						r.RecordID = t.[Attr_RecordID] " 
					sqlStr += " 						and r.RoleID in ( " + str.join(groupsList, ', ') + " ) "
					
					sqlStr += " left join [KPO_DictsRecordsRights_tmp] as r1 on " 
					sqlStr += " 						r1.RecordID = t.[Attr_RecordID] "
				end
				
				sqlStr += " WHERE (1=1) "
				if (!isEditable && !isAdmin)
					
					sqlStr += " and (	r.RecordID is not null "
					sqlStr += " or r1.RecordID is null and r.RecordID is null "
					sqlStr += " ) "
				end
				// add by voropaevm 24.07.2018
				sqlStr += "AND showInAttr = 1 "
				//
				sqlStr += "AND ("
				Integer k = 1
				for attr in dbRes.value
					
					tabIndex = attr.InternalAttrName
					if (attr.isSearch)
						
						if (k != 1)
							
							sqlStr += " OR "
						end
						sqlStr += " UPPER( [" + tabIndex + "]) like( UPPER( N'"
						if (attr.searchContain)
							
							sqlStr += "%"
						end
						sqlStr += searchData + "%' ) ) "
						k+=1
					end
				end
				sqlStr += " ) ) "
				sqlStr += " SELECT "
				
				if (currentValue && instanceType == "cascadeAttribute")
					sqlStr += " TOP 1 "
				end
				
				sqlStr += " * FROM Data d"
				
				if (currentValue)
					
					if (instanceType == "mCascadeAttribute")
						sqlStr += str.format(" inner join [KPO_MDicts_Values] v on v.[Value] = %1 and v.RecordID = d.[id] ", 
							currentValue)
					end
					if (instanceType == "cascadeAttribute")
						
						sqlStr += str.format(" where d.[id] = %1 ", currentValue)
					end
				end
				// d
				assoc db_Res
				string getNoViewRecords
				if (!isEditable && !isAdmin)
					//userG = UAPI.RightsListByID(prgCtx.USession().fSession, prgCtx.USession().fUserID) 
					if (length(userG) > 0)
						
						groupsList = {}
						for ugr in userG
							
							if ugr.Type in {UAPI.GROUP, UAPI.EXTERNALGROUP, UAPI.USER}
								
								groupsList = list.setAdd(groupsList, ugr.ID)
							end
						end
						
						getNoViewRecords = "select a.RecordID "
						getNoViewRecords += "from [KPO_DictsRecordsRights] a "
						getNoViewRecords += "left join ( "
						getNoViewRecords += "	select distinct DictionaryID, RecordID, RoleID "
						getNoViewRecords += "	from [KPO_DictsRecordsRights] "
						getNoViewRecords += "	where [DictionaryID] = %1 and RoleID in ( " + str.join(groupsList, ',') + " ) "
						getNoViewRecords += ") x on x.DictionaryID = a.DictionaryID and a.RecordID = x.RecordID and a.RoleID = x.RoleID "
						getNoViewRecords += "where a.[DictionaryID] = %1 "
						getNoViewRecords += "group by a.DictionaryID, a.RecordID "
						//getNoViewRecords += "having isnull(max(x.RoleID), 0) = 0 "
						getNoViewRecords = str.format(getNoViewRecords, currentDictionaryID)
						db_Res = $SSCOMMON.Utils.execSQL(prgCtx, this, getNoViewRecords)
					end
				end
				if (instanceType != "cascadeAttribute")
					
					sqlStr += " where ( 1 = 1 ) "
				end
				
				if (IsDefined(db_Res) && db_Res.ok && length(db_Res.data) > 0)
					
					sqlStr += " and d.id in (" + getNoViewRecords + ") "
				end
				
				sqlStr += " order by d.name asc"
			end
			
			dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
			ret = dbRes 
			if (currentValue && instanceType == "mCascadeAttribute")
				
				if (totalValuesCount <= length(dbres.data))
					
					ret = Assoc{'ok':true, 'data':{1}, 'errMsg':''}
				else
					
					ret = Assoc{'ok':true, 'data':{}, 'errMsg':''}
				end
			end
		else
			
			ret = Assoc{'ok':false, 'data':{}, 'errMsg':''}
		end
		
		return ret
	end
	
	function Assoc copyVersionMAttrValues(object prgCtx, Dynamic nodeData, Integer VersionSrc, Integer VersionDst)
		
		String sqlStr = ""
		
		Dynamic		cat, attrData, defineDocCategories, attrDefData, attrDef
		Assoc		ret = Assoc{"ok":true, "errMsg": ""}
		List		valuesList
		
		attrData = nodeData.AttrData
		attrDefData = nodeData.AttrData.fDefinitions
		attrData = attrData.fData
		defineDocCategories = nodeData.AttrData.AttrGroupList()
				
		for cat in defineDocCategories
			for attrDef in attrDefData.(cat).Children
				
				if (attrDef.Type == $PME_DocsDictionaryMAttr)
					
					Dynamic val = attrData.(cat).Values [1].(attrDef.ID).Values[1] 
					if (val)
						
						valuesList = List.SetAdd(valuesList, val)
					end
				end
			end
		end
		
		if (valuesList && length(valuesList) > 0)
			
			String valuesStr = Str.Join(valuesList, ', ')
			sqlStr =	"insert into [PMEDocDictList] select [DocID], [CatID], [AttrID], [DictID], [RecID], " + 
					Str.String(VersionDst) + " as [Version] from [PMEDocDictList] where [Version]=" +
					Str.String(VersionSrc) + " and [DocID] in ( " + valuesStr + " )"
			ret = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		end
		
		return ret
	end
	
	public function Integer getDocumentCurrentVersion(Integer objID, Object prgCtx = Undefined)
		Integer verNum = 0
		if (!IsDefined(prgCtx))
			
			prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		end
		String	sqlStr = "select VersionNum from [DTree] where DataID = " + Str.String(objID)
		Dynamic retVal = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if (retVal.ok)
			
			verNum = retVal.data[1].VersionNum
		end
		
		return verNum
	end
	
	public function Integer generateUniqueMValue(object prgCtx = Undefined, boolean isOldSchema = false)
		
		return $KPODICTIONARIES.MultyUtils.generateUniqueMValue(prgCtx, isOldSchema)
	end
	
	script ConvertToJSONEsc
		
		function Assoc ConvertToJSON(object prgCtx, RecArray contents)
			
			Assoc 		rtnVal
			Boolean		addComma
			Integer		rowNum
			String 		outStr, outString, col
			Record		row
			List		cols = RecArray.FieldNames(contents)
			
			// Set up the return structures
			rtnVal.ok = true
			rtnVal.errMsg = ""
			rtnVal.apiError = undefined
			rtnVal.outString = ""
			
			rowNum = 1
			outString = '['
			
			for row in contents
				// if past the first row, add the separator
				if (rowNum > 1)
					
					outString += ", "
				end
				// Start a new result block
				
				outStr = "{"
				addComma = false
				
				for col in cols
					
					outStr += AddItemToJSON(col, row.(col), addComma)
					addComma = true
				end		
				
				outStr += "}"
				outString += outStr
				rowNum += 1
			end
			
			outString += '] '
			rtnVal.outString = outString
			
			return rtnVal 
		end
		
		function Assoc ValToJSONVal(Dynamic origVal, String tagName)
			
			Assoc	retVal
			Boolean	add = true
			Dynamic	val = ""
			
			if (IsDefined(origVal) && IsNotError(origVal))
				
				val = origVal
			end
			
			// If the value is a string, does it need to go across the wire?
			// Check the size and escape
			if (Type(val) == StringType)
				
				val = Str.Trim(val)
				add = (length(val) > 0)
				if (add)
					
					if (val == 'DictsStore')
						
						val = 'DictsStore'
					else
						
						if (tagName != 'renderer')
							
							val = "decodeURIComponent(encodeURIComponent(" + Str.Format('"%1"', Str.ReplaceAll(val, '"', '\"')) + "))"	
						else
							
							val = Str.Format('%1', Str.ReplaceAll(val, '"', '\"'))
						end
					end
				else
					val ="''"
					add = true
				end
			else
				if (Type(val) == IntegerType) || (Type(val) == BooleanType)
					
					val = str.format("%1", Str.String(val))
				elseif (Type(val) == DateType)
					
					val = Str.Format('"%1"', Date.DateToString(val, "%d%m%Y %H:%M"))
				end		
			end
			
			retVal.Add = add
			retVal.Value = val
			
			return retVal
		end	
		
		function String AddItemToJSON(
			String		tagName,
			Dynamic		val,
			Boolean		addComma)
			
			String		comma = (addComma ? "," : ""),
						retVal = ""
			Assoc		result = ValToJSONVal(val, tagName)
			
			// Only put out the item if there is valid content
			if (result.Add)
				
				retVal = Str.Format('%1"%2":%3', comma, tagName, result.Value)
			end
			
			return retVal
		end
	endscript
	
	public function Assoc GetAttrIDByInternalName(object prgCtx, Integer CatMapID, String InternalName)
		
		Assoc	retVal, dbResults
		String	sqlStr = "Select * from PMEDOCS_AttributeNames where catId = " + Str.ValueToString(CatMapID) + " and mapedFieldName = N'" + InternalName + "'"
		
		retVal.OK = FALSE
		retVal.errMsg = [KPODICTIONARIES.PMEDOCSFILECOLLATION_NotInstall]
		retVal.value = Undefined
		if ($PMEDOCSFILECOLLATION)
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
			if (dbResults.ok)
				retVal.OK = true
				retVal.value = dbResults.data[1].attrId
			else
				retVal.OK = false
				retVal.errMsg = 'Error. Can''t get Attribute by InternalName'
			end
		end
		
		return retVal
	end
	
	public function Assoc GetCurrentDictionaryAttrs(object prgCtx, Integer DictID)
		
		Assoc		retVal, dbResults,
					installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		String		cPostfix, columnsStr = "", joinStr = "", sqlGetDictionaryAttrs
		Dynamic		item
		
		for item in installed.installedLanguages
		
			cPostfix = item.langCode
			columnsStr += "dnam" + cPostfix + ".AttrName as AttrName_" + cPostfix+ ","
			joinStr += "left join PMEDocs_AttrNames as dnam" + cPostfix + " on datr.ID = dnam" + cPostfix + ".ID and dnam" + cPostfix + ".languageCode='" + cPostfix+ "'"
		end
		
		sqlGetDictionaryAttrs = " select	" + columnsStr + " " + \
								" datr.InternalDataType as AttrType, datr.* " + \
								" from PMEDocs_DictionariesAttrs as datr " + \
								joinStr + \
								" where datr.DictId = " + Str.ValueToString(DictID)
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDictionaryAttrs)
		
		if (dbResults.ok)
			retVal.OK = true
			retVal.value = dbResults.data
		else		
			retVal.OK = false
			retVal.errMsg = 'Error. Get dictionary list, Can`t BD read.'
		end
		
		return retVal
	end
	
	public function Assoc GetCurrentDictionaryStructure(object prgCtx, Integer DictID)
		
		Assoc	dType, dHeaderData, CurrentDictionaryAttrs, retVal
		
		dType = $KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, DictID)
		
		if (dType.OK)
			dHeaderData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, DictID)
			if (dHeaderData.OK)
			
				CurrentDictionaryAttrs = $KPODICTIONARIES.Utils.GetCurrentDictionaryAttrs(prgCtx, DictID)	
				if (CurrentDictionaryAttrs.OK)
					RecArray.RenameField(CurrentDictionaryAttrs.value, "RootRef", "refRootObj")
					retVal.value = Assoc.CreateAssoc()
					retVal.value.Type = dType
					retVal.value.HeaderData = dHeaderData.DictHeader
					retVal.value.CurrentDictionaryAttrs = CurrentDictionaryAttrs.value
					retVal.OK = TRUE
				else
					retVal.errMsg = CurrentDictionaryAttrs.errMsg
				end
			else
				retVal.errMsg = dHeaderData.errMsg
			end
		else
			retVal.errMsg = dType.errMsg
		end
		
		return retVal
	end
	
	public function Assoc ClearDictionaryFieldsForLiveSearch(object prgCtx, Integer DictID)
		Assoc		ret, updatedSettings
		Dynamic		key, settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PMEDOCDICTIONARIES', 'LiveSearchSettingsData')
		if (settings)
			for key in Assoc.Keys(settings)
				if (key != DictID)
					updatedSettings.(key) = settings.(key)
				end
			end
			 CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'PMEDOCDICTIONARIES', 'LiveSearchSettingsData', updatedSettings)
		end
		
		ret = $KPODICTIONARIES.Utils.GetDictionaryFieldsForLiveSearch(prgCtx, DictID)
		return ret
	end
	
	public function Assoc SaveDictionaryFieldsForLiveSearch(object prgCtx, Integer DictID, String data)
		
		Dynamic		saveData = Web.FromJSON(data)
		Dynamic		settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PMEDOCDICTIONARIES', 'LiveSearchSettingsData')
		if (settings)
			
			settings.(DictID) = saveData
		else
			
			settings = Assoc.CreateAssoc()
			settings.(DictID) = saveData
		end
		
		Dynamic sRes = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'PMEDOCDICTIONARIES', 'LiveSearchSettingsData', settings)
		
		if (IsNotError(sRes))
			
			return Assoc{"ok": true, "errMsg" : [KPODICTIONARIES.ValueSavedSuccessXLATEMsg]}
		else
			
			return Assoc{"ok": true, "errMsg" : Error.ErrorToString(sRes)}
		end
	end
	
	public function Assoc GetDictionaryFieldsForLiveSearch(object prgCtx, Integer DictID)
		
		Assoc		retVal, dbResults
		String		sqlStr, actualLocale = "_en_US"
		Dynamic		settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PMEDOCDICTIONARIES', 'LiveSearchSettingsData')
		
		if (IsNotError(settings) && IsFeature(settings, DictID))
			
			retVal = settings.(DictID)
		else
			
			actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
			sqlStr		=	str.format("select an.AttrName as DisplayAttrName, da.ID, da.InternalAttrName, da.InternalDataType, 1 as isSearch, 1 as searchContain, da.DisplayOrder from PMEDocs_DictionariesAttrs as da " + \
							"left join PMEDocs_AttrNames as an on an.ID = da.ID " + \
							"where da.IsShowInAttribute = 1 and DictId = %1 and an.languageCode = N'" + actualLocale + "' order by da.DisplayOrder asc", DictID)
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
			if (dbResults.ok)
				
				retVal.OK = true
				retVal.value = dbResults.data
			else
				
				retVal.OK = false
				retVal.errMsg = 'Error. Get dictionary list, Can`t BD read.'
			end
			
			if (settings)
				
				settings.(DictID) = retVal
			else
				
				settings = Assoc.CreateAssoc()
				settings.(DictID) = retVal
			end
		end
		
		return retVal
	end
	
	public function Assoc GetDictionaryFields(object prgCtx, integer DictID)
		
		Assoc		retVal, dbResults
		String		actualLocale = "_en_US"
		
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		
		String		sqlStr		=	str.format("select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
									"left join PMEDocs_AttrNames as an on an.ID = da.ID " + \
									"where DictId = %1 and an.languageCode = N'" + actualLocale + "' order by da.DisplayOrder asc", DictID)
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		
		if (dbResults.ok)
			retVal.OK = TRUE
			recArray.InsertRecordAt(dbResults.data, {"...", undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined, undefined}, 1)
			retVal.value = dbResults.data
		else
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Get dictionary list, Can`t BD read.'
		end
		
		return retVal
	end

	public function Assoc GetDictionaryPermissions(object prgCtx, Integer dictID, Integer recordID)
		
		Assoc		retVal
		Dynamic		dbResults
		
		String		sqlStr
		
		sqlStr = "select * from [KPO_DictsRecordsRights] where [DictionaryID] = %1 and [RecordID] = %2"
		sqlStr = str.format(sqlStr, dictID, recordID)
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if (dbResults.ok)
			retVal.OK = TRUE
			retVal.value = dbResults.data
		else
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Get dictionary list, Can`t BD read.'
		end
		return retVal
	end
	
	public function Assoc DelDictionaryPermissions(object prgCtx, Integer dictID, Integer recordID, Integer roleID)
		
		string		sqlStr =	"delete from [KPO_DictsRecordsRights] where [DictionaryID] = %1 and [RecordID] = %2 and [RoleID] = %3"
		sqlStr = str.format(sqlStr,(dictID)?dictID:'NULL',				//1 
									(recordID)?RecordID:'NULL',			//2
									(roleID)?RoleID:'NULL'				//3 
							)
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
	end
	
	public function Assoc AddPermission(Object prgCtx, Integer dictID, Integer recordID, Integer roleID, String RoleName)
		
		Dynamic	role = UAPI.GetByID(prgCtx.USession().fSession, RoleID)
		integer	roleType = -1
		if (role && isNotError(role))
			
			roleType = role[1].Type
		end
		string		sqlStr =	"merge [KPO_DictsRecordsRights] as target " + \
								"USING (select %1 as DictionaryID, %2 as RecordID, %3 as RoleID ) as source " + \
								"ON (target.DictionaryID = source.DictionaryID and target.RecordID = source.RecordID and target.RoleID = source.RoleID) " + \
								"WHEN MATCHED THEN UPDATE SET [RoleID]=%3 " + \
								"WHEN NOT MATCHED THEN INSERT ( [DictionaryID], [RecordID], [RoleID], [RoleName], [RoleType] ) VALUES ( %1, %2, %3, N'%4', %5 );"
		sqlStr = str.format(sqlStr, (dictID) ? dictID : 'NULL',						//1 
									(RecordID) ? RecordID : 'NULL',					//2
									(RoleID) ? RoleID : 'NULL',						//3
									(RoleName) ? RoleName : '',						//4
									(roleType || roleType == 0)?roleType : 'NULL'	//5 
							)
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
	end
	
	public function Assoc GetDictionarys(object prgCtx, Integer dType = undefined, string name = undefined, boolean withUserPerms = false)
		
		Assoc		retVal
		Dynamic		dbResults
		String		actualLocale = "_en_US"
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		
		String		sqlStr, sqlPermStr, filterNameStr = ""
		if (IsDefined(name) and name != '')
			
			filterNameStr = str.format("and upper( dn.DictName ) like upper('%%%%%1%%%%') ", name)
		end
		if (withUserPerms)
			
			sqlPermStr = "with Recursive( ID, Name ) as ( " + \
				"select k.ID, k.Name from KUAF k " + \
				"inner join KUAFChildren c on c.ID = k.ID and c.ChildID = %1 " + \
				"union all " + \
				"select k.ID, k.Name from KUAFChildren c " + \
				"join Recursive r on r.ID = c.ChildID " + \
				"inner join KUAF k on k.ID = c.ID " + \
				") "
			sqlPermStr = str.format(sqlPermStr, prgCtx.fUserID)
		end
		if (dType == undefined)
			
			if (withUserPerms)
				
				sqlStr	=	sqlPermStr + " select distinct dl.ID as ID, CONVERT(varchar(10),dl.ID ) + '.  ' + dn.DictName as DisplayName_%1, dl.TableName, dl.DictType, dn.DictDescr as Description_%1 from PMEDocs_DictionariesList as dl "
				sqlStr +=	"inner join KPO_DictsPerm p on p.DictID = dl.ID and ( (select * from [shiftRight] ( p.Mask , 1 ) ) & 1 ) = 1 " +
							"inner join Recursive r on r.ID = p.GroupID " 
			else
				sqlStr		=	"select dl.ID as ID, CONVERT(varchar(10),dl.ID ) + '.  ' + dn.DictName as DisplayName_%1, dl.TableName, dl.DictType, dn.DictDescr as Description_%1 from PMEDocs_DictionariesList as dl "
			end
			
			sqlStr		+=	"left join PMEDocs_DictNames as dn on dl.ID = dn.ID " + \
							"where dn.languageCode = N'%1' " +
							filterNameStr +
							"ORDER BY dl.ID"
			sqlStr = str.format(sqlStr, actualLocale)
		else
			sqlStr		=	"select dl.ID as ID, CONVERT(varchar(10),dl.ID ) + '.  ' + dn.DictName as DisplayName_%1, dl.TableName, dl.DictType, dn.DictDescr as Description_%1 from PMEDocs_DictionariesList as dl "
			if (withUserPerms)
				sqlStr	=	sqlPermStr + " select distinct dl.ID as ID, CONVERT(varchar(10),dl.ID ) + '.  ' + dn.DictName as DisplayName_%1, dl.TableName, dl.DictType, dn.DictDescr as Description_%1 from PMEDocs_DictionariesList as dl "
				sqlStr +=	"inner join KPO_DictsPerm p on p.DictID = dl.ID and ( (select * from [shiftRight] ( p.Mask , 1 ) ) & 1 ) = 1 " +
							"inner join Recursive r on r.ID = p.GroupID "
			else
				sqlStr		=	"select dl.ID as ID, CONVERT(varchar(10),dl.ID ) + '.  ' + dn.DictName as DisplayName_%1, dl.TableName, dl.DictType, dn.DictDescr as Description_%1 from PMEDocs_DictionariesList as dl "
			end
			sqlStr		+=	"left join PMEDocs_DictNames as dn on dl.ID = dn.ID " + \
							"where dn.languageCode = N'%1' " +
							"and dl.DictType = %2 " +
							filterNameStr +
							"ORDER BY dl.ID"
			sqlStr = str.format(sqlStr, actualLocale, dType)
		end
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		
		if (dbResults.ok)
			
			retVal.OK = true
			retVal.value = dbResults.data
		else			
			retVal.OK = false
			retVal.value = undefined
			retVal.errMsg = 'Error. Get dictionary list, Can`t BD read.'
		end
		
		return retVal
	end

	function Assoc GetMapByTaskID(object prgCtx, Integer TaskID)
		
		Assoc		retVal, dbResults
		String		sqlGetMapID =	" select Map_MapObjID from [WSubWork] as ww " + \
									" left join [WMap] as wm on ww.SubWork_MapID = wm.Map_MapID " + \
									" where ww.SubWork_WorkID = " + Str.ValueToString(TaskID) + " and ww.SubWork_SubWorkID = ww.SubWork_WorkID "
		retVal.OK = FALSE
		retVal.errMsg = ""
		retVal.value = Undefined
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetMapID)
		if (dbResults.ok && Length(dbResults.data) > 0)
			
			retVal.OK = TRUE
			retVal.value = dbResults.data[1].Map_MapObjID
		else
			
			retVal.OK = FALSE
			retVal.errMsg = 'Error. Can''t get Map ID.'
		end
		
		return retVal
	end
	
	public function Assoc GetSavedGlobalFuncsStructure(object prgCtx)
		
		Assoc		retVal, dbResults, dbResultsItem, ResultAssoc = Assoc.CreateAssoc()
		String		errMsg = "",
					sqlGetGlobalFuncsStr	=	"select * from PMEDocs_Dictionaries_GlobalMethodsDef",\
					sqlGetGlobalFuncsParametersStrTmpl	=	"select * from PMEDocs_Dictionaries_GlobalMethodsParams where methodId = %1" ,\
					sqlGetGlobalFuncsParametersStr = ""
		Dynamic		item
		Integer		i = 1
		Boolean		ok = true
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetGlobalFuncsStr)
		if (dbResults.ok && Length(dbResults.data) > 0)
			for item in dbResults.data
				
				ResultAssoc.(i) = Assoc.CreateAssoc()
				ResultAssoc.(i).ID = item.ID
				ResultAssoc.(i).methodName = item.methodName
				ResultAssoc.(i).methodDescription = item.methodDescription
				ResultAssoc.(i).DictId = item.DictId
				sqlGetGlobalFuncsParametersStr = Str.Format(sqlGetGlobalFuncsParametersStrTmpl, ResultAssoc.(i).ID)
				
				dbResultsItem = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetGlobalFuncsParametersStr)
				if (IsNotError(dbResultsItem) && Length(dbResultsItem) > 0)
					ResultAssoc.(i).parameters = dbResultsItem.data
				end
				i += 1
			end
			retVal.value = ResultAssoc
		else
			ok = false
			errMsg = "ERROR! Can`t get saved stucture"
		end
		
		retVal.OK = ok
		retVal.errMsg = errMsg
		
		return retVal
	end
	
	public function String GetUserLocale(object prgCtx)
	
		Assoc		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		Dynamic		item
		String		langCode = installed.installedLanguages[1].langCode
		
		for item in installed.installedLanguages
			if (item.isDefault)
				langCode = item.langCode
			end
		end
		return langCode
	end
	
	public function Assoc getCurrentDictionaryColumns(object prgCtx, Integer currentDictionaryID, Assoc dictType, Dynamic filtersValueData)
		
		RecArray			defaultSort = RecArray.Create({"key", "key1", "SortOrder"}), // set keys for former ( default sort ) in finaly request
							colArr = RecArray.Create({	"text", \
														"flex", \
														"width", \
														"dataIndex", \
														"dataIndex_0", \
														"renderer", \
														"autoWidth", \
														"xtype", \
														"format", \
														"sortable", \
														"hidden", \
														"order", \
														"type", \
														"editor", \
														"IsShowInAttribute", \
														"AttrValuesDivider"
													}),
							filterArr = RecArray.Create({	"text", \//"text"
															"width", \//"width"
															"name", \//"name"
															"autoWidth", \//"autoWidth"
															"xtype", \//"xtype"
															"format", \//"format"
															"hidden", \//"hidden"
															"margin", \//"margin"
															"emptyText", \//"emptyText"
															"store", \//"store"
															"valueField", \//"valueField"
															"displayField", \//"displayField"
															"value",//"Value"
															"editable"
														})
		Assoc				compaundKeys, dbResults
		Dynamic				rawColumns, itemPref, item, result = Assoc.CreateAssoc()
		String				actualLocale = "_en_US"
		
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		
		String				sqlGetGridAttrs	=	"select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
												"left join PMEDocs_AttrNames as an on da.ID = an.ID " + \
												"where da.DictId = :A1 AND da.IsAPrimaryKey = 0 and IsShowInTable = 1 and an.languageCode = N'" + actualLocale + "' order by da.[SortOrder] asc",\
							fieldPrefix = "", \
							indexPrefix = "", \
							selectFieldsSQLStr = "", \
							currentPK = dictType.currentPK
		List				dictList = {currentDictionaryID}
		integer 			dictsCount
		
		if (dictType.type == 'compound')
			
			dictList = List.SetUnion(dictList, dictType.refDictId)
			if (length(dictList) == 1)
				
				dictType.type = 'simple'
			end
		end
		
		dictsCount= length(dictList)
		RecArray.AddRecord(colArr, {	"ID", //"text"
										undefined,//"flex"
										40,//"width"
										currentPK,//"dataIndex"
										currentPK,//"dataIndex_0"
										Undefined,//"renderer"
										true,//"autoWidth"
										Undefined,//"xtype"
										Undefined,//"format"
										Undefined,// "sortable" item.IsOrdering
										false,//"hidden"
										Undefined,//"order"
										Undefined,//"type"
										true,//"editor"
										Undefined,//item.IsShowInAttribute*
										Undefined//item.AttrValuesDivider
		})
		
		Integer	i = dictsCount, j = 1
		// (i) is iterator by (all dicts) 
		for itemPref in dictList // dictList[1] is (current dict), other (is refference sicts)
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetGridAttrs, true, {itemPref})
			if (dbResults.ok)
				//
				Assoc head = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, currentDictionaryID)
				RecArray newRec = RecArray.Create(RecArray.FieldNames(dbResults.data))
				if (head.ok && IsFeature(head,'DictHeader') && IsDefined(head.DictHeader) && IsFeature(head.DictHeader, actualLocale) && IsFeature(head.DictHeader.(actualLocale), 'TableName'))
					
					String sqlGetRealTableHeader = "select * from " + head.DictHeader.(actualLocale).TableName + " where 2=1"
					Dynamic dRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetRealTableHeader)
					if (dRes.ok)
						
						Dynamic _e, _e1, fNam = RecArray.FieldNames(dRes.data)
						for _e in fNam
							
							Integer kk = 1
							for _e1 in dbResults.data
								
								if (_e1.InternalAttrName == _e)
									
									Integer l = length(newRec)
									RecArray.InsertRecordAt(newRec, dbResults.data[kk], l+1)
								end
								kk+=1
							end
						end
						dbResults.data = RecArray.copy(newRec)
					end
				end
				
				rawColumns = RecArray.copy(dbResults.data)
				rawColumns = RecArray.Sort(rawColumns, 'SortOrder')
				
				for item in rawColumns
					indexPrefix =''
					if (j > 1 )
						
						selectFieldsSQLStr += ','
					end
					
					if (item.InternalDataType == 'DictRef')
						
						fieldPrefix = "ReferenceTableFieldPrefix_" + Str.string(item.refDictId) + "_" 
					else
						
						fieldPrefix = ""
					end
					
					if (item.InternalDataType == 'ObjectRef')
						
						item.InternalAttrName = item.InternalAttrName + '_DisplayAttrValue'
						item.IsOrdering = 0
					end
					if (item.InternalDataType == 'UserAndGroups')
						
						item.InternalAttrName = item.InternalAttrName + '_DisplayAttrValue'
						item.IsOrdering = 0
					end
					
					if (item.InternalDataType != 'DictRef')
						
						if (i < dictsCount)
							indexPrefix = 'ReferenceTableFieldPrefix_'+str.string(itemPref)+'_'
						end
						if (i == 1)
							if (item.InternalDataType == 'LongString' || item.InternalDataType == 'String')
								
								RecArray.AddRecord(colArr, {	item.DisplayAttrName, \//"text"
																1, \// "flex"
																Undefined, \// "width"
																indexPrefix + item.InternalAttrName, \//"dataIndex"
																item.InternalAttrName, \//"dataIndex_0"
																"RenderTextAreaFunc", \//"renderer"
																true, \//"autoWidth"
																Undefined, \//"xtype"
																Undefined, \//"format"
																item.IsOrdering, \//"sortable"
																false, \//"hidden"
																item.DisplayOrder + 10000, \//"order"
																item.InternalDataType, \//"type"
																true, \//"editor"
																item.IsShowInAttribute, \//
																item.AttrValuesDivider
															})
							elseif (item.InternalDataType == 'Date')
								
								RecArray.AddRecord(colArr, {	item.DisplayAttrName, \//text
																1, \//flex
																Undefined, \ //width
																indexPrefix + item.InternalAttrName, \//"dataIndex"
																item.InternalAttrName, \//"dataIndex_0"
																Undefined, \//"renderer"
																true, \//"autoWidth"
																'datecolumn', \//"xtype"
																item.DateFormat, \//"format"
																item.IsOrdering, \//"sortable"
																false, \//"hidden"
																item.DisplayOrder + 10000, \//"order" 
																'date', \//"type"
																true, \//"editor"
																item.IsShowInAttribute, \ 
																item.AttrValuesDivider \
															})
							else
								RecArray.AddRecord(colArr, {	item.DisplayAttrName, \//text
																1, \//flex
																Undefined, \ //width
																indexPrefix + item.InternalAttrName, \//"dataIndex"
																item.InternalAttrName, \//"dataIndex_0"
																Undefined, \//"renderer"
																true, \//"autoWidth"
																Undefined, \//"xtype"
																Undefined, \//"format"
																item.IsOrdering, \//"sortable"
																false, \//"hidden"
																item.DisplayOrder + 10000, \//"order"
																item.InternalDataType, \//"type"
																true, \//"editor"
																item.IsShowInAttribute, \ 
																item.AttrValuesDivider \
															})
							end
						else
							if (item.InternalDataType == 'LongString' || item.InternalDataType == 'String')
								RecArray.AddRecord(colArr, {	item.DisplayAttrName, \
																1, \
																Undefined, \
																indexPrefix + fieldPrefix + item.InternalAttrName, \
																item.InternalAttrName, \
																"RenderTextAreaFunc", \
																true, \
																Undefined, \ 
																Undefined, \
																item.IsOrdering, \
																false, \
																item.DisplayOrder, \
																item.InternalDataType, \
																true, \
																item.IsShowInAttribute, \
																item.AttrValuesDivider
															})
							elseif (item.InternalDataType == 'Date')
								RecArray.AddRecord(colArr, {	item.DisplayAttrName, \//text
																1, \//flex
																Undefined, \ //width
																indexPrefix + item.InternalAttrName, \//"dataIndex"
																item.InternalAttrName, \//"dataIndex_0"
																Undefined, \//"renderer"
																true, \//"autoWidth"
																'datecolumn', \//"xtype"
																item.DateFormat, \//"format"
																item.IsOrdering, \//"sortable"
																false, \//"hidden"
																item.DisplayOrder, \//"order" 
																'date', \//"type"
																true, \//"editor"
																item.IsShowInAttribute, \ 
																item.AttrValuesDivider \
															})
							else
								RecArray.AddRecord(colArr, {	item.DisplayAttrName, \
																1, \
																Undefined, \
																indexPrefix + fieldPrefix + item.InternalAttrName, \
																item.InternalAttrName, \
																Undefined, \
																true, \
																Undefined, \
																Undefined, \
																item.IsOrdering, \
																false, \
																item.DisplayOrder, \
																item.InternalDataType, \
																true, \
																item.IsShowInAttribute, \
																item.AttrValuesDivider
															})
							end
						end
					end
					if (item.IsFiltering && item.InternalDataType != 'ObjectRef' && item.InternalDataType != 'DictRef')
						// !!!!!!!!!!!!!!-------- FILTERING --------!!!!!!!!!!!!!! 
						Dynamic filtersXtype = '',\
								filtersStore = undefined,\
								filtersValueField = undefined,\
								format = undefined,
								filtersDisplayField = undefined
						boolean editable = true
						if (item.InternalDataType == 'Date')
							
							filtersXtype = "datefield"
							format = 'd.m.Y'
							editable = false
						end
						
						if (item.InternalDataType == 'String')
							
							filtersXtype = "textfield"
						end
						
						if (item.InternalDataType == 'LongString')
							
							filtersXtype = "textfield"
						end
						
						if (item.InternalDataType == 'Integer')
							
							filtersXtype = "numberfield"
						end
						
						if (item.InternalDataType == 'ObjectRef')
							
							filtersXtype = "numberfield"
							//filtersStore = "SubTypeStore"
						end
						
						if (item.InternalDataType == 'DictRef')
							filtersXtype = "combobox"
							filtersStore = "DictsStore" 
							filtersValueField = 'ID'
							filtersDisplayField = 'DisplayName_' + actualLocale
						end
						
						//filtersValueData
						Dynamic item1, filtValue = undefined
						
						if (dictsCount != i)
							
							fieldPrefix = ""
						else
							
							fieldPrefix = "ReferenceTableFieldPrefix_" + Str.string(item.DictId) + "_" 
						end
						
						for item1 in filtersValueData
							
							if (item1.name == indexPrefix + fieldPrefix + item.InternalAttrName)
								
								if (IsDefined(item1.value) && item1.value != '' && item1.value != 'null')
									
									if (item1.xtype == 'textfield')
										
										filtValue = item1.value
									elseif (item1.xtype == 'numberfield')
										
										filtValue = (Type(item1.value) == StringType) ? Str.StringToValue(item1.value) : item1.value
									elseif (item1.xtype == 'datefield')
										
										filtValue = item1.value
									end
								end
							end 
						end
						 
						RecArray.AddRecord(filterArr, {item.DisplayAttrName, // "text"
														Undefined, //"width"
														indexPrefix + fieldPrefix + item.InternalAttrName, // "name"
														true, // "autoWidth"
														filtersXtype, // "xtype"
														format, // "format"
														false, // "hidden"
														"0 0 0 5", // "margin"
														item.DisplayAttrName, // "emptyText"
														filtersStore, //"store"
														filtersValueField, // "valueField" 
														filtersDisplayField, // "displayField"
														filtValue, // "value"
														editable //editable
													})
						format = undefined
						// !!!!!!!!!!!!!!-------- FILTERING --------!!!!!!!!!!!!!! 
					end
					// -------------------------------------------
					if (i == dictsCount && j == 1)
						selectFieldsSQLStr = 't' + Str.ValueToString(i) + '.[' + currentPK + "] as " + currentPK + ','
					end
					
					if (dictsCount == i)
						
						selectFieldsSQLStr += 'case when (CAST( t' + Str.ValueToString(i) + '.[' + item.InternalAttrName + '] as nvarchar )=''NULL'') THEN '' '' ELSE t' + Str.ValueToString(i) + '.[' + item.InternalAttrName + '] END as [' + item.InternalAttrName + ']'
						RecArray.AddRecord(defaultSort, {'[' + item.InternalAttrName + ']', 't' + Str.ValueToString(i) + '.[' + item.InternalAttrName + ']', item.SortOrder})
					else
						
						fieldPrefix = "ReferenceTableFieldPrefix_" + Str.string(item.DictId) + "_" 
						selectFieldsSQLStr += 'case when (CAST( t' + Str.ValueToString(i) + '.[' + item.InternalAttrName + '] as nvarchar )=''NULL'' ) THEN '' '' ELSE t' + Str.ValueToString(i) + '.[' + item.InternalAttrName + '] END as [' + fieldPrefix + item.InternalAttrName + ']'
						RecArray.AddRecord(defaultSort, {'[' + fieldPrefix + item.InternalAttrName + ']', 't' + Str.ValueToString(i) + '.[' + item.InternalAttrName + ']', item.SortOrder})
					end
					
					if (dictType.type == 'compound')
						
						compaundKeys.(fieldPrefix + item.InternalAttrName) = 't' + Str.ValueToString(i) + '.[' + item.InternalAttrName + ']'
					else
						
						compaundKeys.(fieldPrefix + item.InternalAttrName) = 't' + Str.ValueToString(1) + '.[' + item.InternalAttrName + ']'
					end
					j+=1
				end
			end
			i -= 1
		end // for itemPref in dictList
		
		result.OK = TRUE
		//result.colJSONData = $KPODICTIONARIES.Utils.ConvertToJSONEsc(prgCtx, colArr)
		//result.filtersJSONData = $KPODICTIONARIES.Utils.ConvertToJSONEsc(prgCtx, filterArr)
		result.columns = colArr
		result.filters = filterArr
		
		result.colRAWData = rawColumns
		result.selectFieldsSQLStr = selectFieldsSQLStr
		result.compaundKeys = compaundKeys
		result.defaultSort = defaultSort
		
		return result//retData.outString 
	end
	
	function string getPK(object prgCtx, integer dict_id)
		string pk = 'TablePrimaryKey'
		string sqlGetCurrentPkTmpl = "SELECT InternalAttrName as currentPk FROM PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1"
		string sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, dict_id)
		assoc dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetCurrentPk)
		if (dbRes.ok && length(dbRes.data) > 0)
			
			pk = dbRes.data[1].currentPk
		end
		
		return pk
	end
	
	function assoc getDictDef(object prgCtx, integer dict_id)
		
		string sqlGetCurrentPkTmpl = "select * from PMEDocs_DictionariesList where ID = %1"
		string sqlGetCurrentPk = Str.Format(sqlGetCurrentPkTmpl, dict_id)
		
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetCurrentPk)
	end
	
	function Assoc getCurrentDictionaryDataForUI(Object prgCtx, assoc r, String url)
		
		Assoc		data, colAssocData, cascadeSqlData,
					dictType = $KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, r.currentDictionaryID)
		Dynamic		cascadeParemeters, cascadeAttrsParemeters, filtersValueData = undefined, sortData = undefined
		string		cascadeSql
		
		Integer page = (isFeature(r,'page') && isDefined(r.page))? (Type(r.page)==StringType) ? Str.StringToValue(r.page): r.page : 1
		Integer limit = (isFeature(r,'limit') && isDefined(r.limit)) ? (Type(r.page)==StringType) ? Str.StringToValue(r.limit) : r.limit : 100
		
		if (IsFeature(r, 'filtersData') && isDefined(r.filtersData))
			
			filtersValueData = Web.FromJSON(r.filtersData)
		end
		
		colAssocData = $KPODICTIONARIES.Utils.getCurrentDictionaryColumns(prgCtx, r.currentDictionaryID, dictType, filtersValueData)
		
		if (IsFeature(r, 'cascadeParemeters') && isDefined(r.cascadeParemeters))
			
			cascadeParemeters = Web.FromJSON(r.cascadeParemeters)
			if (IsFeature(cascadeParemeters, 'primaryDictionaryID') && IsDefined(cascadeParemeters.primaryDictionaryID) &&
				isFeature(cascadeParemeters, 'primaryRecordID') && IsDefined(cascadeParemeters.primaryRecordID) &&
				isFeature(cascadeParemeters, 'secondaryDictionaryID') && IsDefined(cascadeParemeters.secondaryDictionaryID)
			)
				dictType = $KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, cascadeParemeters.secondaryDictionaryID)
				cascadeSqlData = $KPODICTIONARIES.CascadeUtils.GetCascadeSQL(prgCtx, cascadeParemeters.primaryDictionaryID, cascadeParemeters.secondaryDictionaryID, cascadeParemeters.primaryRecordID)
				if (cascadeSqlData.ok)
					
					cascadeSql = cascadeSqlData.data
				end
				
				colAssocData = $KPODICTIONARIES.Utils.getCurrentDictionaryColumns(prgCtx, cascadeParemeters.secondaryDictionaryID, dictType, filtersValueData)
			end
		elseif (IsFeature(r, 'cascadeAttrsParemeters') && isDefined(r.cascadeAttrsParemeters))
			
			cascadeAttrsParemeters = Web.FromJSON(r.cascadeAttrsParemeters)
			cascadeSqlData = $KPODICTIONARIES.CascadeUtils.GetCascadeAttrSQL(prgCtx, cascadeAttrsParemeters)
			if (cascadeSqlData.ok)
				
				cascadeSql = cascadeSqlData.data
			end
		end
		
		if (IsFeature(r, 'sort') && isDefined(r.sort))
			
			sortData = Web.FromJSON(r.sort)
		end
		
		if (IsFeature(r, 'IsAttribute')&& IsDefined(r.IsAttribute) && r.IsAttribute == '1')
			if (IsFeature(r, 'IsSearch') && IsDefined(r.IsSearch) && r.IsSearch == '1')
				data	=	.getCurrentDictionaryData(
								prgCtx,//1
								r.currentDictionaryID,//2
								dictType,//3
								colAssocData,//4
								page,//5
								limit,//6
								filtersValueData,//7
								sortData,//8
								url,//9
								Undefined,//10
								r.IsAttribute,//11
								r.IsSearch,//12
								undefined,//13
								cascadeSql)//14
			else
				data	=	$KPODICTIONARIES.Utils.getCurrentDictionaryData(
								prgCtx,//1
								r.currentDictionaryID,//2
								dictType,//3
								colAssocData,//4
								page,//5
								limit,//6
								filtersValueData,//7
								sortData,//8
								url,//9
								Undefined,//10
								r.IsAttribute,//11
								undefined,//12
								undefined,//13
								cascadeSql)//14
			end
		else
			if (IsFeature(r, 'IsSearch') && IsDefined(r.IsSearch) && r.IsSearch == '1')
				data	=	$KPODICTIONARIES.Utils.getCurrentDictionaryData(
								prgCtx,//1
								r.currentDictionaryID,//2
								dictType,//3
								colAssocData,//4
								page,//5
								limit,//6
								filtersValueData,//5
								sortData,//8
								url,//9
								Undefined,//10
								Undefined,//11
								r.IsSearch,//12
								undefined,//13
								cascadeSql)//14
			else
				data	=	$KPODICTIONARIES.Utils.getCurrentDictionaryData(
								prgCtx,//1
								r.currentDictionaryID,//2
								dictType,//3
								colAssocData,//4
								page,//5
								limit,//6
								filtersValueData,//7
								sortData,//8
								url,//9
								undefined,//10
								undefined,//11
								undefined,//12
								undefined,//13
								cascadeSql) //14
			end
		end
		boolean isMainCascadDict = $KPODICTIONARIES.Utils.isMainCascadDict(prgCtx, r.currentDictionaryID)
		return assoc{
			"columnData" : colAssocData.columns,
			"filtersData" : colAssocData.filters,
			"filteredDataSql" : (isFeature(data, 'filteredDataSql') && data.filteredDataSql) ? data.filteredDataSql : "",
			"filtersValueData" : (IsFeature(r, 'filtersData') && IsDefined(r.filtersData)) ? r.filtersData : "",
			"DicrionaryGridData" :(IsDefined(data) && isFeature(data,'rawData') && data.rawData.ok) ? data.rawData.data : {},
			"totalCount" : (IsDefined(data)) ? data.totalCount:0,
			"currentPrimaryKey" : (IsDefined(data)) ? data.currentPrimaryKey : "null",
			"isMainCascadDict" : isMainCascadDict,
			"permissions" : $KPODICTIONARIES.Utils.getDictionaryPerms(prgCtx, r.currentDictionaryID)
		}
	end
	
	function Assoc getSQLs(
		Object prgCtx,
		Integer currentDictionaryID, \ //2
		Assoc dictType = undefined, \ //3
		Dynamic ColumnsData = undefined, \ //4
		Integer page = undefined, \ //5
		Integer limit = undefined, \ //6
		Dynamic filtersValueData = undefined, \ //7
		Dynamic sortData = undefined, \ //8
		Url = undefined, \ //9
		Boolean onlyPageData = undefined, \ //10
		Dynamic IsAttribute = undefined, \ //11
		Dynamic IsSearch = undefined, //12
		Dynamic dictValue = undefined, \ //13
		string cascadeSql = undefined //14
		)
		
		assoc		dbResults, refAttrNames
		dynamic		item, colData
		integer		TotalCount = 0, countPage, startRow, endRow
		
		if (!IsDefined(dictType))
			
			dictType = $KPODICTIONARIES.Utils.getCurrentDictionaryType(prgCtx, currentDictionaryID)
		end
		if (IsDefined(ColumnsData))
			
			colData = ColumnsData.colRAWData
		else
			
			ColumnsData = .getCurrentDictionaryColumns(prgCtx, currentDictionaryID, dictType, {})
			colData = ColumnsData.colRAWData
		end
		
		if (IsDefined(page) && IsDefined(limit))
			
			startRow = (page)*limit - limit + 1
			endRow = (page)*limit
		else
			
			startRow = 1
			endRow = -1
		end
		
		string	currentPrimaryKey = "TablePrimaryKey", \
				//refPrimaryKey = "TablePrimaryKey", \
				sqlGetDictTmpl = "select * from PMEDocs_DictionariesList where ID = %1", \
				sqlGetDict = Str.Format(sqlGetDictTmpl, currentDictionaryID), \
				\
				sqlGetDictAttrTmpl = "select InternalAttrName, refDictId FROM PMEDocs_DictionariesAttrs where DictId = %1 and InternalDataType = 'DictRef'" ,\
				sqlGetDictAttr = Str.Format(sqlGetDictAttrTmpl, currentDictionaryID), \
				\
				sqlGetDataTotalCount = "", \
				sqlGetData = "", \
				sqlGetAllDataRecordIDS = "", \
				filtersSqlData = "", \
				dictionaryTableName
		
		boolean isEditable = .checkUserInGroupForEditDictsContent(prgCtx, prgCtx.USession().fUserID,currentDictionaryID)
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		
		if (IsDefined(filtersValueData) && length(filtersValueData) > 0)
			
			for item in filtersValueData
				
				if (item.value != undefined && item.value != 'null' && item.xtype != '')
					
					string xtype = item.xtype
					string key_name = item.name
					if (xtype == 'textfield' || xtype == 'text')
						
						//filtersSqlData += " and [" + item.name + "] like(N'%" + item.value + "%') "
						//filtersSqlData += " and UPPER([" + item.name + "]) like(N'%" + Str.Upper(item.value) + "%') "
						//string iv = Str.Upper(item.value)
						//if (iv != '')
							//filtersSqlData += " and ( UPPER(" + ColumnsData.compaundKeys.(item.name) + ") like(N'%" + Str.Upper(item.value) + "%') OR " + ColumnsData.compaundKeys.(item.name) + " is null)"
						//else
							filtersSqlData += " and UPPER(" + ColumnsData.compaundKeys.(item.name) + ") like(N'%" + Str.Upper(item.value) + "%') "
						//end
					elseif (item.xtype == 'numberfield' || item.xtype == 'number')
						
						filtersSqlData += " and " + ColumnsData.compaundKeys.(key_name) + " = " + str.string(item.value) + " "
					elseif (item.xtype == 'datefield' || item.xtype == 'date')
						
						filtersSqlData += " and convert(date, " + ColumnsData.compaundKeys.(key_name) + ") = '" + item.value + "' "
					else
						
						filtersSqlData += " and UPPER(" + ColumnsData.compaundKeys.(item.name) + ") like(N'%" + Str.Upper(item.value) + "%') "
					end
				end
			end
		end
		
		currentPrimaryKey = .getPK(prgCtx, currentDictionaryID)
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDict)
		
		RecArray userG 
		record ugr
		list groupsList
		string getNoViewRecords
		Dynamic db_Res
		if (dbResults.ok && Length(dbResults.data) > 0)
			
			dictionaryTableName = dbResults.data[1].TableName
			String SortSqlStr = "", SortSqlStrfull = ""
			//----------------------------------------- COMPAUND ------------------------------------------------
			if (dictType.type == 'compound')
				
				dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDictAttr)
				if (IsNotError(dbResults) && Length(dbResults.data) > 0)
					
					Integer rI = 1
					for item in dbResults.data
						
						refAttrNames.(dbResults.data[rI].refDictId) = '[' + dbResults.data[rI].InternalAttrName + ']'
						rI += 1
					end
				end
				
				integer k = 1, kLen = length(dictType.refTableName)
				SortSqlStr = " t" + str.valueToString(kLen + 1) + ".[" + currentPrimaryKey + "] ASC " 
				
				if (IsDefined(sortData) && length(sortData) > 0)
					
					SortSqlStrfull = " order by [" + sortData[1].property + "] " + sortData[1].direction
					integer tableIndex = kLen + 1
					SortSqlStr = "t" + str.valueToString(tableIndex) + ".[" + dictType.currentPK + "] " + sortData[1].direction
				else
					
					ColumnsData.defaultSort = recArray.sort(ColumnsData.defaultSort, 'SortOrder')
					Dynamic Sort
					SortSqlStr = ""
					SortSqlStrfull = " order by "
					
					integer jj = 1
					for sort in ColumnsData.defaultSort
						
						SortSqlStr += sort.key1 + " ASC"
						SortSqlStrfull += sort.key + " ASC"
						if (jj < length(ColumnsData.defaultSort))
							
							SortSqlStr += ", "
							SortSqlStrfull += ", "
						end
						jj+=1
					end
				end
				
				if (IsDefined(IsAttribute) && (IsAttribute == '1' || IsAttribute == 1 || IsAttribute == true) && !isEditable && !isAdmin)
					
					userG = UAPI.RightsListByID(prgCtx.USession().fSession, prgCtx.USession().fUserID)//UAPI.MembershipListByID(prgCtx.USession().fSession, prgCtx.USession().fUserID, UAPI.Any)
					if (length(userG) > 0)
						
						for ugr in userG
							
							if ugr.Type in {UAPI.GROUP, UAPI.EXTERNALGROUP, UAPI.USER}
								
								groupsList = list.setAdd(groupsList, ugr.ID)
							end
						end
						
						getNoViewRecords = "select a.RecordID "
						getNoViewRecords += "from [KPO_DictsRecordsRights] a "
						getNoViewRecords += "left join ( "
						getNoViewRecords += "	select distinct DictionaryID, RecordID, RoleID "
						getNoViewRecords += "	from [KPO_DictsRecordsRights] "
						getNoViewRecords += "	where [DictionaryID] = %1 and RoleID in ( " + str.join(groupsList, ',') + " ) "
						getNoViewRecords += ") x on x.DictionaryID = a.DictionaryID and a.RecordID = x.RecordID and a.RoleID = x.RoleID "
						getNoViewRecords += "where a.[DictionaryID] = %1 "
						getNoViewRecords += "group by a.DictionaryID, a.RecordID "
						getNoViewRecords += "having isnull(max(x.RoleID), 0) = 0 "
						getNoViewRecords = str.format(getNoViewRecords, currentDictionaryID)
						db_Res = $SSCOMMON.Utils.execSQL(prgCtx, this, getNoViewRecords)
					end
				end
				
				sqlGetData = "WITH "
				sqlGetData += "KPO_DictsRecordsRights_tmp as ( "
				sqlGetData += "select * from KPO_DictsRecordsRights where DictionaryID = " + str.string(currentDictionaryID) + " "
	 			sqlGetData += "), "
	 			if (cascadeSql)
	 				
	 				sqlGetData += str.format("CascadeData as ( %1 ),", cascadeSql)
	 			end
				sqlGetData += dictionaryTableName + "_tmp AS "
				sqlGetData += "( "
				sqlGetData += "select * from ( "
				sqlGetData += "SELECT ROW_NUMBER() over(order by " + SortSqlStr + " ) as rownumber, t" +
								str.valueToString(kLen + 1) + ".showInAttr, t" +
								str.valueToString(kLen + 1) + ".showInSearch," +
								ColumnsData.selectFieldsSQLStr + " "
				if (cascadeSql)
					
					sqlGetData += "FROM CascadeData as t" + str.valueToString(kLen + 1) + " "
				else
					
					sqlGetData += "FROM " + dictionaryTableName + " as t" + str.valueToString(kLen + 1) + " "
				end
				
				integer mainTableIndex = kLen + 1
				integer ofset = 0
				integer pKLen= Length(dictType.PK)
				for (k = 1; k<=kLen; k+=1)
					
					sqlGetData += "left join " + dictType.refTableName[kLen - ofset] 
					sqlGetData += " as t" + str.valueToString(k) + " on t" + str.valueToString(k) 
					sqlGetData += "." + dictType.PK[pKLen - ofset] + " = t" + str.valueToString(kLen + 1) 
					sqlGetData += "." + refAttrNames.(dictType.refDictId[kLen - ofset]) + " "
					ofset+=1
				end
				
				if (dictValue)
					sqlGetData +=	" right join [KPO_MDicts_Values] as tVals on t" + str.valueToString(mainTableIndex) + "." + 
									currentPrimaryKey +
									" = tVals.RecordID and tVals.Value=" + Str.String(dictValue)
				end
				
				sqlGetData += " where ( 1 = 1 ) " + filtersSqlData
				
				if (IsDefined(db_Res) && db_Res.ok && length(db_Res.data) > 0)
					
					sqlGetData += "and t" + str.valueToString(kLen + 1) + "." + currentPrimaryKey + " not in (" + getNoViewRecords + ") "
				end
				
				if (dictValue)
					sqlGetData += " and t" + str.valueToString(mainTableIndex) + "." + currentPrimaryKey + " is not null "
				end
				sqlGetData += " ) as buf_"
				sqlGetData += " ) "
				
				String sqlGetDataLength = sqlGetData
				
				sqlGetAllDataRecordIDS = sqlGetData
				
				sqlGetData += "SELECT * "
				sqlGetData += "FROM " + dictionaryTableName + "_tmp "
				sqlGetData += "WHERE (1=1) "
				
				sqlGetDataLength += "SELECT count(*) "
				sqlGetDataLength += "FROM " + dictionaryTableName + "_tmp "
				sqlGetDataLength += "WHERE (1=1) "
				
				if (IsDefined(IsAttribute) && IsAttribute == '1')
					
					sqlGetData += " AND showInAttr = 1"
					sqlGetDataLength += " AND showInAttr = 1"
				end					
				if (IsDefined(IsSearch) && IsSearch == '1')
					
					sqlGetData += " AND showInSearch = 1"
					sqlGetDataLength += " AND showInSearch = 1"
				end
				
				if (IsDefined(sqlGetData))
					
					dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDataLength)
					if (IsNotError(dbResults) && Length(dbResults.data) > 0)
						
						TotalCount = dbResults.data[1][1]
					else
						
						TotalCount = 0
					end
					
					countPage = Math.Round(TotalCount/limit)
					if (countPage*limit < TotalCount)
						
						countPage +=1
					end
				end
				
				if (onlyPageData == undefined || onlyPageData == true)
					
					if (TotalCount <= endRow)
						
						endRow = TotalCount
						startRow = (countPage - 1) * limit + 1
					end
					
					if (endRow == -1)
						endRow = TotalCount
					end
					
					sqlGetData += " AND ( rownumber between " + Str.ValueToString(startRow) + " and " + Str.ValueToString(endRow) + ") " //+ filtersSqlData
				end
				
				sqlGetData += SortSqlStrfull
			else
				
				//----------------------------------------- SIMPLY ------------------------------------------------
				sqlGetDataTotalCount = "select count(*) as totalCount from " + dictionaryTableName + " as t1"
				if (dictValue)
					
					sqlGetDataTotalCount += " right join [KPO_MDicts_Values] as t3 on t1." + currentPrimaryKey + " = t3.RecordID and t3.Value=" + Str.String(dictValue) + " "
				else
					
					sqlGetDataTotalCount += ""
				end
				
				sqlGetDataTotalCount += " where (1=1) and t1." + currentPrimaryKey + " is not null "
				if (IsDefined(IsAttribute) && (IsAttribute == '1' || IsAttribute == 1 || IsAttribute == true))
					
					sqlGetDataTotalCount += " AND showInAttr = 1"
				end
				
				if (IsDefined(IsSearch) && IsSearch == '1')
					
					sqlGetDataTotalCount += " AND showInSearch = 1"
				end
				
				sqlGetDataTotalCount += filtersSqlData
				SortSqlStr = '[' + currentPrimaryKey + "] ASC "
				if (IsDefined(sortData) && Length(sortData) > 0)
					
					SortSqlStrfull = " order by [" + sortData[1].property + "] " + sortData[1].direction
					SortSqlStr = " [" + sortData[1].property + "] " + sortData[1].direction
				else
					//set default sort
					Dynamic col
					integer ii = 1
					SortSqlStrfull = " order by "
					if (IsDefined(IsAttribute) && (IsAttribute == '1' || IsAttribute == 1 || IsAttribute == true))
						
						SortSqlStrfull += " showInAttr DESC, "
					end
					
					for col in ColumnsData.colRAWData
						
						SortSqlStrfull += " [" + col.InternalAttrName + "] ASC "
						if (ii<length(ColumnsData.colRAWData))
							SortSqlStrfull += ", "
						end
						ii+=1
					end
				end
				
				if (IsDefined(IsAttribute) && (IsAttribute == '1' || IsAttribute == 1 || IsAttribute == true) && !isEditable && !isAdmin)
					
					userG = UAPI.RightsListByID(prgCtx.USession().fSession, prgCtx.USession().fUserID)//UAPI.MembershipListByID(prgCtx.USession().fSession, prgCtx.USession().fUserID, UAPI.Any)
					if (length(userG) > 0)
						
						groupsList = {}
						for ugr in userG
							if ugr.Type in {UAPI.GROUP, UAPI.EXTERNALGROUP, UAPI.USER}
								
								groupsList = list.setAdd(groupsList, ugr.ID)
							end
						end
						
						getNoViewRecords = "select a.RecordID "
						getNoViewRecords += "from [KPO_DictsRecordsRights] a "
						getNoViewRecords += "left join ( "
						getNoViewRecords += "	select distinct DictionaryID, RecordID, RoleID "
						getNoViewRecords += "	from [KPO_DictsRecordsRights] "
						getNoViewRecords += "	where [DictionaryID] = %1 and RoleID in ( " + str.join(groupsList, ',') + " ) "
						getNoViewRecords += ") x on x.DictionaryID = a.DictionaryID and a.RecordID = x.RecordID and a.RoleID = x.RoleID "
						getNoViewRecords += "where a.[DictionaryID] = %1 "
						getNoViewRecords += "group by a.DictionaryID, a.RecordID "
						getNoViewRecords += "having isnull(max(x.RoleID), 0) = 0 "
						getNoViewRecords = str.format(getNoViewRecords, currentDictionaryID)
						db_Res = $SSCOMMON.Utils.execSQL(prgCtx, this, getNoViewRecords)
					end
				end
				sqlGetData = "WITH "
				sqlGetData += "KPO_DictsRecordsRights_tmp as ( "
				sqlGetData += "select * from KPO_DictsRecordsRights where DictionaryID = " + str.string(currentDictionaryID) + " "
	 			sqlGetData += "), "
	 			if (cascadeSql)
	 				
	 				sqlGetData += str.format("CascadeData as ( %1 ),", cascadeSql)
	 			end
				sqlGetData += dictionaryTableName + "_tmp AS "
				sqlGetData += "( "
				sqlGetData += "select * from ( "
				sqlGetData += "SELECT ROW_NUMBER() over("
				
				sqlGetData += SortSqlStrfull + " ) as rownumber, t1.* "
				if (cascadeSql)
					
					sqlGetData += "FROM CascadeData as t1 "
				else
					
					sqlGetData += "FROM " + dictionaryTableName + " as t1 "
				end
				
				if (dictValue)
					
					sqlGetData += " right join [KPO_MDicts_Values] as t3 on t1." + currentPrimaryKey + " = t3.RecordID and t3.Value=" + Str.String(dictValue) + " "
				end
				
				sqlGetData += " where ( 1 = 1 ) " + filtersSqlData
				
				if (IsDefined(db_Res) && db_Res.ok && Length(db_Res.data) > 0)
					
					sqlGetData += "and t1." + currentPrimaryKey + " not in (" + getNoViewRecords + ") "
				end
				
				if (dictValue)
					
					sqlGetData += " and t1." + currentPrimaryKey + " is not null " 
				end
				
				sqlGetData += " ) as buf_ "
				
				sqlGetData += " ) "
				
				String sqlGetDataCount = sqlGetData
				
				sqlGetAllDataRecordIDS = sqlGetData
				
				sqlGetData += "SELECT * "
				sqlGetData += "FROM " + dictionaryTableName + "_tmp "
				sqlGetData += "WHERE 1=1 "
				//
				sqlGetDataCount += "SELECT count(*) "
				sqlGetDataCount += "FROM " + dictionaryTableName + "_tmp "
				sqlGetDataCount += "WHERE 1=1 "
				
				if (IsDefined(IsAttribute) && (IsAttribute == '1' || IsAttribute == 1 || IsAttribute == true))
					
					sqlGetData += " AND showInAttr = 1"
					sqlGetDataCount += " AND showInAttr = 1"
				end
				
				if (IsDefined(IsSearch) && IsSearch == '1')
					
					sqlGetData += " AND showInSearch = 1"
					sqlGetDataCount += " AND showInSearch = 1"
				end 
				
				if (IsDefined(sqlGetData))
					dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDataCount)
					if (IsNotError(dbResults) && Length(dbResults.data) > 0)
						TotalCount = dbResults.data[1][1]
					else
						TotalCount = 0
					end
					countPage = Math.Round(TotalCount/limit)
					if (countPage*limit < TotalCount)
						countPage +=1
					end
				end
				
				if (onlyPageData == undefined || onlyPageData == true)
					
					if (TotalCount <= endRow)
						
						endRow = TotalCount
						startRow = (countPage - 1) * limit + 1
					end
					
					if (endRow == -1)
						
						endRow = TotalCount
					end
					sqlGetData += " AND (rownumber between " + Str.ValueToString(startRow) + " and " + Str.ValueToString(endRow) + ") "
				end
				
				sqlGetData += " " + SortSqlStrfull
			end
		else
			return assoc{"ok": false, "errMsg": "Request response: Can not Dictionary table name from DB."}
		end
		
		return assoc{
			"ok":true,
			"sqlGetData": sqlGetData,
			"sqlGetAllDataRecordIDS":sqlGetAllDataRecordIDS,
			"pk": currentPrimaryKey,
			"colData":colData,
			"totalCount": TotalCount,
			"dictType": dictType.type}
	end
	
	function Assoc getCurrentDictionaryData(
		Object prgCtx, \ //1
		Integer currentDictionaryID, \ //2
		Assoc dictType = undefined, \ //3
		Dynamic ColumnsData = undefined, \ //4
		Integer page = undefined, \ //5
		Integer limit = undefined, \ //6
		Dynamic filtersValueData = undefined, \ //7
		Dynamic sortData = undefined, \ //8
		Url = undefined, \ //9
		Boolean onlyPageData = undefined, \ //10
		Dynamic IsAttribute = undefined, \ //11
		Dynamic IsSearch = undefined, //12
		Dynamic dictValue = undefined, \ //13
		string cascadeSql = undefined //14
		)
		
		assoc res = .getSQLs(prgCtx,
			currentDictionaryID,
			dictType,
			ColumnsData,
			page,
			limit,
			filtersValueData,
			sortData,
			Url,
			onlyPageData,
			IsAttribute,
			IsSearch,
			dictValue,
			cascadeSql)
		assoc		retData
		dynamic		Ses = prgCtx.fDSession.fSession, item, item1, item2
		if (res.ok)
			
			assoc dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, res.sqlGetData)
			if (dbResults.ok)
				
				Integer i = 1, k = 1
				for item in dbResults.data
					
					k = 1
					for item2 in item
						
						if (Type(item2) == StringType)
							
							if (item2 == 'NULL')
								
								dbResults.data[i][k] = ''
							else
								
								dbResults.data[i][k] = item2//Web.Escape(item2)
							end
						elseif (Type(item2) == DateType)
							
							string dsting = Date.DateToString(dbResults.data[i][k] , '%Y-%m-%dT%H:%M:%S')
							dbResults.data[i][k] = dsting
						else
							
							if (item2 == 'NULL' || item2 == undefined)
								
								dbResults.data[i][k] = ''
							end
						end
						k+=1
					end
					
					for item1 in res.colData
						if (IsFeature(item, item1.InternalAttrName) && item1.InternalDataType == 'UserAndGroups')
							
							if (IsFeature(item, item1.InternalAttrName))
								
								Dynamic val = item.(item1.InternalAttrName)
								if (IsDefined(val) && Type(val) == IntegerType)
									
									Dynamic	dNode = UAPI.GetUserByID(prgCtx.USession().fSession, val)
									if IsDefined (dNode) && IsNotError(dNode)
										//item.(item1.InternalAttrName + '_DisplayAttrValue') = "<a href='" + Str.Format( '%1?func=ll&objId=%2&objAction=browse&NextUrl=', Url, val) + "' target='_blank'>" + dNode.pNAME + " </a>"
										/*
										Dynamic		v = "<a href='#' title='" + [KPODICTIONARIES.OpenObjectXLATEMsg] 
													v += " ' onclick='window.open( """ 
													v += Str.Format( '%1?func=ll&objId=%2&objAction=browse&NextUrl=', (Url!=undefined)?Url:'', val) 
													v += """, ""_blank"", ""toolbar=no, scrollbars=yes, resizable=yes, top=50, left=50, width=800, height=600"" )' >" + dNode.pNAME + " </a>"
										*/
										//item.(item1.InternalAttrName + '_DisplayAttrValue') = "---------XXXXXXXXX-----------"
									end
								end
							end
						end
						
						if (IsFeature(item, item1.InternalAttrName) && item1.InternalDataType == 'ObjectRef')
							
							if (IsFeature(item, item1.InternalAttrName))
								
								Dynamic val = item.(item1.InternalAttrName)
								if (IsDefined(val) && Type(val) == IntegerType)
									
									Dynamic	dNode = DAPI.GetNodeByID(Ses, val)
									if IsDefined (dNode) && IsNotError (dNode)
										
										Dynamic		v = "<a href='#' title='" + [KPODICTIONARIES.OpenObjectXLATEMsg] 
													v += " ' onclick='window.open( """ 
													v += Str.Format('%1?func=ll&objId=%2&objAction=browse&NextUrl=', (Url!=undefined)?Url:'', val) 
													v += """, ""_blank"", ""toolbar=no, scrollbars=yes, resizable=yes, top=50, left=50, width=800, height=600"")' >" + dNode.pNAME + " </a>"
										item.(item1.InternalAttrName + '_DisplayAttrValue') = v
									end
								end
							end
						end
					end
					i+=1
				end
				
				retData = $KPODICTIONARIES.Utils.ConvertToJSONEsc(prgCtx, dbResults.data)
				retData.rawData = dbResults
				retData.filteredDataSql = web.escape(res.sqlGetAllDataRecordIDS)//Web.Escape( "select " + currentPrimaryKey+ " as id from " + dictionaryTableName + " as t1 where ( 1=1 ) " + filtersSqlData)
				retData.outString = Str.ReplaceAll(retData.outString, ":""NULL""", ":''") 
				
				retData.currentPrimaryKey = res.pk
				retData.totalCount = res.totalCount
				return retData
			else
				
				return res
			end
		end
		
		return Assoc{"ok":false, "errMsg":"Undefined error"}
	end
	
	public function Assoc getCurrentDictionaryHeaderData(object prgCtx, Integer DictID)
		
		Assoc		retVal, dbResults
		Assoc		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		String		sqlStr
		Dynamic		dict, lang 
		
		//sqlStr		=	"select * from PMEDocs_DictNames as dn left join PMEDocs_DictionariesList as dl ON dl.ID = dn.ID where dl.ID = " + Str.ValueToString(DictID)
		
		sqlStr		=	"select attr.InternalAttrName as pK, dn.*, dl.DictType, dl.TableName from PMEDocs_DictNames as dn " + 
						"left join PMEDocs_DictionariesList as dl ON dl.ID = dn.ID " +
						"left join PMEDocs_DictionariesAttrs as attr on attr.DictId = dn.ID and attr.IsAPrimaryKey = 1 " +
						"where dl.ID = " + Str.ValueToString(DictID) + "order by attr.SortOrder asc"
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if (dbResults.ok)
			
			retVal.DictHeader = Assoc.CreateAssoc()
			for lang in installed.installedLanguages
				
				for dict in dbResults.data
					
					if (dict.languageCode == lang.langCode)
						
						retVal.DictHeader.(lang.langCode)				= Assoc.CreateAssoc()
						retVal.DictHeader.(lang.langCode).DictDescr		= dict.DictDescr
						retVal.DictHeader.(lang.langCode).languageCode	= dict.languageCode
						retVal.DictHeader.(lang.langCode).DictDescr		= dict.DictDescr
						retVal.DictHeader.(lang.langCode).TableName		= dict.TableName
						retVal.DictHeader.(lang.langCode).DictType		= dict.DictType
						retVal.DictHeader.(lang.langCode).DictName		= dict.DictName
						retVal.DictHeader.(lang.langCode).pK			= dict.pK
					end
				end
			end
			
			retVal.OK = true
		else
			
			retVal.OK = false
			retVal.errMsg = 'Error. Get dictionary list, Can`t BD read.'
		end
		
		return retVal
	end
	
	public function Assoc getCurrentDictionaryType(object prgCtx, Integer currentDictionaryID)
		
		Assoc				res, dbResults
		String				sqlGetTypeTmpl	=	"select da.refDictId, dl.TableName from PMEDocs_DictionariesAttrs as da " + \
															"left join PMEDocs_DictionariesList as dl on da.refDictId = dl.ID " + \
															"where DictId = %1 and refDictId is not NULL and InternalDataType = N'DictRef'", \
							sqlGetType	=	Str.Format(sqlGetTypeTmpl, currentDictionaryID),\
							sqlGetPrimaryKeyTmpl = "select InternalAttrName from PMEDocs_DictionariesAttrs where DictId = %1 and IsAPrimaryKey = 1", \
							sqlGetPrimaryKey = "", \
							currentPK = "TablePrimaryKey"
		List				PK
		
		res.OK	= TRUE
		res.errMsg	= ""
		
		sqlGetPrimaryKey = Str.Format(sqlGetPrimaryKeyTmpl, currentDictionaryID)
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetPrimaryKey)
		
		if (dbResults.ok && length(dbResults.data) > 0)
			
			currentPK = dbResults.data[1].InternalAttrName
			PK = List.setAdd(PK, currentPK)
		end
		
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetType)
		if (dbResults.ok && length(dbResults.data) > 0)
			
			res.type = 'compound'
			Integer k = 1, rID, len = length(dbResults.data)
			
			res.refDictId = {}
			res.refTableName = {}
			
			for (k=1; k<=len; k+=1)
				
				res.refDictId = List.setAdd(res.refDictId, dbResults.data[k].refDictId)
				res.refTableName = List.setAdd(res.refTableName, dbResults.data[k].TableName)
			end
			
			for rID in res.refDictId
				
				sqlGetPrimaryKey = Str.Format(sqlGetPrimaryKeyTmpl, rID)
				dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetPrimaryKey)
				if (dbResults.ok && length(dbResults.data) > 0)
					
					PK = {@PK, dbResults.data[1].InternalAttrName}
				end
			end
			
			if (length(PK) == 1)
				res.type = 'simple'
			end
			
			res.PK = PK
			res.currentPK = currentPK
		else
			
			res.type = 'simple'
			res.refDictId = ''
			res.PK = PK
			res.currentPK = currentPK
		end
		
		res.dictId = currentDictionaryID
		return res
	end
	
	public function Assoc SaveValueToDictionary(object prgCtx, dynamic data, string pk = undefined, integer pkValue = undefined)
		
		Assoc				dbResults
		Dynamic				recData 	= 	data,
							valuesData	=	recData[1].AttrsData, item
		Boolean				OK = true
		String				errMsg = "",valuesStr, ValuesStrData, UpdateStrData, rType = 'insert', \
							sqlGetDictTmpl = "select * from PMEDocs_DictionariesList where ID = %1", \
							sqlGetDict = "", \
							sqlInsertData = "", \
							sqlUpdateData = "", \
							dictionaryTableName = ""
		Integer				DictID, i = 1
		
		if (IsError(recData) || !IsDefined(recData))
			
			OK = FALSE
			errMsg = "Request response: Get incorrect data."
			return assoc{"OK":OK,"errMsg":errMsg}
		end 
		
		if (IsDefined(pk) && pk != '' && pk != undefined && 
			!!(pkValue) && IsDefined(pkValue) && pkValue != undefined)
			
			rType = 'update'
		end
		
		DictID = Str.StringToValue(recData[1].DictID)
		sqlGetDict = Str.Format(sqlGetDictTmpl, DictID)
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDict, true)
		if (dbResults.ok && Length(dbResults.data) > 0)
			OK = TRUE
			dictionaryTableName = dbResults.data[1].TableName
		else
			OK = FALSE
			errMsg = "Request response: Can not Dictionary table name from DB."
			return assoc{"OK":OK,"errMsg":errMsg}
		end
		
		valuesStr = "( "
		ValuesStrData = "( "
		UpdateStrData = ""
		
		for item in valuesData
			if (i > 1)
				if (valuesStr != "( ")
					valuesStr += "," 
				end
				if (ValuesStrData != "( ")
					ValuesStrData += "," 
				end
				if (UpdateStrData != "")
					UpdateStrData += ","
				end
			end
			if (!((item.attrValue) || item.attrValue == 0) || item.attrValue == 'undefined' || item.attrValue == '')
				
				item.attrValue = 'NULL'
			end
			switch item.InternalDataType
				
				case 'Integer'
					ValuesStrData += Str.String(item.attrValue)
					valuesStr += '[' + item.InternalAttrName + ']'
					//
					UpdateStrData += '[' + item.InternalAttrName + ']' + ' = ' + Str.String(item.attrValue)
				end
				
				case 'String'
					
					ValuesStrData += "N'" + Web.DecodeForURL(str.string(item.attrValue)) + "'"
					valuesStr += '[' + item.InternalAttrName + ']'
					//
					UpdateStrData += '[' + item.InternalAttrName + ']' + ' = ' + "N'" + Web.DecodeForURL(str.string(item.attrValue)) + "'"
				end
				
				case 'LongString'
					
					String _s = Str.ReplaceAll( item.attrValue, "%0A", "\n")
					item.attrValue = _s
					//
					ValuesStrData += "N'" + Web.DecodeForURL(item.attrValue) + "'"
					valuesStr += '[' + item.InternalAttrName + ']'
					//
					UpdateStrData += '[' + item.InternalAttrName + ']' + ' = ' + "N'" + Web.DecodeForURL(item.attrValue) + "'"
				end
				
				case 'UserAndGroups'
					
					if (item.attrDisplayValue == 'undefined' || item.attrDisplayValue == '')
						item.attrDisplayValue = 'NULL'
					end
					//
					ValuesStrData += str.string(item.attrValue) + ",N'" + Web.DecodeForURL(item.attrDisplayValue) + "'"
					valuesStr += '[' + item.InternalAttrName + ']' + "," + item.InternalAttrName + "_DisplayAttrValue"
					//
					UpdateStrData += '[' + item.InternalAttrName + ']' + ' = ' + str.string(item.attrValue)
					UpdateStrData += ","
					UpdateStrData += item.InternalAttrName + '_DisplayAttrValue' + ' = ' + "N'" + Web.DecodeForURL(item.attrDisplayValue) + "'"
				end
				
				case 'ObjectRef'
					
					if (item.attrDisplayValue == 'undefined' || item.attrDisplayValue == '')
						item.attrDisplayValue = 'NULL'
					end
					//
					ValuesStrData += item.attrValue + ",N'" + Web.DecodeForURL(item.attrDisplayValue) + "'"
					valuesStr += '[' + item.InternalAttrName + ']' + "," + item.InternalAttrName + "_DisplayAttrValue"
					//
					UpdateStrData += '[' + item.InternalAttrName + ']' + ' = ' + item.attrValue
					UpdateStrData += ","
					UpdateStrData += item.InternalAttrName + '_DisplayAttrValue' + ' = ' + "N'" + Web.DecodeForURL(item.attrDisplayValue) + "'"
				end
				
				case 'DictRef'
					
					ValuesStrData += str.string(item.attrValue)
					valuesStr += '[' + item.InternalAttrName + ']'
					//
					UpdateStrData += '[' + item.InternalAttrName + ']' + ' = ' + str.string(item.attrValue)
				end
				
				case 'Date'
					if (!item.attrValue || item.attrValue == 'undefined' || item.attrValue == '' || str.upper(item.attrValue) == 'NULL')
						
						item.attrValue = 'NULL'
						ValuesStrData += item.attrValue
						valuesStr += '[' + item.InternalAttrName + ']'
						UpdateStrData += '[' + item.InternalAttrName + ']' + ' = ' + item.attrValue
					else
						
						item.attrValue = Web.DecodeForURL(item.attrValue) 
						ValuesStrData += '''' + item.attrValue + ''''
						valuesStr += '[' + item.InternalAttrName + ']'
						UpdateStrData += '[' + item.InternalAttrName + ']' + ' = ''' + item.attrValue + ''''
					end
				end
			end
			i += 1
		end 
		
		valuesStr += ", showInAttr, showInSearch )"
		String ShowRecordInAttrStr = (recData[1].ShowRecordInAttr == "true" || recData[1].ShowRecordInAttr == "1")?"1":"0"
		String ShowRecordInSearchStr = (recData[1].ShowRecordInSearch == "true" || recData[1].ShowRecordInSearch == "1")?"1":"0"
		ValuesStrData += ", " + ShowRecordInAttrStr + ", " + ShowRecordInSearchStr + ")"
		
		UpdateStrData += ', showInAttr' + ' = ' + ShowRecordInAttrStr + ", "
		UpdateStrData += ' showInSearch' + ' = ' + ShowRecordInSearchStr + " "
		
		sqlInsertData = "insert into " + dictionaryTableName + " " + valuesStr + " values" + ValuesStrData
		
		if (rType == 'update')
			
			sqlUpdateData = "update [%1] SET %2 where [%3] = %4"
			sqlUpdateData = str.format(sqlUpdateData, dictionaryTableName, UpdateStrData, pk, pkValue)
		end
		//
		if (rType == 'update')
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlUpdateData, true)
			Dynamic callback, RegisterCallbacks = $KPODICTIONARIES.RecordsSubSystem.GetItems()
			for callback in RegisterCallbacks
				
				if (callback.fEnabled)
					
					callback.RecordUpdatePost(prgCtx, DictID, pkValue)
				end
			end
		else
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlInsertData, true)
		end
		
		OK = dbResults.ok
		errMsg = dbResults.errMsg
		
		return assoc{"OK":OK,"errMsg":errMsg}
	end
	
	public function assoc getDictionaryPerms(object prgCtx, integer DictID)
		
		assoc res = assoc{"see" : true, "modify" : true, "addDel" : true}
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		if (isAdmin)
			
			return res
		end
		string sqlStm = str.format(
			"with Recursive( ID, Name ) as ( " + \
			"	select k.ID, k.Name from KUAF k " + \
			"	inner join KUAFChildren c on c.ID = k.ID and c.ChildID = %1 " + \
			"	union all " + \
			"	select k.ID, k.Name from KUAFChildren c " + \
			"	join Recursive r on r.ID = c.ChildID " + \
			"	inner join KUAF k on k.ID = c.ID " + \
			") " + \
			"select distinct case when ( (select * from [shiftRight] ( p.Mask, 1 ) ) & 1 != 0 ) then 1 else 0 end [see], " + \
			"case when ( (select * from [shiftRight] ( p.Mask, 2 ) ) & 1 != 0 ) then 1 else 0 end [addDel], " + \
			"case when ( (select * from [shiftRight] ( p.Mask, 3 ) ) & 1 != 0 ) then 1 else 0 end [modify] " + \
			"from KPO_DictsPerm p " + \
			"inner join Recursive c on c.ID = p.GroupID and p.DictID = %2", prgCtx.USession().fUserID, DictID)
		assoc dbres = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, true)
		if (dbres.ok && length(dbres.data) > 0)
			
			return assoc.FromRecord(dbres.data[1])
		end
		
		res = assoc{"see" : false, "modify" : false, "addDel" : false}
		return res
	end
	
	public function boolean isMainCascadDict(object prgCtx = $SSCOMMON.Utils.getAdminPrgCtx(), integer DictID = 16)
		
		string sqlStm = str.format("select * from [KPO_MainDictsForFilters] where [PrimaryDictID]=%1", DictID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, true)
		if (res.ok && length(res.data) > 0)
			return true
		end
		return false
	end
end
