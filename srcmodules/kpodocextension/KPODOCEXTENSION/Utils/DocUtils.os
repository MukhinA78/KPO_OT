package KPODOCEXTENSION::Utils

public object DocUtils inherits KPODOCEXTENSION::KpodocextensionRoot
	
	function Assoc getDocInfoByDocCode(Object prgCtx, String docCode, Boolean useDBFieldsName = true, Boolean loadLookupData = true)
		
		string cacheKey = Str.format("DOC_INFO_%1_%2_%3", docCode, useDBFieldsName, loadLookupData) 
		assoc cacheRet = $LLIAPI.MemcachedUtil.GetValue( prgCtx, "KPOEDPM", cacheKey)
		if (cacheRet.ok == TRUE) && (cacheRet.found == TRUE) && IsDefined(cacheRet.value)
			return Str.StringToValue(cacheRet.value)
		end
		
		assoc res
		assoc status
		string query
		dynamic dbr
		
		query = "select * from KPO_EDPM_DocumentClasses where Attr_Code = :p"
		dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query, docCode)
		if(isError(dbr))
			return prgCtx.fDBConnect.checkError(dbr)
		end
		if(length(dbr) == 0)
			res.ok = false
			res.ErrMsg = Str.format("Doctype '%1' not found", docCode)
			return res
		end
		assoc templateInfo = Assoc.FromRecord(dbr[1])
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem($TypeCompoundDoc)
		DAPINODE templateNode = DAPI.getNodeByID(prgCtx.DSession().fSession,dbr[1].Attr_TemplateID)
		dynamic catList
		if templateNode.pSubType == $TypeTemplate
			catList = {
				Assoc{"DEFID":templateNode.pID}
			}
		else
			query = "select DefID, DefVerN from LLAttrData ad "+\
					"inner join DTreeCore dt on dt.DataID = ad.ID and ad.VerNum = dt.VersionNum "+\
					"where ID in (:p) "+\
					"group by DefID, DefVerN"
			dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query, templateNode.pID)
			if(isError(dbr))
				status = Assoc.CreateAssoc()
				status.ok = false
				status.errMsg = Str.format("Could not get categories for docCode '%1'. Sql error", docCode)
				return status
			end
			catList = dbr
		end
		
		dynamic r
		assoc docTypeAttrMap = Assoc.CreateAssoc()
		assoc a
		for r in catList
			dynamic t
			if templateNode.pSubType == $TypeTemplate
				t = KPODOCEXTENSION::Utils::SysUtils.getFormAttrs(prgCtx, templateNode)
			else
				t = KPODOCEXTENSION::Utils::SysUtils.getCatAttrs(prgCtx.fDBConnect.fConnection, r.defId)
			end
			if(isError(t))
				return prgCtx.fDBConnect.checkError(t)
			end
			dynamic attr
			for attr in t
				a = Assoc.CreateAssoc()
				a.NAME = (templateNode.pSubType == $TypeTemplate || !useDBFieldsName) ? attr.RAW_ATTRNAME : attr.ATTRNAME
				a.ID = attr.ATTRID
				a.CatID = r.defId
				a.AttrType = attr.ATTRTYPE
				a.CatVern = r.defVern
				if a.AttrType in {$AttrTypeDate, $AttrTypeFormattedDate, $AttrTypeLLAttrCalendarAttr, $AttrTypeDatePopup}
					a.DataType = DateType
				elseif a.AttrType in {$AttrTypeReal}
					a.DataType = RealType
				elseif a.AttrType in {$AttrTypeInteger}
					a.DataType = IntegerType
				elseif a.AttrType in {$AttrTypeBoolean}
					a.DataType = BooleanType
				elseif a.AttrType in {$AttrTypeUser, $AttrTypeUserPopup}
					a.DataType = 'user'
				elseif a.AttrType in {600, $AttrTypeDictionaryField_SS} //Dictionary 600
					a.DataType = 'dictionary'
				elseif a.AttrType in {601, $AttrTypeDictionaryStrField_SS} //Dictionary 601
					a.DataType = 'dictionary'
				else
					a.DataType = StringType
				end
				docTypeAttrMap.(a.NAME) = a
			end
		end
		
		//assoc docTypeRegMask
		dynamic key
		assoc attrDef
		if templateNode.pSubType == $TypeTemplate
			Assoc statusInfo = $Formapi.FormTemplatePkg.GetAllTemplateInfo(templateNode)
			res.formTemplateSchema = statusInfo.schema
			Assoc schema = statusInfo.schema
			for key in ASsoc.keys(docTypeAttrMap)
				a = docTypeAttrMap.(key)
				for attrDef in schema.Children
					if(attrDef.id == a.ID)
						a.isRequired = attrDef.required
						if(a.AttrType == $AttrTypeAdnLLAttrStringTable)
							status = .normalizeLookupSQL(attrDef.sql)
							a.lookupSql = status.sql
							string search = "[A-Z_a-z0-9\-.]+[ =]+@<[A-Z_a-z0-9\- ]+@>" //"<@[[A-Z_a-z0-9\-]+@]>"
							query = Pattern.Change(a.lookupSql,search, '1=1')
							if isUndefined(query)
								query = a.lookupSql
							end
							if loadLookupData
								a.lookupData = Capi.exec(prgCtx.fDBConnect.fConnection, query)
							else
								a.lookupData = Capi.exec(prgCtx.fDBConnect.fConnection, str.format("select * from (%1) where 1>2", query))
							end
							if isError(a.lookupData)
								res.ok = false
								res.errMsg = Str.format("Error getting lookup data for field '%1'",a.name)
								return res
							end
							query = Pattern.Change(attrDef.sql, search, '1=1')
							if isUndefined(query)
								query = attrDef.sql
							end
							status = .getQueryColNames(prgCtx, query)
							if(!status.ok)
								return status
							end
							assoc cols = Assoc.CreateAssoc()
							string keyStr
							integer i = 1
							for keyStr in status.colNames
								if(isUndefined(cols.(keyStr)))
									cols.(keyStr) = i
								end
								i += 1
							end
							a.lookupColumns = cols
							a.BoundedFieldElements = attrDef.BoundedFieldElements
							break
						elseif(a.AttrType == $AttrTypeStringPopup)
							dynamic vv
							a.lookupData = {}
							for vv in attrDef.validValues
								a.lookupData = {@a.lookupData,{vv}}
							end
						end
						break
					end
				end
			end 
			echo(status)
		else 
			assoc cat = llnode.NodeCategoriesGet(templateNode)
			for key in ASsoc.keys(docTypeAttrMap)
				a = docTypeAttrMap.(key)
				for attrDef in cat.AttrData.fDefinitions.({a.CatID,a.CatVern}).Children
					if(attrDef.id == a.ID)
						a.isRequired = attrDef.required
						if(a.AttrType == $AttrTypeAdnLLAttrStringTable)
							status = .normalizeLookupSQL(attrDef.sql)
							a.lookupSql = status.sql
							string search = "[A-Z_a-z0-9\-.]+[ =]+@<[A-Z_a-z0-9\- ]+@>" //"<@[[A-Z_a-z0-9\-]+@]>"
							query = Pattern.Change(a.lookupSql, search, '1=1')
							if isUndefined(query)
								query = a.lookupSql
							end
							if loadLookupData
								a.lookupData = Capi.exec(prgCtx.fDBConnect.fConnection, query)
							else
								a.lookupData = Capi.exec(prgCtx.fDBConnect.fConnection, str.format("select * from (%1) where 1>2", query))
							end
							if isError(a.lookupData)
								res.ok = false
								res.errMsg = Str.format("Error getting lookup data for field '%1'",a.name)
								return res
							end
							query = Pattern.Change(attrDef.sql,search, '1=1')
							if isUndefined(query)
								query = attrDef.sql
							end
							status = .getQueryColNames(prgCtx, query)
							if(!status.ok)
								return status
							end
							assoc cols = Assoc.CreateAssoc();
							string keyStr
							integer i = 1
							for keyStr in status.colNames
								if(isUndefined(cols.(keyStr)))
									cols.(keyStr) = i
								end
								i += 1
							end
							a.lookupColumns = cols
							a.BoundedFieldElements = attrDef.BoundedFieldElements
							break
						elseif a.AttrType in {600, $AttrTypeDictionaryField_SS} //Dictionary 600
							a.AttrDef = attrDef
						elseif a.AttrType in {601, $AttrTypeDictionaryStrField_SS} //Dictionary 601
							a.AttrDef = attrDef
						elseif(a.AttrType == $AttrTypeStringPopup)
							dynamic vv
							a.lookupData = {}
							for vv in attrDef.validValues
								a.lookupData = {@a.lookupData,{vv}}
							end
						end
					end
					// Get registration number mask
					/*
					if attrDef.DisplayName == [KPODOCEXTENSION_ATTRNAME.CompleteNumber] and attrDef.Type == $PAWDATTRIBUTES_String_System_Name_Attr
						dynamic maskRule = Web.FromJSON(attrDef.Rule)
						if IsUndefined(maskRule)
							maskRule = {}
						end
						assoc maskScheme
						dynamic ruleRec, mapRec
						for ruleRec in maskRule
							for mapRec in docTypeAttrMap
								if mapRec.CatID == ruleRec.categoryId and mapRec.ID == ruleRec.attributeId
									maskScheme.(ruleRec.key) = mapRec.NAME
								end
							end
						end
						docTypeRegMask.maskScheme = maskScheme
						docTypeRegMask.maskTemplate = attrDef.Template
					end */
				end
			end
		end
		res.ok = true
		res.docTypeAttrMap = docTypeAttrMap
		res.catList = catList
		res.templateInfo = templateInfo
		cacheRet = $LLIAPI.MemcachedUtil.SetValue(prgCtx, "KPOEDPM", cacheKey, Str.ValueToString(res), 0)
		if(!cacheRet.ok)
			echo("Memcached Error: ",cacheRet)
		end
		return res
	end
	
	function Assoc normalizeLookupSQL(String query)
		Assoc res
		String templateLC=Str.lower(query)
		Integer fi = Str.locate(templateLC,'from')
		Integer si = Str.locate(templateLC,'select')
		Integer di = Str.locate(templateLC[:30],'distinct')
		Integer s = (di > 0) ? di+8 : si+6
		List fields = Str.elements(query[s:fi-1], ',')
		String fstr = ' '
		Integer i = 0
		String ts
		String c = ''
		for ts in fields
			List l = Str.elements(Str.trim(ts),' ')
			String f = l[1]
			if(f[-1] == '.')
				f += l[2]
			end
			fstr += Str.format('%3%1 f%2', f, i, c)
			i += 1
			c = ','
		end
		echo(fstr)
		String resSql = query[1:s] + fstr + ' ' + query[fi:]
		res.ok = true
		res.sql = resSql 
		return res
	end
	
	function Assoc getQueryColNames(Object prgCtx, String query)
		Assoc res
		Dynamic dbConnect = prgCtx.fDBConnect
		String ReportSourceSQL = query
		Dynamic cursor = $LLIApi.DbCursor.New(dbConnect, ReportSourceSQL, {},0, 25, FALSE)
		if isError(cursor)
			res.ok = false
			res.errMsg = Str.format("Error getting filed names for sql:%1", query)
			return res
		end
		Dynamic item
		List colNames
		item = cursor.Fetch()
		if IsNotError(item)
			colNames = RecArray.FieldNames(item)
		end	
		cursor.Delete() 
		res.ok=true
		res.colNames=colNames
		return res
	end
	
	// Replace template tags by format [T_NAME]
	//
	function String replaceTags(String template, Dynamic data, Assoc attrs = Assoc.CreateAssoc(), Object prgCtx = undefined)
		
		Assoc status
		String search = "<@[[A-Z_a-z 0-9\-%:]+@]>"
		PatFind finder = Pattern.CompileFind( search )
		List r = Pattern.Find( template, finder )
		
		while IsDefined(r)
			Echo(r)
			String attrName = r[3][2:-2]
			String attrExtaField
			List l = Str.elements(attrName,"-")
			Dynamic val
			
			//1. [AttrName::Date::%Y]
			if isDefined(Str.LocateI(attrName, "::Date::"))
				List dateList
				Date dateVal
				attrName = Str.ReplaceAll(attrName, '::', ';')
				dateList = Str.Elements(attrName, ';')
				attrName = dateList[1]
				val = data.(attrName)
				if Length(dateList) == 3
					if(type(val) == StringType)
						Integer intDate = Str.StringToInteger(val)
						if(isDefined(intDate))
							Date d = .getDateFromInteger(intDate)
							if(isDefined(d))
								val = Date.DateToString(d, $Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
							end
						end
					elseif(type(val)==DateType)
						val = Date.DateToString(val, $Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
					end
					dateVal = Date.StringToDate(val, $Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
					if isDefined(dateVal)
						val = Date.DateToString(dateVal, dateList[3])
					end
				end
			
			//2. [AttrName-Description]
			elseif(length(l)>1)
				attrName = l[1]
				val = data.(attrName)
				attrExtaField = l[2]
				Assoc attr = attrs.(attrName)
				if isDefined(attr.lookupSQL)
					if(isUndefined(prgCtx))
						assoc p = KPODOCEXTENSION::Utils::SysUtils.getAdminPrgCtx()
						if !p.ok
							echoError(p)
							return 'ERROR'
						end
						prgCtx = p.prgCtx
					end
					status = .getLookupAttrStringByValue(prgCtx, val, attr, data)
					if !status.ok
						echoError(status)
						return 'ERROR'
					end
					attr.lookupData = status.lookupData
				end
				if(isDefined(attr)&&isDefined(attr.lookupData))
					dynamic d
					for d in attr.lookupData
						if Str.String(d[1]) == val
							val = d[attr.lookupColumns.(attrExtaField)]
							break
						end
					end
				end
				if isDefined(attr.AttrDef) and (attr.DataType == 'dictionary')
					
					dynamic dictVal = data.(attrName)
					if IsDefined(dictVal) and Type(dictVal) == StringType // dictVal - is record attribute value
						status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordGidByFirstAttr(
							prgCtx, 
							attr.AttrDef.DictionaryID, 
							attr.AttrDef.DictionaryTableName, 
							attr.AttrDef.CurrentPrimaryKey, 
							dictVal
						)
						if !status.ok
							echoError(status)
							return 'ERROR'
						end
						dictVal = status.value
					end
					if IsDefined(dictVal) and Type(dictVal) == IntegerType // dictVal - is record global ID
						status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(
							prgCtx, 
							attrExtaField, 
							attr.AttrDef.DictionaryTableName, 
							attr.AttrDef.CurrentPrimaryKey, 
							dictVal
						)
						if !status.ok
							echoError(status)
							return 'ERROR'
						end
						val = status.value
					else
						val = Str.ValueToString(data.(attrName))
						val = Str.ReplaceAll(val, "'", "")
					end
				
				end
			
			//3. [AttrName]
			else
				val = data.(attrName)
			end
			
			if(isDefined(val))
				template = Str.ReplaceAll(template, r[3], Str.format("%1",val))
			else
				template = Str.ReplaceAll(template, r[3], "")
			end
			
			r = Pattern.Find(template, finder)
		end
		
		return template
	end
	
	function Assoc getLookupAttrStringByValue(Object prgCtx, Dynamic val, Assoc attr, Dynamic data)
		Assoc res
		String template=attr.lookupSql
		String search ="@<[A-Z_a-z0-9\-]+@>"
		PatFind finder = Pattern.CompileFind( search )
		List r = Pattern.Find( template, finder )
		while IsDefined(r)
			Echo(r)
			String attrName = r[3][2:-2]
			Dynamic replaceVal
			replaceVal = data.(attrName)
			if isDefined(val)
				template = Str.ReplaceAll(template, r[3], Str.format("'%1'", replaceVal))
			else
				template = Str.ReplaceAll(template, r[3], "''")
			end
			r = Pattern.Find(template, finder)
		end
		String query = Str.format("select * from (%1) where %2='%3'",template,'f0', val)
		res.lookupData = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if isError(res.lookupData)
			res.ok = false
			res.errMsg = Str.format("Error executing sql: %1", query)
			return res
		end
		res.ok = true
		return res
	end
	
	function Date getDateFromInteger(Integer d)
		
		return Date.TimeInteger(Date.DateInteger(Date.now(), d+115858), 0)
	end
	
	function Assoc createFoldersByPath(Object prgCtx, DAPINODE root, String path, Boolean doNotCreateNew = false)
		Assoc res, status
		List pathNodes = {root}
		List pathNames = Str.elements(path, ':')
		String fName
		DAPINODE leafNode
		for fName in pathNames
			fName = Str.Trim(fName)
			if fName == ''
				res.ok = false
				res.errMsg = "Empty folder name in path"
				return res
			end
			status = .getNodeByName(prgCtx, fName, pathNodes[length(pathNodes)])
			if(!status.ok)
				return status
			end
			if isDefined(status.node)
				leafNode = status.node
				pathNodes = {@pathNodes,status.node}
			else
				if (doNotCreateNew)
					res.ok = false
					res.errMsg = str.format("Folder %1 not found",fName)
					return res
				end
				status = .createFolder(prgctx, fName, pathNodes[length(pathNodes)], "")
				if(!status.ok)
					return status
				end
				leafNode = status.node
				pathNodes = {@pathNodes,status.node}
				
			end
		end
		
		res.ok = true
		res.pathNodes = pathNodes
		res.leafNode = leafNode
		return res
	end
	
	function Assoc getNodeByName(Object prgctx, String name, DAPINODE parent = undefined)
		
		assoc res
		string query = 'select DataID from DTree where ParentID = :p and lower(Name) = lower(:p) and OwnerID = :p'
		dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query, parent.pId, name, parent.pVolumeID)
		if(isError(dbr))
			return prgCtx.fDBConnect.checkError(dbr)
		end
		if(length(dbr)==0)
			res.ok = true
			return res
		end
		
		DAPINODE n = DAPI.getNodeByID(prgCtx.DSession().fSession,dbr[1].DataID)
		if(isError(n))
			return prgCtx.DSession().checkError(n)
		end
		
		res.ok = true
		res.node = n
		return res
	end
	
	public function Assoc createFolder(Object prgCtx, String name, DAPINODE parentNode, String description)
		
		return .createNode(prgCtx, $TypeFolder, name, parentNode, description)
	end
	
	public function Assoc createNode(Object prgCtx, Integer subType, String name, DAPINODE parentNode, String description = "")
		
		assoc res
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem(subType)
		if IsError(llNode) or IsUndefined(llNode)
			res.ok = false
			res.errMsg = Str.Format('Failed to get llnode subsystem by %1', subType)
		end
		res = llNode.NodeAlloc(parentNode, name)
		if !res.ok
			return res
		end
		dapinode node = res.node
		node.pComment = description
		res = llNode.NodeCreate(node, parentNode)
		return res
	end
	
	function assoc getAttrValuesMap(list attrNames, list values, assoc docTypeAttrMap = Assoc.CreateAssoc())
		
		assoc res
		integer i
		assoc attr
		dynamic val
		for(i=1; i<=length(attrNames); i+=1)
			attr = docTypeAttrMap.(attrNames[i])
			if isDefined(attr) && attr.DataType == DateType
				val = values[i]
				/*
				if (type(val) == DateType)
					
				elseif(isDefined(val) && val != '')
					date d = Date.StringToDate(val, "%d-%b-%Y")
					if isUndefined(d)
						integer x = Str.StringToInteger(val)
						if isUndefined(x)
							d = undefined
						else
							d = .getDateFromInteger(x)
							values[i] = Date.DateToString(d, "%d-%b-%Y")
						end
					end
					val = d
				else
					val = undefined
				end
				*/
				res.(attrNames[i]) = val
			else
				res.(attrNames[i]) = values[i]
			end
		end
		return res
	end
	
	function assoc reserveDocNumbersByCsv(Object prgCtx, String filePath)
		
		assoc res
		assoc status
		object fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
		 
		status = fileReader.openFile(filePath)
		if(!status.ok)
			return status
		end
		
		status = fileReader.readNextRow()
		if(!status.ok)
			return status
		end
		if isUndefined(status.row)
			res.ok = false
			res.errMsg = 'Empty File'
			return res
		end
		List l = status.row
		String docType = l[1]
		status = .getDocInfoByDocCode(prgCtx, docType, false, false)
		if(!status.ok)
			return status
		end 
		assoc docTypeInfo = status
		assoc docTypeAttrMap = status.docTypeAttrMap
		dynamic docCatList = status.catList
		assoc templateInfo = status.templateInfo
		integer parentId = templateInfo.Attr_RootID
		DAPINODE parentNode = DAPI.getNodeByID(prgCtx.DSession().fSession, parentId)
		if(isError(parentNode))
			return prgCtx.DSession().checkError(parentNode)
		end
		DAPINODE templateNode = DAPI.getNodeByID(prgCtx.DSession().fSession, docTypeInfo.templateInfo.Attr_TemplateID)
		if(isError(parentNode))
			return prgCtx.DSession().checkError(parentNode)
		end	
		status = fileReader.readNextRow()
		if(!status.ok)
			fileReader.closeFile()
			return status
		end
		if isUndefined(status.row) 
			res.ok = false
			res.errMsg = 'Empty File'
			fileReader.closeFile()
			return res
		end
		
		list recordAttrNames = status.row
		integer row = 3
		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem($TypeCompoundDoc)
		status = fileReader.readNextRow()
		if(!status.ok)
			fileReader.closeFile()
			return status
		end
		
		DAPINODE newNode
		list processStatus = {}
		boolean ok
		while(isDefined(status.row))
			
			Capi.StartTransaction(prgCtx.fDBConnect.fConnection)
			ok = true
			l = status.row
			
			assoc rec = .getAttrValuesMap(recordAttrNames, l, docTypeAttrMap)
			processStatus = {@processStatus,rec}
			
			if(ok)
				status = .processADNBoundedFields(prgCtx,rec,docTypeAttrMap)
				if !status.ok
					ok = false
					rec.status = status
				end
			end
			
			if ok
				status = .checkAttrData(prgCtx, rec, docTypeAttrMap)
				if(!status.ok)
					ok = false
					rec.status = status
				elseif !status.isFilledRequiredFields
					ok = false
					rec.status = Assoc.CreateAssoc()
					rec.status.ok = false
					rec.status.errMsg = Str.format("You must fill all required attributes")
				end
			end
			
			if(ok && (isDefined(rec.Revision) && rec.Revision != '-01') && (isUnDefined(rec.("Revision Date")) || 
					(type(rec.("Revision Date")) == StringType && Str.trim(rec.("Revision Date")) == "")))
				ok = false
				rec.status = Assoc.createAssoc()
				rec.status.ok = false
				rec.status.errMsg = Str.format('You should fill "Revision Date"')
			end
			
			if ok
				// new version of creation should be apply
				dynamic result
				record r
				if IsNotError(llNode) and IsDefined(llNode)
					result = llNode.NodeAlloc(parentNode, rec.Title)
					if result.ok
						DAPINODE n = result.node
						string sqlStmt = "select ID from Nickname where Nickname = :p"
						result = CAPI.Exec( prgCtx.fDBConnect.fConnection, sqlStmt,docType)
						if IsError(result)
							status = Assoc.CreateAssoc() 
							status.ok = false
							status.ErrMsg = Str.format("Could nod get classification id by nickname '%1'. Sql error.", docType)
							rec.status = status
							ok = false
						elseif Length(result) == 0
							status = Assoc.CreateAssoc() 
							status.ok = false
							status.ErrMsg = Str.format("Could nod find classification id by nickname '%1'. ", docType)
							rec.status = status
							ok = false
						end
						if ok
							Integer classId = result[1].ID
							Assoc createInfo = Assoc.CreateAssoc() 
							Assoc document1CreateAssoc = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._SubclassGetDocument1CreateAssoc(prgCtx, parentNode, templateNode, classId, rec.Title)
							createInfo.request = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._NewRequestAssoc(prgCtx, parentNode, templateNode, classId, rec.Title, "")
							createInfo.request.document1Create = document1CreateAssoc
							sqlStmt = "select CID from LLClassify where ID = :p and Status = 'accepted'"
							result = CAPI.Exec( prgCtx.fDBConnect.fConnection, sqlStmt, templateNode.pID)
							if IsError(result)
								status = Assoc.CreateAssoc() 
								status.ok = false
								status.ErrMsg = Str.format("Could nod get classifications for template %1. Sql error.", templateNode.pID)
								rec.status = status
								ok = false
							else
								list s 
								for r in result
									s = List.SetAdd(s, r.CID)
								end
								createInfo.request.class_ID_List = Str.Format('%1', s)
							end
							frame attrData = $LLIApi.AttrData.New(prgCtx,parentNode.pId, 0)
							for r in docCatList
								status=attrData.AttrGroupAdd(r.defId,r.defvern)
								if(!status.ok)
									rec.status=status
									ok = false
								end
							end
							if ok
								status = .setDocCategoriesByCsvData(prgCtx, n, docTypeAttrMap, rec, attrData)
								if !status.ok
									ok=false
									rec.status=status
								end
								if ok
									createInfo.request.categoryFrame = attrData
									createInfo.AttrDataObj = attrData
									status = llNode.nodeCreate(n, parentNode, createInfo)
									if(!status.ok)
										if(Str.LocateI(status.errMsg, 'Could not move the node.') > 0)
											status.errMsg = Str.ReplaceAll(status.errMsg, 'Failed kpo automatic positioning: Could not move the node. ', '')	
										end
										rec.status = status
										ok = false
										newNode = undefined
									else
										newNode = status.node
									end
									rec.docNode=newNode
								end
							end
							
						end
					end
				end
			end
			
			if(ok)
				Capi.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.COMMIT)
			else
				Capi.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK)
			end
			
			if(ok)
				rec.status = Assoc.CreateAssoc()
				rec.status.ok = true
				//rec.DOCUMENT_NUMBER = numberStatus.Number
			end
			
			row += 1
			status = fileReader.readNextRow()
			if(!status.ok)
				fileReader.closeFile()
				return status
			end
		end
		
		fileReader.closeFile()
		res.ok = true
		res.attrs = recordAttrNames
		res.processStatus = processStatus
		return res
	end
	
	
	function Assoc processADNBoundedFields(Object prgCtx, Assoc data, Assoc docTypeAttrMap)
		
		assoc res
		dynamic key
		for key in Assoc.keys(docTypeAttrMap)
			
			assoc attr = docTypeAttrMap.(key)
			dynamic val = data.(key)
			if(isUndefined(val) || (type(val) == StringType && Str.trim(val) == ''))
				continue
			end
			
			// 1.
			if(isDefined(val) && isDefined(attr.lookupData) && isDefined(attr.BoundedFieldElements) && length(attr.BoundedFieldElements) > 0)
				dynamic d
				for d in attr.lookupData
					if Str.String(d[1])==val
						record bf
						for bf in attr.BoundedFieldElements
							list bfl = Str.elements(bf.value, ':')
							string bfName = bfl[1]
							integer bfIndex = Str.StringToInteger(Str.replace(bfl[2], "|", ""))
							if(isUndefined(data.(bfName)) && data.(bfName) != '')
								data.(bfName) = d[bfIndex]
							end
						end
						break
					end
				end
				
			end
			
			// 2.
			if (attr.DataType=='dictionary')
				/*
				dynamic attrDef=attr.AttrDef
			    //getRecordGlobalID
				dynamic status=SSDICTIONARIES::Root::DictionaryUtils.GetRecordGlobalIDByValue(prgCtx,attrDef.DictionaryTableName,val)
				if(!status.ok)
					return status
				end
				Integer recordGlobalID=status.recordGlobalID
				//get dependencies
				status=$SSDICTIONARIES.DependencyUtils.GetDependencyRecs(prgCtx, attr.CatID, attr.ID)
				if(!status.ok)
					return status
				end
				RecArray deps=status.value
				Record dep
				for dep in deps
					Integer targerAttrID=dep.TARGET_ATTR_ID
					if(isUndefined(targerAttrID))
						continue
					end
					String stmt=dep.query
					if(isUndefined(stmt))
						continue
					end
					stmt=Str.format(stmt,recordGlobalID)
					Dynamic recs = CAPI.Exec(prgCtx.fDBConnect.fConnection, stmt)
					if IsError(recs)
						res.ok = FALSE
						res.errMsg = Str.Format("Error: SQL query is not executed: %1.", stmt)
						return res
					end
					if(length(recs)==0)
						continue
					end
					Dynamic depValue=recs[1][2]
					Dynamic depAttrKey
					Dynamic depAttr
					for depAttrKey in Assoc.keys(docTypeAttrMap)
						depAttr=docTypeAttrMap.(depAttrKey)
						if(attr.CatID==depAttr.CatID&&depAttr.ID==targerAttrID)
							if(isUndefined(data.(depAttrKey))||data.(depAttrKey)=='')
								data.(depAttrKey)=depValue
							end
							break
						end
					end
				end */
			end
		end
		
		res.ok = true
		return res
	end
	
	
	function Assoc getNodeByID(object PrgCtx, Integer dataID)
		assoc res
		dynamic node = DAPI.getNodeByID(prgCtx.DapiSess(),dataID)
		if(isError(node))
			res.ok = false
			res.errMsg = Error.ErrorToString(node)
			string stmt
			stmt = "select DataID from DTree where DataID=:p"
			dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection,stmt,dataID)
			if(isError(dbr))
				res.ok = false
				res.errMsg = Str.format("Error getting node by id '%1'. SQL Error. DAPI error: %2",dataID,res.errMsg)
				res.apiError = dbr
				return res
			end
			if(length(dbr)==0)
				res.ok = false
				res.isNotRegistered = true
				res.errMsg = Str.format("Document object id '%1' is not registered", dataID)
				return res
			end
		end
		res.ok = true
		res.NodeId = DataID
		res.node = node
		res.isNotRegistered = false
		return res
	end
	
	
	function Assoc getNodeByPath(object PrgCtx, Integer rootNodeId, String path)
		
		assoc res
		string query 
		string errMsg
		list pathElements = Str.elements(path, ":")
		query = "select DataID, Name from DTreeCore where ParentID in (:p,-:p) and Name = :p and Deleted = 0";
		string pathElement
		dynamic dbr
		boolean isNodeExists = true 
		integer parentNodeID = rootNodeId
		for pathElement in pathElements
			dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query, parentNodeID, parentNodeID, pathElement)
			if(isError(dbr))
				res.ok = false
				res.errMsg = Str.format("Error getting child node id of '%1', parentNodeID=%2. SQL Error", pathElement, parentNodeID)
				res.apiError = dbr
				return res
			end
			if(length(dbr)==0)
				isNodeExists = false
				errMsg = Str.format("Document '%1' is not registered", path)
				break
			end
			parentNodeId = dbr[1].DataID
		end
		DAPINODE n = Undefined
		if(isNodeExists)
			n = DAPI.getNodeByID(prgCtx.DSession().fSession, dbr[1].DataID)
			if(isError(n))
				return prgCtx.DSession().checkError(n)
			end
		end
		res.ok = isNodeExists
		res.NodeId = (length(dbr) > 0) ? dbr[1].DataID : undefined
		res.node = n
		res.lastExistedParentNodeID = parentNodeID
		res.isNotRegistered = !isNodeExists
		res.errMsg = errMsg
		return res
	end
	
	function assoc checkRevision(object prgCtx, DAPINODE docNode, string revision, boolean isSetMode)
		
		assoc res
		string query
		dynamic dbr
		
		
		if(isSetMode)
			
			//Check if historical revision exists 
			query = "select dtr.DataID, dtr.Name, dtd.DataID RevDocID /*,dtr.CreateDate Rev_CreateDate*/ "+\
				" from DTreeCore dtr "+\
				" inner join DTreeCore dtd on dtd.ParentID = dtr.DataID"+\
				" where dtr.ParentID = -:p and (dtr.Name = :p) and dtr.Deleted = 0 and dtd.Deleted = 0"+\
				" order by Name desc"
			dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query, docNode.pId, revision)
			if(isError(dbr))
				res = prgCtx.fDBConnect.checkError(dbr)
				res.ErrMsg = Error.ErrorToString(dbr)
				return res
			end
			
			if(length(dbr) > 0)
				res.revisionDocNode = DAPI.getNodeByID(prgCtx.DSession().fSession,dbr[1].RevDocID)
				if(isError(res.revisionDocNode))
					return prgCtx.DSession().checkError(res.revisionDocNode)
				end
				res.ok = true
				res.lastRevision = false
				return res
			else
				res = .getCurrentRevision(prgCtx, docNode)
				if !res.ok
					return res
				end
				if isUndefined(res.revisionCode) || res.revisionCode != revision
					res.ok = false
					res.errMsg = Str.format("Revision number '%1' for document %2 not found", revision, docNode.pName)
					return res
				end
				res.ok = true
				res.lastRevision = true
				res.revisionDocNode = docNode
				return res
			end
		
		else
			
			/*
			if Str.Spn(Str.Upper(revision), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') != 1 || length(revision) < 2
				res.ok = false
				res.errMsg = Str.format("Wrong revision number '%1': it should be in format 'X1' where 'X' - is any letter, '1'- any number", revision)
				return res
			end */
			
			res = .checkRevisionExists(prgCtx, docNode, revision)
			if(!res.ok)
				return res
			end
			if isDefined(res.isRevisionExists) && res.isRevisionExists
				res.ok = false
				res.errMsg = Str.format("Revision '%1' already exists",revision,docNode.pName)
				return res
			end
			res.ok = true
			return res
		
		end
	
		/*
		res.revisionNode = n
		res.revisionDocNode = revDoc */
		//res.ok=true
		//return res
	end
	
	function assoc checkRevisionExists(object prgCtx, DAPINODE node, string revision)
		
		assoc res
		string stmt
		dynamic dbr
		
		stmt = "select DataID, Name from DTree where ParentID = -:p and Name = :p"
		dbr = CAPI.exec(prgCtx.fDBConnect.fConnection, stmt, node.pID, revision)
		if(isError(dbr))
			echo(prgCtx.fDSession.checkError(dbr))
			res.ok = false
			res.errMsg = Str.format("Error checking historical revisions. Error: %1", Error.ErrorToString(dbr))
			return res
		end
		if(length(dbr) > 0)
			res.ok = true
			res.isRevisionExists = true
			return res
		end
		
		res.ok = true
		res.isRevisionExists = false
		return res
	end
	
	function Assoc getCurrentRevision(object prgCtx, dynamic node)
		
		assoc res
		integer nodeId
		
		if Type(node) == IntegerType
			nodeId = node
		elseif Type(node) == RecArray.RecordType
			nodeId = node.DataID
		else
			nodeId = node.pID
		end
		
		string stmt
		dynamic dbr
		
		stmt = Str.Format("select DataID, Name from DTree where OwnerID = %1 and SubType = %2 order by Major desc", nodeId, $TypeRelease)
		dbr = CAPI.exec(prgCtx.fDBConnect.fConnection, stmt)
		if isError(dbr)
			res.ok = false
			res.errMsg = Str.format("Could not get current revision for document id=%1. Error: %2", nodeID, Error.ErrorToString(dbr))
			return res
		end
		
		string revisionCode
		if length(dbr) > 0
			revisionCode = dbr[1].Name
		else
			revisionCode = undefined
		end
		
		res.ok = true
		res.revisionCode = revisionCode
		return res
	end
	
	function assoc checkAttrData(object prgCtx, assoc data, assoc docTypeAttrMap, list ignoreAttrs = {})
		
		assoc status
		assoc attr
		dynamic key
		dynamic tval
		date d
		list wrongValues = {}
		if isDefined(data.Sequence)
			tval = Str.StringToInteger(data.Sequence)
			if(isUndefined(tval))
				wrongValues = {@wrongValues,"Sequence"}
			end
		end
		if(isDefined(data.EXTRA_PERMS))
			tval=Str.elements(data.EXTRA_PERMS, ';')
			dynamic perm
			for perm in tval
				if(Str.locate(perm, '@'))
					status = .getUserIdByEmail(prgCtx, perm)
				else
					status = .getUserIdByName(prgCtx, perm)
				end
				if(!status.ok)
					wrongValues = {@wrongValues, Str.format("%1(%2)","EXTRA_PERMS", perm)}
					break
				end
			end
		end
		boolean isFilledRequiredFields = true
		for key in Assoc.keys(data)
			attr = docTypeAttrMap.(key)
			dynamic val = data.(key)
			if isDefined(attr)
				if attr.Name in ignoreAttrs
					continue
				end
			end	
			if isDefined(attr)
				isFilledRequiredFields = isFilledRequiredFields && (!attr.isRequired || (isDefined(val) && val != '' && (type(val) != StringType || str.lower(val) != 'blank')))
			end
			if isDefined(attr) && isDefined(val) && (val != '')
				if type(val) == StringType && str.lower(val) == 'blank'
					continue
				elseif(attr.dataType == DateType)
					if (type(val) == DateType)
						
					elseif(isDefined(val) && type(val) == IntegerType)
						d = .getDateFromInteger(val)
						if(isDefined(d))
							data.(key) = d
						end
					elseif(isDefined(val) && val != '')
						d = Date.StringToDate(val, $Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
						if isUndefined(d)
							integer x = Str.StringToInteger(val)
							if isUndefined(x)
								d = undefined
								wrongValues = {@wrongValues, Str.format("%1(%2)", key, val)}
							end
						end
						if(isDefined(d))
							data.(key) = d
						end
					end
				elseif(attr.dataType==IntegerType)
					tval = Str.StringToInteger(val)
					if(isUndefined(tval))
						wrongValues = {@wrongValues, Str.format("%1(%2)", key, tval)}
					end
				elseif(attr.dataType == BooleanType)
					val = true
				elseif(attr.dataType == 'user')
					//list lval = {}
					if type(val) == ListType
						//lval = val
					elseif type(val) == IntegerType
						//lval = {val}
					else
						val = Str.elements(val, ';')
						dynamic email
						for email in val
							status = .getUserIdByEmail(prgCtx,email)
							if(!status.ok)
								wrongValues = {@wrongValues, Str.format("%1(%2)", key, email)}
								break
							end
						end
					end
				elseif(attr.dataType == 'dictionary')
					
					dynamic dictVal = val
					if Type(dictVal) == StringType // dictVal - is record attribute value
						status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordGidByFirstAttr(
							prgCtx, 
							attr.AttrDef.DictionaryID, 
							attr.AttrDef.DictionaryTableName, 
							attr.AttrDef.CurrentPrimaryKey, 
							dictVal
						)
						if !status.ok or isUndefined(status.value)
							wrongValues = {@wrongValues, Str.format("%1(%2)", key, val)}
						else
							dictVal = status.value
						end
					end
					if Type(dictVal) == IntegerType // dictVal - is record global ID
						status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
							prgCtx, 
							attr.AttrDef.DictionaryTableName, 
							attr.AttrDef.CurrentPrimaryKey, 
							dictVal
						)
						if !status.ok
							wrongValues = {@wrongValues, Str.format("%1(%2)", key, val)}
						end
					end
					
				else
					/*
					if(isDefined(attr.lookupSql))
						status = .getLookupAttrStringByValue( prgCtx,val,attr, data)
						if !status.ok
							echoError(status)
							return status
						end
						attr.lookupData = status.lookupData
					end
					if(isDefined(attr.lookupData))
						boolean valueExists = false
						for tval in attr.lookupData
							if Str.String(tval[1]) == val
								valueExists = true
								break
							end
						end
						if !valueExists
							wrongValues = {@wrongValues, Str.format("%1(%2)", key, val)}
						end
					end */
				end
			end
			
		end
		
		assoc res
		if length(wrongValues) > 0
			res.ok = false
			res.errMsg = Str.format("Next attributes contain wrong values: %1", Str.Join(wrongValues, ', '))
		else
			res.ok = true
			res.isFilledRequiredFields = isFilledRequiredFields
		end
		
		return res
	end
	
	function Assoc getUserIdByEmail(Object prgCtx,String email)
		assoc res
		string stmt
		email = Str.trim(email)
		stmt = 'select ID from KUAF where Deleted=0 and MailAddress=:p'
		dynamic dbr = CAPI.exec(prgCtx.fDBConnect.fConnection, stmt, email)
		if(isError(dbr))
			return prgCtx.fDBConnect.checkError(dbr)
		end
		if(length(dbr) == 0)
			res.ok = false
			res.errMsg = Str. format("Email %1 not found", email)
			return res
		end
		res.ok = true
		res.userID = dbr[1].id
		return res
	end
	
	function Assoc getUserIdByName(Object prgCtx,String uName)
		assoc res
		string stmt
		uName = Str.trim(uName)
		stmt = 'select ID from KUAF where Deleted=0 and Name=:p'
		dynamic dbr = CAPI.exec(prgCtx.fDBConnect.fConnection, stmt,uName)
		if(isError(dbr))
			return prgCtx.fDBConnect.checkError(dbr)
		end
		if(length(dbr)==0)
			res.ok = false
			res.errMsg = Str.format("Name %1 not found", uName)
			return res
		end
		res.ok = true
		res.userID = dbr[1].id
		return res
	end
	
	function Assoc getRevisionNodesByRevisonCode(Object prgCtx, Integer docNodeId, String RevisionCode)
		
		assoc res
		assoc status
		if(isUndefined(docNodeId))
			res.ok = false
			res.errMsg = 'getRevisionNodesByRevisonCode. NodeId cannot be empty'
			return res
		end
		if isUndefined(revisionCode) || Str.trim(RevisionCode) == ''
			res.ok = false
			res.errMsg = 'getRevisionNodesByRevisonCode. Revision code cannot be empty'
			return res
		end
		
		status = .getCurrentRevision(prgCtx,docNodeId)
		if(!status.ok)
			return status
		end
		DAPINODE n
		list revisionNodes = {}
		if status.revisionCode == RevisionCode
			n = DAPI.getNodeByID(prgCTx.DapiSess(),docNodeId)
			if(isError(n))
				return prgCTx.DSession().checkError(n)
			end
			revisionNodes = {@revisionNodes, n}
		end
		
		string query
		query = "select dtr.DataID rid,dtr.Name rname,dtrn.DataID rnID,dtrn.Name rnName"+\
			" from DTreeCore dtr"+\
			" inner join DTreeCore dtrn on dtrn.ParentID=dtr.DataID and dtrn.Deleted=0"+\
			" where dtr.ParentID=-:p and dtr.Deleted=0 and dtr.Name=:p"
		dynamic dbr
		dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query, docNodeId, RevisionCode)
		if isError(dbr)
			res.ok = false
			res.errMsg = Str.format('getRevisionNodesByRevisonCode. Could not get revisions for node %1, revision code "%2". Error: sql error',docNodeId,RevisionCode)
			return res
		end
		record r
		for r in dbr
			n = DAPI.getNodeByID(prgCTx.DapiSess(), r.rnId)
			if(isError(n))
				return prgCTx.DSession().checkError(n)
			end
			revisionNodes = {@revisionNodes, n}
		end
		
		res.ok = true
		res.revisionNodes = revisionNodes
		return res
	end
	
	function Assoc checkDocumentSubclass(Object prgCtx,DAPINODE node,Assoc docType)
		
		assoc res
		integer tempateID = docType.templateInfo.Attr_TemplateID
		
		string stmt = "select distinct DefID from DTree dt inner join LLAttrData la on dt.DataID=la.ID and la.VerNum=dt.VersionNum where dt.DataID=:p" + \
			" EXCEPT " + //" minus"+\
			" select distinct DefID from DTree dt inner join LLAttrData la on dt.DataID=la.ID and la.VerNum=dt.VersionNum where dt.DataID=:p"
		
		dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection, stmt, tempateID, node.pId)
		if(isError(dbr))
			res.ok = false
			res.errMsg = Str.format('Error checking document %1(%2) subclass. Sql error',node.pName,node.pId)
			return res
		end 
		
		if(length(dbr) > 0)
			res.ok = false
			res.errMsg = Str.format('Document %1(%2) does not belong to document type "%3".',node.pName, node.pId, docType.templateInfo.Attr_Code)
			return res
		end
		
		res.ok = true
		return res
	end
	
	function assoc createDocByAttrs(object prgCtx, assoc rec, assoc docType)
		
		assoc res
		dynamic status
		record r
		boolean ok = true
		
		assoc docTypeAttrMap = docType.docTypeAttrMap
		dynamic docCatList = docType.catList
		integer parentId = docType.templateInfo.Attr_RootID
		integer templateId = docType.templateInfo.Attr_TemplateID
		
		dapinode parentNode = DAPI.getNodeByID(prgCtx.DSession().fSession, parentId) //controlled Document
		if isError(parentNode)
			return prgCtx.DSession().checkError(parentNode)
		end
		
		dapinode templateNode = DAPI.getNodeByID(prgCtx.DSession().fSession, templateId)  //compound templ
		if isError(parentNode)
			return prgCtx.DSession().checkError(parentNode)
		end
		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem($TypeCompoundDoc)
		status = llnode.NodeAlloc(parentNode, rec.Title)
		if !status.ok
			return status
		end
		dapinode n = status.node
		string sqlStmt = Str.Format("select ID from Nickname where Nickname = :p")
		status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStmt, docType.templateInfo.Attr_Code) //classification
		if IsError(status)
			status = Assoc.CreateAssoc() 
			status.ok = false
			status.ErrMsg = Str.format("Could nod get classification id by nickname '%1'. Sql error.", docType.templateInfo.Attr_Code)
			return status
		elseif Length(status) == 0
			status = Assoc.CreateAssoc() 
			status.ok = false
			status.ErrMsg = Str.format("Could nod find classification id by nickname '%1'. ", docType.templateInfo.Attr_Code)
			return status
		end
		integer classId = status[1].ID
		dapinode newDoc = undefined
		assoc createInfo = Assoc.CreateAssoc() 
		assoc document1CreateAssoc = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._SubclassGetDocument1CreateAssoc(
			prgCtx, 
			parentNode, 
			templateNode, 
			classId, 
			rec.Title
		)
		createInfo.request = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._NewRequestAssoc(
			prgCtx, 
			parentNode, 
			templateNode, 
			classId, 
			rec.Title,
			""
		)
		createInfo.request.document1Create = document1CreateAssoc
		sqlStmt = Str.Format("select CID from LLClassify where ID = :p and Status = 'accepted'")
		status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStmt, templateNode.pID) //classifications
		if IsError(status)
			status = Assoc.CreateAssoc() 
			status.ok = false
			status.ErrMsg = Str.format("Could nod get classifications for node %1. Sql error.", templateNode.pID)
			return status
		else
			list s
			for r in status
				s = List.SetAdd(s, r.CID)
			end
			createInfo.request.class_ID_List = Str.Format('%1', s)
		end
		
		frame attrData = $LLIApi.AttrData.New(prgCtx, parentNode.pId, 0) //controlled document
		for r in docCatList
			status = attrData.AttrGroupAdd(r.defId, r.defvern)
			if(!status.ok)
				return status
			end
		end
		
		// Set template values
		assoc templateCtegs = llnode.NodeCategoriesGet(templateNode)  //compound Template node
		if templateCtegs.ok
			list cat = {r.defId, r.defvern}
			if IsFeature(templateCtegs.AttrData.fData, cat)
				assoc.merge(attrData.fData.(cat), templateCtegs.AttrData.fData.(cat))
			end
		end
		
		// Set attribute values
		status = .setDocCategoriesByCsvData(prgCtx, n, docTypeAttrMap, rec, attrData)
		if !status.ok
			return status
		end
		
		// EDPM sysname generation
		assoc sysname = KPODOCEXTENSION::Utils::SysUtils.generateEdpmSystemNameByWizard(attrData.fDefinitions, attrData.fData)
		if !sysname.ok
			status = assoc{}
			status.ok = false
			status.errMsg = sysname.errMsg
			return status
		elseif IsDefined(sysname.value) and Type(sysname.value) == StringType
			n.pName = sysname.value
		end
		
		createInfo.request.categoryFrame = attrData
		createInfo.AttrDataObj = attrData
		
		// Document creating process -------------------------------------------------------------------
		//----------------------------------------------------------------------------------------------
		prgCtx.DSession().StartTrans()
		status = llNode.nodeCreate(n, parentNode, createInfo) //key moment
		if(!status.ok)
			ok = false
		else
			newDoc = status.node
		end
		
		dynamic permRights
		dynamic permRecord
		dynamic permResult
		
		// Process do not use standard permissions
		if ok && isDefined(rec.DISABLE_STD_PERMS) && Str.trim(Str.string(rec.DISABLE_STD_PERMS)) != ""
			
			permRights = DAPI.GetNodeRights(newDoc)
			if IsError(permRights)
				status = Assoc.CreateAssoc()
				status.ok = False
				status.errMsg = "Failed to reset permissions. " + Error.ErrorToString(permRights)
				ok = false
			end
			if ok
				for permRecord in permRights
					permResult = DAPI.DeleteNodeRight(newDoc, permRecord.RightID)
					if IsError(permResult)
						ok = false
						status = Assoc.CreateAssoc()
						status.ok = False
						status.errMsg =  Str.format("Failed to remove permission right ID '%1' for node id '%2'. Error: %3 ", 
							newDoc.pId, 
							permRecord.RightID, 
							Error.ErrorToString(permResult)
						)
						break
					end
				end
			end
		end
		
		//Process add extra permissions
		if ok && isDefined(rec.EXTRA_PERMS)
			list extraPerms = Str.elements(rec.EXTRA_PERMS, ';')
			dynamic email
			list allperms = {}
			for email in extraPerms
				if(Str.locate(email,'@') > 0)
					status=.getUserIdByEmail(prgCtx, email)
				else
					status=.getUserIdByName(prgCtx, email)
				end
				if(status.ok)
					assoc addEntry = Assoc.CreateAssoc()
					addEntry.Type = 3 //Add (Or Replace ACL.)
					addEntry.PermType = DAPI.PERMTYPE_ACL
					addEntry.RightID = status.userID
					addEntry.Permissions =$LLIAPI.NodeUtil.PermAssocToMask(Assoc{
							"See":true,
							"SeeContent":true
						})
					allperms = {@allperms, addEntry}
				end
			end
			
			status = llnode.NodeRightsUpdate(newDoc, allPerms)
			if !status.ok
				ok = false
			end
		end
		
		prgCtx.DSession().EndTrans(ok)
		//----------------------------------------------------------------------------------------------
		//----------------------------------------------------------------------------------------------
		
		if(!ok)
			return status
		end
		
		res.ok = true
		res.docNode = newDoc
		
		return res
	end
	
	
	function assoc makeHistoricalRevision(object prgCtx, DAPINODE docNode)
		
		assoc res
		assoc status
		object connect = prgCtx.fDBConnect.fConnection
		
		// Transaction ---------------------------------
		//----------------------------------------------
		CAPI.StartTransaction(connect)
		
		status = .getCurrentRevision(prgCtx, docNode)
		if !status.ok
			CAPI.EndTransaction(connect, CAPI.Rollback)
			return status
		end
		
		string revisionCode = status.revisionCode
		
		DAPINODE revisionNode
		status = $LLIAPI.ReleasePkg.ReleaseCreate(docNode, $TypeRelease, revisionCode)
		if !status.ok
			CAPI.EndTransaction(connect, CAPI.Rollback)
			return status
		end
		
		revisionNode = status.ReleaseNode
		CAPI.EndTransaction(connect, CAPI.Commit)
		//----------------------------------------------
		
		res.ok = true
		res.revisionNode = revisionNode
		return res
	end
	
	function Assoc setDocCategoriesByCsvData(Object prgCtx, DAPINODE node, Assoc docTypeAttrMap, Assoc data, Dynamic catInfo = undefined)
		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
		dynamic status
		dynamic categs
		if IsUndefined(catInfo)
			categs=isDefined(catInfo)?catInfo:llnode.NodeCategoriesGet(node)
		else
			if !IsFeature(catInfo, 'attrData')
				categs = Assoc.CreateAssoc()
				categs.AttrData = catInfo
			end
		end
		
		assoc attr
		dynamic key
		dynamic catKey
		string catDisplayName
		string auditAttrChangePatten = '%1.%2'
		for key in Assoc.keys(data)
			attr = docTypeAttrMap.(key);
			dynamic val = data.(key)
			if isDefined(attr) && isDefined(val) && val != ''
				dynamic cat = undefined
				dynamic catDef = undefined
				dynamic tv
				for tv in Assoc.keys(categs.AttrData.fData)
					if(tv[1]==attr.CatId)
						catDef = categs.AttrData.fDefinitions.(tv)
						cat = categs.AttrData.fData.(tv)
						cat.("NonInherit") = TRUE
						catKey = tv
						catDisplayName = catDef.DisplayName
						break
					end
				end
				if(isUndefined(catDef))
					status = Assoc.CreateAssoc()
					status.ok = false
					status.errMsg = Str.format("Category %1 not found for node %2(%3)",attr.CatId,node.pName,node.pId)
					return status
				end
				if type(val) == StringType && str.lower(val) == 'blank'
					val = undefined
				elseif(attr.AttrType == $AttrTypeDate || attr.AttrType == $AttrTypeFormattedDate || 
						attr.AttrType == $AttrTypeLLAttrCalendarAttr || attr.AttrType == $AttrTypeDatePopup)
					if (type(val) == DateType)
						
					elseif(isDefined(val) && val != '')
						date d = Date.StringToDate(val,$Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
						if isUndefined(d)
							integer x = Str.StringToInteger(val)
							if isUndefined(x)
								d = undefined
							else
								d = .getDateFromInteger(x)
								data.(key)=Date.DateToString(d,$Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
							end
						end
						val = d
					else
						val = undefined
					end
				elseif(attr.dataType == IntegerType)
					val = Str.StringToValue(val)
				elseif(attr.dataType == BooleanType)
					val = true
				elseif(attr.dataType == 'user')
					list lval = {}
					if type(val) == ListType
						lval = val
					elseif type(val) == IntegerType
						lval = {val}
					else
						val = Str.elements(val,';')
						dynamic email
						for email in val
							status = .getUserIdByEmail(prgCtx,email)
							if(status.ok)
								lval = {@lval,status.userID};
							end
							val = lval
						end
					end
				elseif(attr.dataType == 'sheet_number')
					if type(val) == ListType
						val = val[1]
					elseif type(val) == IntegerType
						val = Str.string(val)
					end
					if isDefined(catDef) && isDefined(val)
						for tv in catDef.Children
							if (tv.id == attr.id)
								while length(val) < tv.length
									val= '0' + val
								end
								break
							end
						end
					end
				elseif(attr.dataType == 'dictionary')
					if attr.AttrType == 600
						status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordGidByFirstAttr(
							prgCtx, 
							attr.AttrDef.DictionaryID, 
							attr.AttrDef.DictionaryTableName, 
							attr.AttrDef.CurrentPrimaryKey, 
							val
						)
						if(!status.ok)
							return status
						end
						integer intV = status.value
						val = intV
					end
				else
					if isDefined(catDef) && isDefined(val)
						for tv in catDef.Children
							if (tv.id == attr.id)
								if(tv.MaxRows > 1)
									val = Str.elements(val,';')
								else
									val = val
								end
								break
							end
						end
					end
				end
				//res = f.RowAdd( { {catNode.pID,catNode.pVersionNum}, { 1, 1, item.ID, i} })
				if isDefined(cat)
					tv = cat.values[1].(attr.id)
					if isDefined(tv)
						if(type(val) == ListType)
							//tv.values=val
							integer i = 0
							status = categs.AttrData.NumRows({catKey,{ 1, 1, attr.id}})
							integer numRows = status.NumRows
							for i = 1 to numRows
								status = categs.AttrData.RowRemove({catKey,{ 1, 1, attr.id,1}})
								if !status.ok
									break
								end
							end
							dynamic tempVal
							i = 0
							for tempVal in val
								i += 1
								//status=categs.AttrData.ValueSet({catKey,{ 1, 1, attr.id, 1}},val[1])
								status = categs.AttrData.RowAdd({catKey, {1, 1, attr.id,i}}, tempVal)
								if !status.ok
									break
								end
							end
						else
							//tv.values={val}
							status = categs.AttrData.ValueSet({catKey,{ 1, 1, attr.id, 1}}, val)
						end
						if(status.ok)
							status.change[1] = Str.format(auditAttrChangePatten,catDisplayName,status.change[1])
							RecArray.addRecord(categs.AttrData.fValueChanges, status.change)
						end
						if !status.ok
							status.errMsg=Str.format("Could not set attribute '%1' value. Error:%2", key,status.errMsg)
							return status
						end
					end
				end
				//categs.AttrData.fData.({attr.CatId,attr.CatVern}).values[1].(attr.id).values={val}
			end
		end
		
		if isUndefined(catInfo)
			node.pEXATT1 = Undefined
			status = llnode.NodeCategoriesUpdate(node,categs.AttrData)
		else
			status = Assoc.CreateAssoc()
			status.ok = true
		end
		
		return status
	end
	
	// excludeList - escape file names (strings)
	function Assoc deletePreviousFiles( Object prgCtx, DAPINODE fileNode, List excludeList = {})
	
		assoc status
		boolean ok = True
		string errMsg = ""
		list exclude = {}
		string s
		for s in excludeList
			exclude = {@exclude,Str.lower(s)}
		end
		
		list docsList = DAPI.ListSubNodes(fileNode)
		
		if(isError(docsList))
			return prgCtx.DSession().checkError(docsList)
		end
		
		if(length(docsList) > 0)
			
			dynamic item
			object llnode
			for item in docsList
				if Str.lower(item.pName) in exclude
					continue
				end
				llnode = $LLIAPI.LLNodeSubsystem.GetItem( item.pSubType )
				status = llnode.NodeDelete( item )
				if !status.ok
					return status
				end
			end
		end
		
		status.ok = ok
		status.errMsg = errMsg
		return status
	end
	
	function Assoc addFileToRevision(Object prgCtx, DAPINODE targetDoc, DAPINODE srcNode, Boolean move)
		
		assoc status = .getNodeByName(prgCtx, srcNode.pName, targetDoc)
		if !status.ok
			return status
		end
		if IsUndefined(status.node)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(srcNode.pSubType)
			if move
				assoc moveInfo
				moveInfo.ForcePermInherit = true
				status = llnode.NodeMove(srcNode, targetDoc, '', moveInfo)
			else
				status = llnode.NodeCopy(srcNode, targetDoc, DAPI.COPY_DST_PERMS)
			end
			if !status.ok
				return status
			end
			if DAPI.NumSubNodes(targetDoc) == 1 and targetDoc.pSubType == $TypeCompoundDoc
				dapinode fileNode = move ? srcNode : status.newNode
				if fileNode.pSubType == $TypeDocument
					$LLIAPI.LLNodeSubsystem.GetItem(fileNode.pSubType).NodeReposition(fileNode, 0)
					$LLIAPI.LLNodeSubsystem.GetItem(fileNode.pSubType).NodeRename(fileNode, targetDoc.pName)
				end
			end
		else
			status = .CopyVersion(srcNode, status.node)
			if !status.ok
				return status
			end
			if move
				DAPI.DeleteNode(srcNode)
			end
		end
		return status
	end
	
	function Assoc CopyVersion( \
			DAPINODE		srcNode, \
			DAPINODE		dstNode )
			
		Assoc			retVal
		//Dynamic			status
		DAPIVERSION		srcVersion = DAPI.GetVersion( srcNode, 0 )
		DAPIVERSION		dstVersion = DAPI.AllocVersion( CAPI.Parent( dstNode ) )
	
		retVal.OK = True
		
		if ( !IsError( srcVersion ) )
			if ( IsError( dstVersion ) )
				retVal.OK = False
				retVal.ApiError = dstVersion
				retVal.ErrMsg = Str.Format( [NCOCDOCEXTENSION.CouldNotAllocateANewVersionForObject1], dstNode.pName, Error.ErrorToString(retVal.ApiError) )
				return retVal
			end
		else
			retVal.OK = False
			retVal.ApiError = srcVersion
			retVal.ErrMsg = Str.Format( [NCOCDOCEXTENSION.CouldNotGetVersionForObject1], srcNode.pName,Error.ErrorToString(retVal.ApiError) )
			return retVal 
		end
			
		if ( retVal.OK )
			dstVersion.pNumber = dstNode.pVersionNum+1
			dstVersion.pName = Str.String(dstNode.pVersionNum+1)
			dstVersion.pVerMajor = dstNode.pVersionNum+1
			/*status = */DAPI.CopyVersion( srcVersion, dstNode, dstVersion, /*DAPI.VCOPY_NO_USERATTS||*/ DAPI.VCOPY_ADDVER,srcVersion.pProviderName)
			/*
			if IsError(status)
				retVal.OK = False
				retVal.ApiError = status
				retVal.ErrMsg = Str.Format( [NCOCDOCEXTENSION.ErrorCopyingVersionToObject1], dstNode.pName,Error.ErrorToString(retVal.ApiError) )
				return retVal
			end
			*/
		end
		
		retVal.ok = true
		return retVal
	end
	
	
	function Assoc getNodeByRegNumber(object PrgCtx, String regNumber, Dynamic subType = undefined)
		
		assoc res
		string query
		query = "select r.key1 DataID from adnids n "+\
			" inner join adnrefs r on r.ADNID=n.ADNID "+\
			" inner join DTreeCore dt on dt.Dataid=r.key1 and deleted=0%1"+\
			" where wholeid=:p";
		/*
		PROJECT_FOLDER
		AS_BUILT_FOLDER */
		if(isDefined(subType))
			query = Str.format(query,Str.format(" and subtype=%1",subType))
		else
			query = Str.format(query,"")
		end
		dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection,query,regNumber);
		if(isError(dbr))
			res.ok = false
			res.errMsg = Str.format("Error getting document by number '%1'. SQL Error", regNumber)
			res.apiError = dbr
			return res
		end
		if(length(dbr)==0)
			res.ok=false
			res.isNotRegistered = true
			res.errMsg = Str.format("Number '%1' is not registered",regNumber)
			return res
		end
		DAPINODE n=DAPI.getNodeByID(prgCtx.DSession().fSession,dbr[1].DataID)
		if(isError(n))
			return prgCtx.DSession().checkError(n)
		end
		res.ok = true
		res.NodeId = dbr[1].DataID
		res.node = n
		return res
	end
	
	function assoc getAttr_CompleteNumber(object PrgCtx, DAPINODE node, assoc categoryDefinitions = undefined, assoc categoryData = undefined)
		
		assoc rtnVal
		boolean found = false
		string completeNumber = undefined
		
		if IsDefined(node)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
			assoc categs = llnode.NodeCategoriesGet(node)
			if categs.ok
				categoryDefinitions = categs.AttrData.fDefinitions
				categoryData = categs.AttrData.fData
			end
		end
		
		if IsDefined(categoryDefinitions) and IsDefined(categoryData)
			dynamic key
			for key in assoc.Keys(categoryDefinitions)
				dynamic cat = categoryDefinitions.(key)
				dynamic attr
				for attr in cat.Children
					if attr.DisplayName == [KPODOCEXTENSION_ATTRNAME.CompleteNumber] and attr.Type == $PAWDATTRIBUTES_String_System_Name_Attr
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if IsDefined(val) and Type(val) == StringType
							completeNumber = val
						end
						found = true
						break
					end
				end
				if found
					break
				end
			end
		end
		
		rtnVal.ok = true
		rtnVal.value = completeNumber
		return rtnVal
	end
	
	function assoc getAttrsFromCAtNode(object PrgCtx, DAPINODE node, assoc categoryDefinitions = undefined, assoc categoryData = undefined)
		
		assoc rtnVal, atr
		
		if IsDefined(node)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
			assoc categs = llnode.NodeCategoriesGet(node)
			if categs.ok
				categoryDefinitions = categs.AttrData.fDefinitions
				categoryData = categs.AttrData.fData
			end
		end
		
		if IsDefined(categoryDefinitions) and IsDefined(categoryData)
			dynamic key
			for key in assoc.Keys(categoryDefinitions)
				dynamic cat = categoryDefinitions.(key)
				dynamic attr
				for attr in cat.Children
					if attr.type == 600
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if IsDefined(val)
							Assoc status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
																										prgCtx,
																										attr.DictionaryTableName, 
																										attr.CurrentPrimaryKey, 
																										val
																									)
							if (status.ok)
								if (status.value.Attr_Code == "NULL")
									atr.(attr.DisplayName) = status.value.Attr_Description
								else
									atr.(attr.DisplayName) = status.value.Attr_Code
								end
							end
						end
					else
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if IsDefined(val)
							atr.(attr.DisplayName) = val
						end
						
					end
				end
			end
		end
		
		rtnVal.ok = true
		rtnVal.data = atr
		return rtnVal
	end
	
	function assoc getAttr_SupplierNumber(object PrgCtx, DAPINODE node, assoc categoryDefinitions = undefined, assoc categoryData = undefined)
		
		assoc rtnVal
		boolean found = false
		string supplierNumber = undefined
		
		if IsDefined(node)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
			assoc categs = llnode.NodeCategoriesGet(node)
			if categs.ok
				categoryDefinitions = categs.AttrData.fDefinitions
				categoryData = categs.AttrData.fData
			end
		end
		
		if IsDefined(categoryDefinitions) and IsDefined(categoryData)
			dynamic key
			for key in assoc.Keys(categoryDefinitions)
				dynamic cat = categoryDefinitions.(key)
				dynamic attr
				for attr in cat.Children
					if attr.DisplayName == [KPODOCEXTENSION_ATTRNAME.SupplierDocnumber] //'Supplier document number'
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if IsDefined(val) and Type(val) == StringType
							supplierNumber = val
						end
						found = true
						break
					end
				end
				if found
					break
				end
			end
		end
		
		rtnVal.ok = true
		rtnVal.value = supplierNumber
		return rtnVal
	end
	
	function assoc getAttr_DocTitleEn (object PrgCtx, DAPINODE node, assoc categoryDefinitions = undefined, assoc categoryData = undefined)
		
		////
		//created by DemenAl 20.02.2023
		////
		
		assoc rtnVal
		boolean found = false
		string supplierNumber = undefined
		
		if IsDefined(node)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
			assoc categs = llnode.NodeCategoriesGet(node)
			if categs.ok
				categoryDefinitions = categs.AttrData.fDefinitions
				categoryData = categs.AttrData.fData
			end
		end
		
		if IsDefined(categoryDefinitions) and IsDefined(categoryData)
			dynamic key
			for key in assoc.Keys(categoryDefinitions)
				dynamic cat = categoryDefinitions.(key)
				dynamic attr
				for attr in cat.Children
					if attr.DisplayName == [KPODOCEXTENSION_ATTRNAME.DocTitleEn] //'Title (English)'
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if IsDefined(val) and Type(val) == StringType
							supplierNumber = val
						end
						found = true
						break
					end
				end
				if found
					break
				end
			end
		end
		
		rtnVal.ok = true
		rtnVal.value = supplierNumber
		return rtnVal
	end
	
	function assoc getAttr_ProjectName(object prgCtx, DAPINODE node, assoc categoryDefinitions = undefined, assoc categoryData = undefined)
		
		////
		//created by DemenAl 20.02.2023
		////
		
		assoc rtnVal
		boolean found = false
		string revision = undefined
		string attr_ProjectName = undefined
	
		
		if IsDefined(node)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
			assoc categs = llnode.NodeCategoriesGet(node)
			if categs.ok
				categoryDefinitions = categs.AttrData.fDefinitions
				categoryData = categs.AttrData.fData
			end
		end
		
		if IsDefined(categoryDefinitions) and IsDefined(categoryData)
			dynamic key
			for key in assoc.Keys(categoryDefinitions)
				dynamic cat = categoryDefinitions.(key)
				dynamic attr
				for attr in cat.Children
					if attr.DisplayName == [KPODOCEXTENSION_ATTRNAME.ProjectName] //'Project Name'
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if attr.Type == 600 and IsDefined(val) and Type(val) == IntegerType
							assoc res = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
								prgCtx, 
								attr.DictionaryTableName, 
								attr.CurrentPrimaryKey, 
								val
							)
							if !res.ok
								rtnVal.ok = false
								rtnVal.errMsg = res.errMsg
								return rtnVal
							end
							if not IsFeature(res.value, 'Attr_Description') or IsUndefined(res.value.Attr_Description)
								rtnVal.ok = false
								rtnVal.errMsg = 'Failed to get dictionary Project Name'
								return rtnVal
							end
							attr_ProjectName = res.value.Attr_Description
						end
						if IsDefined(attr_ProjectName)
							found = true
							break
						end
					end
				
				end
				if found
					break
				end
			end
		end
		
		if IsDefined(attr_ProjectName)
			revision = attr_ProjectName
		end
		
		rtnVal.ok = true
		rtnVal.value = revision
		rtnVal.attr_ProjectName = attr_ProjectName
		
		return rtnVal
	end
	
	function assoc getAttr_SequenceNumber(object PrgCtx, DAPINODE node, assoc categoryDefinitions = undefined, assoc categoryData = undefined)
		
		assoc rtnVal
		boolean found = false
		string number = undefined
		
		if IsDefined(node)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
			assoc categs = llnode.NodeCategoriesGet(node)
			if categs.ok
				categoryDefinitions = categs.AttrData.fDefinitions
				categoryData = categs.AttrData.fData
			end
		end
		
		if IsDefined(categoryDefinitions) and IsDefined(categoryData)
			dynamic key
			for key in assoc.Keys(categoryDefinitions)
				dynamic cat = categoryDefinitions.(key)
				dynamic attr
				for attr in cat.Children
					if attr.DisplayName == [KPODOCEXTENSION_ATTRNAME.SequenceNumber] //'Sequence Number'
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if IsDefined(val) and Type(val) == StringType
							number = val
						end
						found = true
						break
					end
				end
				if found
					break
				end
			end
		end
		
		rtnVal.ok = true
		rtnVal.value = number
		return rtnVal
	end
	
	function assoc getAttr_Revision(object prgCtx, DAPINODE node, assoc categoryDefinitions = undefined, assoc categoryData = undefined)
		
		assoc rtnVal
		boolean found = false
		string revision = undefined
		string attr_Revision = undefined
		integer attr_RevisionNumber = undefined
		
		if IsDefined(node)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
			assoc categs = llnode.NodeCategoriesGet(node)
			if categs.ok
				categoryDefinitions = categs.AttrData.fDefinitions
				categoryData = categs.AttrData.fData
			end
		end
		
		if IsDefined(categoryDefinitions) and IsDefined(categoryData)
			dynamic key
			for key in assoc.Keys(categoryDefinitions)
				dynamic cat = categoryDefinitions.(key)
				dynamic attr
				for attr in cat.Children
					if attr.DisplayName == [KPODOCEXTENSION_ATTRNAME.Revision] //'Revision'
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if attr.Type == $AttrTypeStringField
							if IsDefined(val) and Type(val) == StringType
								attr_Revision = val
							end
							found = true
							break
						end
						if attr.Type == 600 and IsDefined(val) and Type(val) == IntegerType
							assoc res = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
								prgCtx, 
								attr.DictionaryTableName, 
								attr.CurrentPrimaryKey, 
								val
							)
							if !res.ok
								rtnVal.ok = false
								rtnVal.errMsg = res.errMsg
								return rtnVal
							end
							if not IsFeature(res.value, 'Attr_Code') or IsUndefined(res.value.Attr_Code)
								rtnVal.ok = false
								rtnVal.errMsg = 'Failed to get dictionary revision code'
								return rtnVal
							end
							attr_Revision = res.value.Attr_Code
						end
						if IsDefined(attr_RevisionNumber)
							found = true
							break
						end
					end
					if attr.DisplayName == [KPODOCEXTENSION_ATTRNAME.RevisionNumber] //'Revision Number'
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if IsDefined(val) and Type(val) == IntegerType
							attr_RevisionNumber = val
						end
						if IsDefined(attr_Revision)
							found = true
							break
						end
					end
				end
				if found
					break
				end
			end
		end
		
		if IsDefined(attr_Revision)
			revision = attr_Revision
			if IsDefined(revision) and IsDefined(attr_RevisionNumber)
				revision += Str.ValueToString(attr_RevisionNumber)
			end
		end
		
		rtnVal.ok = true
		rtnVal.value = revision
		rtnVal.attr_Revision = attr_Revision
		rtnVal.attr_RevisionNumber = attr_RevisionNumber
		return rtnVal
	end
	
	function assoc getAttrValues(object prgCtx, list attrNames, DAPINODE node, assoc categoryDefinitions = undefined, assoc categoryData = undefined)
		
		assoc rtnVal, resVal
		integer numberFound = 0
		
		if IsDefined(node)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
			assoc categs = llnode.NodeCategoriesGet(node)
			if categs.ok
				categoryDefinitions = categs.AttrData.fDefinitions
				categoryData = categs.AttrData.fData
			end
		end
		
		if IsDefined(categoryDefinitions) and IsDefined(categoryData)
			dynamic key
			for key in assoc.Keys(categoryDefinitions)
				dynamic cat = categoryDefinitions.(key)
				dynamic attr
				for attr in cat.Children
					if attr.DisplayName in attrNames
						dynamic val = categoryData.(key).Values[1].(attr.ID).Values[1]
						if attr.Type == 600
							assoc res = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDisplayValue(
								prgCtx, 
								attr.DictionaryID, 
								attr.DictionaryTableName, 
								attr.CurrentPrimaryKey,
								val
							)
							if !res.ok
								val = 'err'
							end
							val = res.value
						end
						resVal.(attr.DisplayName) = val
						numberFound += 1
					end
					if numberFound == Length(attrNames)
						break
					end
				end
				if numberFound == Length(attrNames)
					break
				end
			end
		end
		
		rtnVal.ok = true
		rtnVal.value = resVal
		return rtnVal
	end
	
	function assoc generateCoverSheet(object prgCtx, DAPINODE node)
		
		dynamic status
		assoc retVal
		
		// Get node attributes
		list attrNames = {
			"Supplier Name",
			"Title (English)",
			"Title (Russian)",
			"Supplier Document Number",
			"Supplier Revision Number",
			"Discipline",
			"Category Code",
			"Equipment (s)",
			"Revision",
			"Complete Number",
			"Project Name Ru",
			"Project Name",
			"Supplier Transmittal Number"
		}
		assoc res = .getAttrValues(prgCtx, attrNames, node)
		if !res.ok
			retVal.ok = false
			retVal.errMsg = 'Failed to get node attribites'
			return retVal
		end
		assoc attrValues = res.value
		
		// Get cover sheet template
		res = NICKNAME::NicknameUtils.FindNode(prgCtx, 'COVERSHEET_TEMPLATE')
		if !res.ok
			retVal.ok = false
			retVal.errMsg = 'Failed to get cover sheet template'
			return retVal
		end
		DAPINODE fileTemplate = res.Node
		DAPIVERSION currVers = DAPI.GetVersion(fileTemplate, DAPI.VERSION_GET_CURRENT)
		if IsError(currVers)
			retVal.ok = false
			retVal.errMsg = 'Failed to get cover sheet template current version'
			return retVal
		end
		
		// Run excel utils
		string uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		string filePath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
		status = DAPI.FetchVersion(currVers, filePath)
		if IsError(status)
			retVal.ok = false
			retVal.errMsg = 'Failed to fetch the cover sheet template'
			return retVal
		end
		
		object wb = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelWorkbook)
		res = wb.openFile(filePath)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		dynamic cVal
		integer sheet, row, col, ind
		string emptyVal = "n\a"
		
		// a.
		cVal = attrValues.("Supplier Name")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		sheet = 0
		row = 5
		col = 7
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// b.
		/*dynamic cT1 = attrValues.("Title (English)")
		dynamic cT2 = attrValues.("Title (Russian)")
		if IsDefined(cT1) and IsDefined(cT2)
			cVal = cT1 + ' / ' + cT2
		elseif IsDefined(cT1)
			cVal = cT1
		else
			cVal = cT2
		end
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 9
		col = 1
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		*/
		dynamic cT1 = attrValues.("Project Name")
		dynamic cT2 = attrValues.("Title (English)")
		
		if IsDefined(cT1) and IsDefined(cT2)
			cVal = cT1 + '.  ' + cT2
		elseif IsDefined(cT1)
			cVal = cT1
		else
			cVal = cT2
		end
		
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 9
		col = 1
		res = wb.setCellValue(sheet, row, col, cVal)
		
		dynamic cTR1 = attrValues.("Project Name Ru")
		dynamic cTR2 = attrValues.("Title (Russian)")
		
		if IsDefined(cTR1) and IsDefined(cTR2)
			cVal = cTR1 + '.  ' + cTR2
		elseif IsDefined(cTR1)
			cVal = cTR1
		else
			cVal = cTR2
		end
		
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 10
		col = 1
		res = wb.setCellValue(sheet, row, col, cVal)
		
		
		// c.
		cVal = attrValues.("Supplier Document Number")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 12
		col = 11
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// d.
		cVal = attrValues.("Supplier Revision Number")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 14
		col = 11
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// e.
		//Removed from template
		/*cVal = attrValues.("Supplier Revision Date")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 17
		col = 11
		res = wb.setCellValue(sheet, row, col, 'None')
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end*/
		
		// f.
		cVal = attrValues.("Discipline")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		//row = 48 //e section were removed and row index shifted for 2 positions 
		row = 46
		col = 7
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// g.
		cVal = attrValues.("Category Code")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		//row = 48 //e section were removed and row index shifted for 2 positions
		row = 46
		col = 25
		res = wb.setCellValue(sheet, row, col, cVal[1:3])
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// h.
		cVal = attrValues.("Equipment (s)")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		//row = 49 //e section were removed and row index shifted for 2 positions
		row = 47
		col = 5
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// i.
		cVal = attrValues.("Revision")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		//row = 53 //e section were removed and row index shifted for 2 positions
		row = 51
		col = 25
		for ind = 1 to Length(cVal)
			res = wb.setCellValue(sheet, row, col, cVal[ind])
			if !res.ok
				retVal = res
				OS.Delete(wb)
				File.Delete(File.StringToFile(filePath))
				return retVal
			end
			col += 1
		end
		
		// j. 
		cVal = attrValues.("Complete Number")
		if IsDefined(cVal)
			list complete = Str.Elements(cVal, '-')
			if Length(complete) == 2
				string poNumber = complete[1]
				if IsDefined(poNumber)
					list poNumberElements = Str.Elements(poNumber, '/')
					if Length(poNumberElements) == 4
						//row = 51 //e section were removed and row index shifted for 2 positions
						row = 49
						col = 6
						for cVal in poNumberElements
							if Length(cVal) == 0
								break
							end
							for ind = 1 to Length(cVal)
								res = wb.setCellValue(sheet, row, col, cVal[ind])
								if !res.ok
									retVal = res
									OS.Delete(wb)
									File.Delete(File.StringToFile(filePath))
									return retVal
								end
								res = wb.setCellValue(sheet, row+2, col, cVal[ind])
								if !res.ok
									retVal = res
									OS.Delete(wb)
									File.Delete(File.StringToFile(filePath))
									return retVal
								end
								col += 1
							end
							col += 1
						end
					end
				end
				string sequence = complete[2]
				if IsDefined(sequence) and Length(sequence) == 5
					cVal = sequence
					//row = 53 //e section were removed and row index shifted for 2 positions
					row = 51
					col = 19
					for ind = 1 to Length(cVal)
						res = wb.setCellValue(sheet, row, col, cVal[ind])
						if !res.ok
							retVal = res
							OS.Delete(wb)
							File.Delete(File.StringToFile(filePath))
							return retVal
						end
						col += 1
					end
				end
			end
		end
		
		// Save attribute values in the cover sheet
		res = wb.saveWorkbookToFile(filePath)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// Uploading file in the document node
		string fileName = Str.Format('%1 Cover Sheet', node.pName)
		res = .processUploadFile(prgCtx, filePath, fileName, node, 'xlsx')
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		retVal.ok = true
		retVal.node = res.node
		OS.Delete(wb)
		File.Delete(File.StringToFile(filePath))
		return retVal
	end
	
	function assoc generateCoverSheet_KPO(object prgCtx, DAPINODE node)
		
		dynamic status
		assoc retVal
		
		// Get node attributes
		list attrNames = {
			"Complete Number",
			"Title (English)",
			"Title (Russian)",
			"Supplier Name",
			"Supplier Document Number",
			"Project Name Ru",
			"Project Name",
			"Supplier Transmittal Number"
		}
		assoc res = .getAttrValues(prgCtx, attrNames, node)
		if !res.ok
			retVal.ok = false
			retVal.errMsg = 'Failed to get node attribites'
			return retVal
		end
		assoc attrValues = res.value
		
		// Get cover sheet template
		res = NICKNAME::NicknameUtils.FindNode(prgCtx, 'COVERSHEET_TEMPLATE_KPO')
		if !res.ok
			retVal.ok = false
			retVal.errMsg = 'Failed to get cover sheet template'
			return retVal
		end
		DAPINODE fileTemplate = res.Node
		DAPIVERSION currVers = DAPI.GetVersion(fileTemplate, DAPI.VERSION_GET_CURRENT)
		if IsError(currVers)
			retVal.ok = false
			retVal.errMsg = 'Failed to get cover sheet template current version'
			return retVal
		end
		
		// Run excel utils
		string uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		string filePath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
		status = DAPI.FetchVersion(currVers, filePath)
		if IsError(status)
			retVal.ok = false
			retVal.errMsg = 'Failed to fetch the cover sheet template'
			return retVal
		end
		
		object wb = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelWorkbook)
		res = wb.openFile(filePath)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		dynamic cVal
		integer sheet, row, col
		string emptyVal = "n\a"
		
		// a.
		cVal = attrValues.("Complete Number")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		sheet = 0
		row = 11
		col = 1
		cVal = [KPODOCEXTENSION.DocumentNumber] + cVal
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		
		// b.
		dynamic cT1 = attrValues.("Project Name")
		dynamic cT2 = attrValues.("Title (English)")
		
		if IsDefined(cT1) and IsDefined(cT2)
			cVal = cT1 + '  ' + cT2
		elseif IsDefined(cT1)
			cVal = cT1
		else
			cVal = cT2
		end
		//cVal = attrValues.("Title (English)")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 13
		col = 2
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// c.
		dynamic cTR1 = attrValues.("Project Name Ru")
		dynamic cTR2 = attrValues.("Title (Russian)")
		
		if IsDefined(cTR1) and IsDefined(cTR2)
			cVal = cTR1 + '  ' + cTR2
		elseif IsDefined(cTR1)
			cVal = cTR1
		else
			cVal = cTR2
		end
	
		//cVal = attrValues.("Title (Russian)")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 25
		col = 2
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// d.
		cVal = attrValues.("Supplier Name")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 53
		col = 6
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// e.
		cVal = attrValues.("Supplier Document Number")
		cVal = IsDefined(cVal) ? cVal : emptyVal
		row = 55
		col = 6
		res = wb.setCellValue(sheet, row, col, cVal)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// revisions table
		string query
		//boolean isWorkpackSingleDocument = KPODOCEXTENSION::Utils::SysUtils.isWorkpackSingleDocument(node)
		integer bookSeparateIndex = Str.LocateI(node.pName, ') Book')
		//if isWorkpackSingleDocument and IsDefined(bookSeparateIndex) //TEM 2023-05-24
		if IsDefined(bookSeparateIndex)
			string bookName = node.pName
			bookName = bookName[bookSeparateIndex+2:]
			query = Str.Format(
				"select rv.Name, tr.CreateDate, rv.DataID as RevID, tr.DataID as CompID from DTree tr " +  
				"left join DTree rv on rv.OwnerID = tr.DataID and rv.SubType = 138 " + 
				"where tr.ParentID = %1 and tr.Name like '%2' order by tr.CreateDate desc", node.pParentID, '%' + bookName
			)
		else
			query = Str.Format(
				"select rv.Name, rv.CreateDate, rv.DataID as RevID, doc.DataID as CompID from DTree rv " + 
				"left join DTree doc on doc.ParentID = rv.DataID and doc.SubType = 136 " + 
				"where rv.OwnerID = %1 and rv.SubType = 138 order by rv.CreateDate desc" , node.pID
			)
		end
		dynamic dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
		if IsNotError(dbr)
			integer i = 0
			record rec
			for rec in dbr
				if i > 4
					break
				end
				string revSupplierName = emptyVal
				string revPurpose = emptyVal
				dapinode compRevdoc = DAPI.GetNodeByID(prgCtx.DSession().fSession, rec.CompID)
				if IsNotError(compRevdoc)
					list revdocAttrs = {
						"Supplier Name",
						"Purpose"
					}
					res = .getAttrValues(prgCtx, revdocAttrs, compRevdoc)
					if res.ok
						revSupplierName = res.value.("Supplier Name")
						revPurpose = res.value.("Purpose")
					end
				end
				// td-1.
				row = 59 + i
				col = 2
				res = wb.setCellValue(sheet, row, col, rec.Name)
				if !res.ok
					retVal = res
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					return retVal
				end
				// td-2.
				row = 59 + i
				col = 4
				res = wb.setCellValue(sheet, row, col, Date.DateToString(rec.CreateDate, "%d/%m/%Y"))
				if !res.ok
					retVal = res
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					return retVal
				end
				// td-3.
				row = 59 + i
				col = 7
				res = wb.setCellValue(sheet, row, col, revPurpose)
				if !res.ok
					retVal = res
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					return retVal
				end
				// td-4.
				row = 59 + i
				col = 13
				res = wb.setCellValue(sheet, row, col, revSupplierName)
				if !res.ok
					retVal = res
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					return retVal
				end
				i = i + 2
			end
		end
		
		// Save attribute values in the cover sheet
		res = wb.saveWorkbookToFile(filePath)
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		
		// Uploading file in the document node
		string fileName = Str.Format('%1 Cover Sheet', node.pName)
		res = .processUploadFile(prgCtx, filePath, fileName, node, 'xlsx')
		if !res.ok
			retVal = res
			OS.Delete(wb)
			File.Delete(File.StringToFile(filePath))
			return retVal
		end
		retVal.ok = true
		retVal.node = res.node
		OS.Delete(wb)
		File.Delete(File.StringToFile(filePath))
		return retVal
	end
	
	function void _testTemp()
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		DAPINODE	node = DAPI.GetNodeByID( prgCtx.DapiSess(), 10813603)
		Dynamic		res = .generateCoverSheetWord_KPO( prgCtx, node )
		echo(res)
	end
	
	function Assoc generateCoverSheetWord_KPO(Object prgCtx, DAPINODE node, String CSName = Undefined)
		
		Assoc		retVal
		Dynamic		res, status, t, resAttr
		String		attrAliases, query, bookName
		Integer		bookSeparateIndex, i = 0
		//Boolean		isWorkpackSingleDocument
		Record		rec
		
		//get category data
		res = .getNodeCategoryAttrsAliases( prgCtx, node )
		if res.ok
			
			//get additional data
			// revisions table
			//isWorkpackSingleDocument = KPODOCEXTENSION::Utils::SysUtils.isWorkpackSingleDocument(node)
			//bookSeparateIndex = Str.LocateI(node.pName, ') Book')
			
			bookName = res.attrAliases.Contractor_Engineering_Documents_BookNumberBook1Of7
			
			if IsDefined(bookName) && !( Str.Trim(bookName) == '')
				/*bookName = node.pName
				bookName = bookName[bookSeparateIndex+2:]*/
				query = Str.Format(
					"select rv.Name, tr.CreateDate, rv.DataID as RevID, tr.DataID as CompID from DTree tr " +  
					"left join DTree rv on rv.OwnerID = tr.DataID and rv.SubType = 138 " + 
					"where tr.ParentID = %1 and tr.Name like '%2' order by tr.CreateDate desc", node.pParentID, '%' + bookName
				)
			else
				query = Str.Format(
					"select rv.Name, rv.CreateDate, rv.DataID as RevID, doc.DataID as CompID from DTree rv " + 
					"left join DTree doc on doc.ParentID = rv.DataID and doc.SubType = 136 " + 
					"where rv.OwnerID = %1 and rv.SubType = 138 order by rv.CreateDate desc" , node.pID
				)
			end
			
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
			
			if IsNotError(status)
				
				for rec in status
					i += 1
					if i > 3
						break
					end
					
					DAPINODE compRevdoc = DAPI.GetNodeByID(prgCtx.DSession().fSession, rec.CompID)
					
					if IsNotError(compRevdoc)
						List revdocAttrs = {
							"Supplier Name",
							"Purpose"
						}
						resAttr = .getAttrValues(prgCtx, revdocAttrs, compRevdoc)
						if resAttr.ok
							res.attrAliases.(Str.Format("AddAttr_Supplier_Name_%1", Str.ValueToString(i))) = resAttr.value.("Supplier Name")
							res.attrAliases.(Str.Format("AddAttr_Purpose_%1", Str.ValueToString(i))) = resAttr.value.("Purpose")
						else
							res.attrAliases.(Str.Format("AddAttr_Supplier_Name_%1", Str.ValueToString(i))) = ''
							res.attrAliases.(Str.Format("AddAttr_Purpose_%1", Str.ValueToString(i))) = ''
						end
					end
					
					res.attrAliases.(Str.Format("AddAttr_Revision_%1", Str.ValueToString(i))) = rec.Name
					res.attrAliases.(Str.Format("AddAttr_Date_%1", Str.ValueToString(i))) = Date.DateToString(rec.CreateDate, "%d/%m/%Y")
					
				end
				
			end
			
			while i < 3
				
				i += 1
				res.attrAliases.(Str.Format("AddAttr_Supplier_Name_%1", Str.ValueToString(i))) = ''
				res.attrAliases.(Str.Format("AddAttr_Purpose_%1", Str.ValueToString(i))) = ''
				res.attrAliases.(Str.Format("AddAttr_Revision_%1", Str.ValueToString(i))) = ''
				res.attrAliases.(Str.Format("AddAttr_Date_%1", Str.ValueToString(i))) = ''
				
			end
			
			for t in Assoc.Keys(res.attrAliases)
				if type(res.attrAliases.(t)) == StringType
					res.attrAliases.(t) = Web.EscapeJSON(res.attrAliases.(t))
				end
			end
		else
			return res
		end
		
		
		//attrAliases = Str.Quote( $WEBLL.JSONUtils.ToJSON(res.attrAliases) )
		attrAliases = $WEBLL.JSONUtils.ToJSON(res.attrAliases)
		
		retVal = .generateCoverSheetByNickname( prgCtx, node, attrAliases, 'KPO_EDPM_CoverSheet_CON3_Temp', CSName )
		
		return retVal
		
	end
	
	function Assoc generateCoverSheetByNickname(Object prgCtx, DAPINODE node, String attrAliases = "", String templateNickName = 'KPO_EDPM_CoverSheet_CON3_Temp', String CSName = Undefined)
		
		Dynamic		status, JSONResult, docNode, docID, response
		Assoc		retVal, res, nameUnique, nodeInfo
		Integer		templateID
		DAPINODE	templateNode
		String		fileName, fullFileName, ext, URL, verMimeType,
					_guid, serverName
		Bytes		data
		CAPICONNECT	LLConnect = prgCtx.fDBConnect.fConnection
		Object		dapiCtx
		Object		llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeDocument )
		
		
		// get template
		res = NICKNAME::NicknameUtils.FindNode( prgCtx, templateNickName )
		if !res.ok
			return res
		end
		
		templateNode = res.Node
		templateID = templateNode.pID
		
		URL = '/Action/CreateDocumentByTemplate'
		
		res = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		serverName = res.serverName
		
		Assoc textFields
		textFields.templateId = Str.String( templateID )
		textFields.convertToPdf = 'false'
		//textFields.attributes = Str.ReplaceAll(attrAliases,"&","\\u0026")
		textFields.attributes = Web.EncodeForURL(attrAliases)
		
		$SSCommon.TemplateUtils.DeletePreviousTempFiles( prgCtx )
		
		response = $KPOINTEGRATIONS.WebUtils.Request(res.protocol, serverName, Undefined, url, "POST", assoc{}, textFields, assoc{})
		
		if !response.ok
			retVal.ok = false
			retVal.errMsg = response.errMsg
			return retVal
		end
		
		//if !(response.data.code == 200)
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			retVal.ok = false
			retVal.errMsg = Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body) //response.data.codeDescr 
			return retVal
		end
		
		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			retVal.ok = false
			retVal.errMsg = JSONResult.ErrorMessage
			return retVal
		end
		
		_guid = JSONResult.Result
		
		if ( _guid != 'XXXXXXXX-XXXX-XXXX-XXXX-XXXXXXXXXXXX' )
			
			String sqlTemplate = "select t.Data, t.Extension from SAPDM_DOC_TEMP_AUX t where t.Guid = CONVERT(uniqueidentifier,'" + _guid + "')"
			status = CAPI.Exec( LLConnect, sqlTemplate )
			if ( IsNotError( status ) && Length( status ) == 1 )
				data = status[1].Data
				ext = status[1].Extension
			else
				
				retVal.ok = FALSE
				retVal.errMsg = 'Error generating document'
				return retVal
			end
			
		else
			retVal.ok = FALSE
			retVal.errMsg = 'Error generating document'
			return retVal
		end
		
		
		//save doc
		if isDefined(CSName)
			fileName = Str.Format('%1 Cover Sheet', CSName)
		else
			fileName = Str.Format('%1 Cover Sheet', node.pName)
		end
		
		fullFileName = fileName + '.' + ext
		
		nameUnique = $LLIAPI.NodeUtil.IsNameUnique( fullFileName, node )
		
		if ( nameUnique.ok )
			res = llNode.NodeAlloc( node, fullFileName, nodeInfo )
			if res.ok
				docNode = res.Node
				res = llNode.NodeCreate( docNode, node, nodeInfo )
			end
		else
			res = $LLIAPI.NodeUtil.FindDAPICtx( node )
			if ( res.ok == TRUE )
				dapiCtx = res.DapiCtx
			else
				retVal.ok = FALSE
				retVal.errMsg = res.errMsg
				retVal.apiError = res.apiError
				return retVal
			end

			status = CAPI.Exec(
					dapiCtx.fDbConnect.fConnection,
					'SELECT DataID FROM DTree WHERE OwnerID=:A1 AND ParentID=:A2 AND Name=:A3',
					node.pVolumeID,
					node.pID,
					fullFileName )

			docID = status[1].DataID
			docNode = DAPI.GetNodeByID( prgCtx.dSession().fSession, DAPI.BY_DATAID, docID )
		end

		verMimeType = $WEBDSP.MIMETypePkg.GetFileExtMIMEType( ext )
		status = $LLIAPI.NodeUtil.StreamBytesToNode( docNode, data, docNode.pName, verMimeType )
		
		retVal.ok = status.ok
		retVal.errMsg = status.errMsg
		retVal.node = docNode
		return retVal
		
	end
	
	
	function assoc workpackCreateGeneration(object prgCtx, dynamic original, dynamic release, dynamic parent)
		
		assoc		result
		assoc		retval
		DAPINODE	generationNode
		object		dSession = prgCtx.DapiSess()
		object		llNode
		DAPINODE	originalNode
		DAPINODE	releaseNode
		DAPINODE	parentNode
		assoc		createInfo
		assoc		allocOpts
		
		if type(original) == DAPI.DAPINODEType
			originalNode = original
		elseif Type( original ) == IntegerType
			originalNode = DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, original)
		end
	
		if type(release) == DAPI.DAPINODEType
			releaseNode = release
		elseif Type( release ) == IntegerType
			releaseNode = DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, release)
		end
	
		if type(parent) == DAPI.DAPINODEType
			parentNode = parent
		elseif Type( parent ) == IntegerType
			parentNode = DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, parent)
		end
		
		if IsDefined(originalNode) and IsDefined(parentNode)
			llNode = $LLIAPI.LLNodeSubsystem.GetItem($TypeGeneration)
			createInfo.InheritNode = originalNode
			createInfo.SourceNode = originalNode
			createInfo.AttrCacheID = 0
			createInfo.attrChanges = UNDEFINED
			createInfo.Major = releaseNode.pMajor
			createInfo.Minor = releaseNode.pMinor
			
			string generationName = Str.Format("%1 (%2)", originalNode.pName, releaseNode.pName)
			string findExisting = Str.Format("( SubType=%1 and Name=%2 )", $TypeGeneration, Str.SQLString(generationName))
			list existing = DAPI.ListSubNodes(parentNode, findExisting)
			if length(existing) == 1
				retval.ok = TRUE
				retVal.generation = existing[1]
				return retval
			end
			
			allocOpts.InheritNode = originalNode
			result = llNode.NodeAlloc(parentNode, generationName, allocOpts, UNDEFINED)
			
			if !result.ok
				retval.ok = FALSE
				retval.errMsg = Str.Format("Failed to create workpack generation. %1", result.errMsg)
			else
				generationNode = result.node
				result = llNode.NodeCreate(generationNode, parentNode, createInfo)
				if !result.ok
					retval.ok = FALSE
					retval.errMsg = Str.Format("Failed to create workpack generation. %1", result.errMsg)
				else
					retval.ok = TRUE
					retVal.generation = generationNode
				end
			end
		end
		
		return retval
	end
	
	function assoc workpackCreateBook(object prgCtx, string name, dynamic parent)
		
		assoc		result
		assoc		retval
		object		dSession = prgCtx.DapiSess()
		object		llnode
		assoc		createInfo
		assoc		allocOpts
		
		dapinode parentNode
		if type(parent) == DAPI.DAPINODEType
			parentNode = parent
		elseif Type( parent ) == IntegerType
			parentNode = DAPI.GetNodeByID(dSession, DAPI.BY_DATAID, parent)
		end
		
		if IsDefined(parentNode)
			llnode = $LLIAPI.LLNodeSubsystem.GetItem($TypeCompoundDoc)
			allocOpts.InheritNode = parentNode
			result = llnode.NodeAlloc(parentNode, name, allocOpts, UNDEFINED)
			if !result.ok
				retval.ok = FALSE
				retval.errMsg = Str.Format("Failed to create workpack book. %1", result.errMsg)
			else
				dapinode node = result.node
				assoc res = NICKNAME::NicknameUtils.FindNode(prgCtx, 'WP')
				if !res.ok
					retval.ok = false
					retval.errMsg = Str.Format("Failed to create workpack book. %1", result.errMsg)
					return retval
				end
				dapinode classNode = res.Node
				assoc document1CreateAssoc = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._SubclassGetDocument1CreateAssoc(
					prgCtx, 
					parentNode, 
					parentNode, 
					classNode.pID, 
					node.pName
				)
				createInfo.request = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._NewRequestAssoc(
					prgCtx, 
					parentNode, 
					parentNode, 
					classNode.pID, 
					node.pName,
					""
				)
				createInfo.request.document1Create = document1CreateAssoc
				res = $LLIAPI.LLNodeSubsystem.GetItem(parentNode.pSubtype).NodeCategoriesGet(parentNode)
				if !res.ok
					retval.ok = false
					retval.errMsg = Str.Format("Failed to create workpack book. %1", result.errMsg)
					return retval
				end
				frame attrData = res.AttrData
				createInfo.request.categoryFrame = attrData
				createInfo.AttrDataObj = attrData
				createInfo.InheritNode = parentNode
				result = llnode.NodeCreate(node, parentNode, createInfo)
				if !result.ok
					retval.ok = FALSE
					retval.errMsg = Str.Format("Failed to create workpack book. %1", result.errMsg)
				else
					retval.ok = TRUE
					retVal.node = node
				end
			end
		end
		
		return retval
	end
	
	function assoc getCompoundRevisions(object prgCtx, integer compDataID)
		
		assoc retVal
		string query = Str.Format(
			"select rv.DataID as RevID, rv.Name as RevName, " + 
			"tr.DataID as DocID, tr.Name as DocName, " + 
			"rv.Major, rv.Minor " + 
			"from DTree tr " + 
			"inner join DTree rv on rv.DataID = tr.ParentID and rv.SubType = 138 " + 
			"where tr.OwnerID = %1 and tr.SubType = 136 " + 
			"order by rv.Major desc, rv.Minor desc", compDataID
		)
		dynamic dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
		if IsError(dbr)
			retVal.ok = false
			retVal.errMsg = Str.format('getRevisionsInfo. Could not get revisions info for node %1". Error: sql error', compDataID)
			return retVal
		end
		
		retVal.ok = true
		retVal.value = dbr
		return retVal
	end
	
	private function Assoc processUploadFile(Object prgCtx, String FilePath, String name, DAPINODE parentNode, String fileExt)
		
		assoc retval
		list checkList = DAPI.ListSubNodes( parentNode, Str.Format(" Name = '%1'", name + '.' + fileExt)) 
		if IsNotError(checkList) && Length(checkList) == 1
			retval.ok = true
			retval.node = checkList[1]
		else
			 retval = .processCreateNewNode(prgCtx, FilePath, name, parentNode, fileExt)
		end
		
		if retval.ok
			retval = .processAddVersion(prgCtx, FilePath, name, retval.Node, fileExt , TRUE, TRUE)
		end
	
		return retval
	end
	
	private function Assoc processCreateNewNode(Object prgCtx, String FilePath, String name, DAPINODE parentNode, String fileExt)
		
		assoc ret = Assoc.CreateAssoc()
		ret.OK = true
		ret.errMsg = ""
		
		dynamic mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType(fileExt)               
		assoc createInfo = Assoc.CreateAssoc()
		createInfo.fileType = fileExt
		createInfo.mimeType = mimeType
		createInfo.attrCacheID = Undefined
		createInfo.filename = name + '.' + fileExt
		dynamic exeRes, allocNode
		
		object llNode
		llNode = $LLIAPI.LLNodeSubSystem.GetItem(144)
		if IsError(llNode) or IsUndefined(llNode)
			ret.OK = FALSE
		end
		
		if ret.OK
			allocNode = llNode.NodeAlloc(parentNode, name + '.' + fileExt)
			if !allocNode.OK
				ret.OK = FALSE
			end
		end
		
		if ret.OK
			exeRes = llNode.NodeCreate( allocNode.Node, parentNode, createInfo )
			if !exeRes.OK
				ret.OK = FALSE
			else
				ret.Node = allocNode.Node
				ret.llNode = llNode
			end
		end
		
		if !ret.OK && (ret.errMsg == '')
			ret.errMsg = Str.Format([TRANSMITTALEXTENSIONS_MESSAGE.CreatingNewNodeError], Str.String( name ) + fileExt, parentNode.pName) 
		end
		
		return ret
	end
	
	private function processAddVersion(Object prgCtx, String FilePath, String name, DAPINODE node, String fileExt, DeleteAfterAttach = FALSE, RenameIfAlreadyExist = TRUE)
		
		assoc ret = Assoc.CreateAssoc()
		ret.OK = true
		ret.errMsg = ""
		ret.node = node
		
		assoc  createInfo
		dynamic  exeRes
		string extension = fileExt
		
		dynamic mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( extension )
		createInfo = Assoc.CreateAssoc()
		Str.ReplaceAll(FilePath, '\\\\', '\')
		createInfo.versionFile = WEB.decodeForURL( FilePath )
		createInfo.fileType = extension
		createInfo.mimeType = mimeType
		
		object llNode
		llNode = $LLIAPI.LLNodeSubSystem.GetItem(144)
		if IsError(llNode) or IsUndefined(llNode)
			ret.OK = FALSE
		else
			exeRes = llNode.NodeAddVersion(node, createInfo)
			if !exeRes.OK
				ret.OK = FALSE
			else
				ret.versionId = exeRes.Version.pNUMBER
				ret.llNode = llNode
			end
		end
		
		if !ret.OK && (ret.errMsg == "")
			ret.errMsg = Str.Format([TRANSMITTALEXTENSIONS_MESSAGE.AddVersionError], FilePath, node.pName)
		end
		
		return ret
	end
	
	function void _testResponse()
		
		Assoc		response = Assoc.CreateAssoc()
		Dynamic		val
		
		response.data = Assoc.CreateAssoc()
		response.data.code = 200
		response.data.codeDescr = 'OK'
		
		
		/*response.data = Assoc.CreateAssoc()
		response.data.code = 'OK'
		response.data.codeDescr = 200*/
		
		
		response.data.body = 'test text'
		
		//val = !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
		
		val = Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)
		
		echo('fin:',val)
	end
	
	function void _test()
		
		//$TypeCompoundDoc = 136
		//$TypeVolRelease = 137
		//$TypeRelease = 138
		//$TypeRevision = 139
		
		assoc p = KPODOCEXTENSION::Utils::SysUtils.GetAdminPrgCtx()
		object prgCtx = p.prgCtx
		//dynamic u = prgCtx.fUSession.UserInfo()
		
		integer qw
		string seqNum = 'A0001'
		if Str.Spn(Str.Upper(seqNum[1]), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') != 1
			qw = 0
		end
		if IsUndefined(Str.StringToInteger(seqNum[2:]))
			qw = 0
		end
		if IsUndefined(Str.StringToInteger(seqNum))
			qw = 0
		end
		
		dapinode docNode = DAPI.getNodeByID(prgCtx.DSession().fSession, 3696032)
		assoc res = .generateCoverSheet_KPO(prgCtx, docNode)
		if res.ok
		
		end
		echo(qw)
		/*
		dapinode docNode = DAPI.getNodeByID(prgCtx.DSession().fSession, 3590282)
		res = .getDocInfoByDocCode(prgCtx, 'CON1', false, false)
		res = .getAttr_CompleteNumber(prgCtx, docNode)
		res = .getAttr_SupplierNumber(prgCtx, docNode)
		res = .getAttr_SequenceNumber(prgCtx, docNode)
		res = .getAttr_Revision(prgCtx, docNode)
		list attrNames = {
			"Complete Number",
			"Supplier Name",
			"Supplier Document Number",
			"Supplier Revision Number",
			"Title (English)",
			"Discipline",
			"Category Code",
			"Revision"
		}
		assoc res = .getAttrValues(prgCtx, attrNames, docNode)
		if res.ok
			
		end */
	end
	
	function Assoc  SetClassification (Object prgCtx, Integer srcNodeId, integer targerNodeId = undefined)
		
		Assoc 		res
		String		query
		dynamic		row, dbRes, updateDB
		Date 		currentdate = Date.Now()
		String		stringDate
		
		stringDate = Date.DateToString(currentdate, "%Y-%m-%d %H:%M")
		query = Str.Format( "select * from  LLClassify ll where ll.ID = %1", srcNodeId )
		dbRes = CAPI.exec( prgCtx.fDBConnect.fConnection, query )

		if Length( dbRes ) > 0

			for row in dbRes

				query = "INSERT INTO LLClassify SELECT %1, %2, '%3', null, 'true', '%4', '%5', 1" + \
						" WHERE NOT EXISTS (SELECT 1 FROM LLClassify WHERE CID = %1 AND ID  = %2)"
				query = Str.Format( query, row.CID, targerNodeId, row.Status, stringDate, stringDate )
				updateDB = CAPI.exec( prgCtx.fDBConnect.fConnection, query )

				if !( updateDB )

					res.ok = FALSE
					res.errMsg = "Error adding classifications: " + Str.ValueToString( row.CID )

					return res

				end

			end

		else

			res.ok = FALSE
			res.errMsg = "No classifications on srcNode"
		end
		return res
	end
	
	function assoc checkNode(object prgCtx, String nodeName, string revision, Dapinode newNode)
		
		assoc 		res
		string 		stmt
		dynamic 	dbr, FinedNodeID, FinedNodeName
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		
		
		stmt = Str.Format("select * from DTree d where d.Name = N'%1' and d.SubType = 136 and d.ExAtt1 is null and  d.DataID != %2 and d.ParentID != %3", nodeName, newNode.pID, settings.WPFolderID)
		dbr = CAPI.exec(prgCtx.fDBConnect.fConnection, stmt)
		
		if(length(dbr) > 0)
			FinedNodeID = dbr[1].DataID
			FinedNodeName = dbr[1].Name
					stmt = Str.Format("select dtr.DataID, dtr.Name, dtd.DataID RevDocID /*,dtr.CreateDate Rev_CreateDate*/ "+\
							" from DTreeCore dtr "+\
							" inner join DTreeCore dtd on dtd.ParentID = dtr.DataID"+\
							" where dtr.ParentID = -%1 and (dtr.Name = '%2') and dtr.Deleted = 0 and dtd.Deleted = 0"+\
							" order by Name desc", FinedNodeID, revision)
					dbr = CAPI.exec(prgCtx.fDBConnect.fConnection, stmt)
					if (length(dbr) > 0)
						res.ok = false
						res.errMsg = Str.format("Revision '%1' is already exist in  document '%2'", revision, FinedNodeName)
					else
						res.ok = true
						res.isNew = false
						res.FinedNodeID = FinedNodeID
					end
		else
			res.ok = true
			res.isNew = true
		end
	
		return res
	end
	
	function String	getNormalizedString( String oldString )
		
		String	newString = oldString
		
		newString = Str.Strip( newString, "';:.>,</?\|[]{}!@#$%^&*()+=")
		newString = Str.Strip( newString, '"')
		newString = Str.Capitalize( newString )
		newString = Str.ReplaceAll( newString, " ", "" )
		
		return newString
		
	end
	
	function Assoc getNodeCategoryAttrsAliases( object PrgCtx, DAPINODE node )
		
		Object		llNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
		Assoc		data = llnode.NodeCategoriesGet(node)
		Assoc		retVal, attrAliases, attrData, dictVal, dictDisplayValue
		String		catName, attrName, aliasName
		Dynamic		keyCat, attrRec, attrDef, dictKey
		List		dictKeysList
		
		if !data.OK
			retVal.ok = false
			retVal.errMsg = "Can't get category for the node"
			return retVal
		end
		
		for keyCat in Assoc.Keys(data.AttrData.fData)
			
			attrDef = data.AttrData.fDefinitions.(keyCat).Children
			attrData = data.AttrData.fData.(keyCat).Values[1]
			catName = data.AttrData.fDefinitions.(keyCat).Name
			
			for attrRec in attrDef
				
				attrName = .getNormalizedString( attrRec.DisplayName )
				
				switch attrRec.Type
					
					case 600
						
						if isDefined( attrData.(attrRec.ID).Values[1] )
							
							dictVal = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
										prgCtx, 
										attrRec.DictionaryTableName, 
										attrRec.CurrentPrimaryKey, 
										attrData.(attrRec.ID).Values[1]
									)
							dictDisplayValue = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDisplayValue(
												prgCtx, 
												attrRec.DictionaryID, 
												attrRec.DictionaryTableName, 
												attrRec.CurrentPrimaryKey, 
												attrData.(attrRec.ID).Values[1]
											)
							
							if dictDisplayValue.ok
								attrAliases.(Str.Format( "%1_%2_Display_Value", catName, attrName ) ) = IsDefined(dictDisplayValue.value) ? dictDisplayValue.value : "" //dictDisplayValue.value
							end
							
							if dictVal.ok
								
								dictKeysList = RecArray.FieldNames(dictVal.value)
								for dictKey in dictKeysList
									
									if dictKey in {"Attr_RecordID","showInAttr","showInSearch"}
										continue
									end	
									
									aliasName = Str.Format( "%1_%2_%3", catName, attrName, dictKey )
									attrAliases.(aliasName) = IsDefined(dictVal.value.(dictKey)) ? dictVal.value.(dictKey) : ""
								end
							end
						else
							//getDictionaryAttributesList
							attrAliases.(Str.Format( "%1_%2_Display_Value", catName, attrName ) ) = ""
							dictVal = KPODOCEXTENSION::Utils::DictionaryUtils.getDictionaryAttributesList(
										prgCtx, 
										attrRec.DictionaryTableName
									)
							
							if dictVal.ok
								dictKeysList = dictVal.value
								for dictKey in dictKeysList
									
									if dictKey in {"Attr_RecordID","showInAttr","showInSearch"}
										continue
									end	
									
									aliasName = Str.Format( "%1_%2_%3", catName, attrName, dictKey )
									attrAliases.(aliasName) = ""
								end
							end
						end
						
						/*aliasName = Str.Format( "%1_%2", catName, attrName )
						attrAliases.(aliasName) = Str.ValueToString( attrData.(attrRec.ID).Values[1] )*/
					end
					
					case 691, 650, 616, 651
						aliasName = Str.Format( "%1_%2", catName, attrName )
						attrAliases.(aliasName) = IsDefined(attrData.(attrRec.ID).Values[1]) ? attrData.(attrRec.ID).Values[1] : ""
					end
					
					case 630
						aliasName = Str.Format( "%1_%2", catName, attrName )
						attrAliases.(aliasName) = IsDefined(attrData.(attrRec.ID).Values[1]) ? Date.DateToString( attrData.(attrRec.ID).Values[1], "%d/%m/%Y" ) : ""
					end
					
					default
						aliasName = Str.Format( "%1_%2", catName, attrName )
						attrAliases.(aliasName) = IsDefined(attrData.(attrRec.ID).Values[1]) ? Str.ValueToString( attrData.(attrRec.ID).Values[1] ) : ""
					end
					
				end
				
			end
			
		end
		
		retVal.ok = true
		retVal.attrAliases = attrAliases
		
		return retVal
		
	end
	
end
