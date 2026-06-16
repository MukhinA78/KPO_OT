package KPOHR::Utils

public object XMLUtils inherits KPOHR::KpohrRoot
	script UploadCVsFromDisc
		function assoc UploadCVsFromDisc(object prgCtx)
			
			assoc checkRes = checkStructureAndGetSettings(prgCtx)
			if(!checkRes.ok)
				
				return checkRes
			end
			String folder
			CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			for folder in checkRes.needFolders2Level
				
				list CVFiles = .getCVFiles(folder, checkRes.inFile)
				if length(CVFiles) == 0
					moveToErrors(folder, "Missing CV file")
					.errLog(str.format("File skiped. File:[%1], Error: Missing CV file.", folder))
					continue
				end
				string attrFilePath = folder + checkRes.inFile
				
				.infoLog(str.format("Attempt to export file. %1",  attrFilePath))
				
				assoc parseObj = parse(attrFilePath)
				
				if (length(assoc.keys(parseObj)) == 0) // if parse error
					 moveToErrors(folder, "xml file is incorrect")
					.errLog(str.format("File skiped. File:[%1], Error: File is incorrect.", attrFilePath))
					continue
				end
				
				if!(isFeature(parseObj, 'fullname') && isFeature(parseObj, 'birthdate')) // if parse error
					moveToErrors(folder, "xml file is incorrect: fullname or birthdate missing")
					.errLog(str.format("File skiped. File:[%1], Error: File is incorrect.", attrFilePath))
					continue
				end
				
				boolean cgEx = checkHistoryTable(prgCtx, parseObj.fullname[1], parseObj.birthdate[1], Date.DateToString(CVFiles[1].modifyDate, "%Y-%m-%d"))
				if (cgEx)
					moveToSkipped(folder)
					.warnLog(str.format("File skipped (already uploaded). File:[%1].", attrFilePath))
					continue
				end
				
				assoc attrsForUpdateRes = prepareAttrsDataForModify(prgCtx, parseObj, checkRes.attrsMapSettings, attrFilePath)
				if (!attrsForUpdateRes.ok)
					 moveToErrors(folder, attrsForUpdateRes.errMsg)
					.errLog(str.format("File skiped. File:[%1], Error: %2.", attrFilePath, attrsForUpdateRes.errMsg))
					continue
				end
				
				assoc attrsForUpdate = attrsForUpdateRes.data
				
				// start exporting
				CAPI.StartTransaction( con )
				// 1) Find record from "main dictionary" by unique key fields -- begin
				assoc updateMainDictionaryRecordData = getMainDictionaryRecordForUpdate(prgCtx, checkRes.uniqueKeyData, parseObj, attrFilePath)
				// 1) Find record from "main dictionary" by unique key fields -- end
				if (!updateMainDictionaryRecordData.ok)
					moveToErrors(folder, "updateMainDictionaryRecordData: " + updateMainDictionaryRecordData.errMsg)
					CAPI.EndTransaction( con, CAPI.rollback ) 
					continue
				end
				// first we preparing data for (insert/update) -- begin
				assoc preparedDataForModifyMainDictionary = 
					getPreparedDataForModifyMainDictionary(prgCtx, updateMainDictionaryRecordData.fieldsData
					,checkRes.attrsMapSettings, parseObj, attrFilePath)
				integer dictId = checkRes.uniqueKeyData[1].DictID
				assoc res
				boolean recordIsFind = updateMainDictionaryRecordData.recordIsFind
				String sqlStm = updateMainDictionaryRecordData.sqlStm
				recArray insData = preparedDataForModifyMainDictionary.insData
				// first we preparing data for (insert/update) -- end
				
				DAPINODE resultNode
				list dataParam, insData2
				boolean nodeIsFind = false
				dynamic oldWSData = $KPOHR.Utils.GetEmployeeWSRecordByXMLData(prgCtx, checkRes.uniqueKeyData, parseObj)
				integer oldWSID
				if (oldWSData.ok && Length(oldWSData.data) > 0)
					oldWSID = oldWSData.data[1].DataID
					resultNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, oldWSID)
					if (!isDefined(resultNode) || !isNotError(resultNode))
						moveToErrors(folder, "resultNode: " + Str.String(resultNode))
						CAPI.EndTransaction( con, CAPI.rollback ) 
						.errLog(str.format("File:[%1], Error: incorrect result node", attrFilePath))
						continue
					end
					nodeIsFind = true
				end
				
				dynamic item
				dataParam = {assoc{"DictID" : str.string(dictId), "AttrsData" : insData, "ShowRecordInAttr":"1", "ShowRecordInSearch":"1" }}
				
				for item in insData
					
					if (item.attrValue)
						
						insData2 = List.SetAdd(insData2, item)
					end
				end
				
				dataParam = {assoc{"DictID" : str.string(dictId), "AttrsData" : insData2, "ShowRecordInAttr":"1", "ShowRecordInSearch":"1"}}
				
				if (!recordIsFind)
					
					res = $KPODICTIONARIES.Utils.SaveValueToDictionary(prgCtx, dataParam)
					if (!res.ok)
						moveToErrors(folder, "SaveValueToDictionary: " + res.errMsg)
						CAPI.EndTransaction( con, CAPI.rollback ) 
						.errLog(str.format("File:[%1], $KPODICTIONARIES.Utils.SaveValueToDictionary, Error: %2", attrFilePath, res.errMsg))
						continue
					end
				end
				
				switch nodeIsFind
					case false // wasn't found
						
						// ctrate new WS
						res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStm) // get record of KPO_HR_Person_Main
						if (res.ok && length(res.data) > 0)
							Dynamic	migrationSettings = $KPOHR.SettingsUtils.getOldDataMigrateSettings(prgCtx)
							// agent settings
							res = $KPOHR.Utils.CreateEmployeeByXMLData(
									prgCtx,
									Str.StringToInteger(migrationSettings.data.dstTemplateWS_ID),
									Str.StringToInteger(migrationSettings.data.dstFolder_ID),
									"newWSNode_" + str.string(Date.DateInteger(Date.Now())) + "_" + str.string(Math.Random(1000000)),
									attrsForUpdate,
									migrationSettings)
							if (!res.ok)
								moveToErrors(folder, "CreateEmployeeByXMLData: " + res.errMsg)
								CAPI.EndTransaction( con, CAPI.rollback ) 
								.errLog(str.format("File:[%1], $KPOHR.Utils.CreateEmployeeByXMLData, Error: %2", attrFilePath, res.errMsg))
								continue
							end
							resultNode = res.node
						end
					end
					case true
						
						fillAttrs(prgCtx, resultNode, attrsForUpdate)
					end
				end
				
				// copying CV files to CS
				res = copyCv(prgCtx, resultNode, CVFiles, attrFilePath, checkRes.attrsMapSettings)
				if !res.ok
					moveToErrors(folder, "copyCv: " + res.errMsg)
					CAPI.EndTransaction( con, CAPI.rollback ) 
					.errLog(str.format("File:[%1], copyCv, Error: %2", folder, res.errMsg))
					continue
				end
				// history table
				String cvid = List.SetRemove(Str.Elements(folder, "\\"), "")[-1]
				res = addToHistoryTable(prgCtx, parseObj.fullname[1], parseObj.birthdate[1], Date.DateToString(CVFiles[1].modifyDate, "%Y-%m-%d"), cvid)
				if !res.ok
					moveToErrors(folder, "addToHistoryTable: " + res.errMsg)
					CAPI.EndTransaction( con, CAPI.rollback ) 
					.errLog(str.format("File:[%1], addToHistoryTable, Error: %2", folder, res.errMsg))
					continue
				end
				// move CV folder from "in" to "done"
				res = moveToDone(folder)
				if !res.ok
					moveToErrors(folder, "moveToDone: " + res.errMsg)
					CAPI.EndTransaction( con, CAPI.rollback ) 
					.errLog(str.format("File:[%1], moveToDone, Error: %2", folder, res.errMsg))
					continue
				end
				.infoLog(str.format("File successfully exported. %1",  attrFilePath))
				CAPI.EndTransaction( con, CAPI.COMMIT )
			end
			
			return assoc{"ok": true, "errMsg":""}
		end
		
		function Assoc moveToErrors(String src, String errMsg)
			assoc res = moveTo(src, "errors")
			if !res.ok
				return res
			end
			$SSCOMMON.Utils.AgentLog(errMsg, res.targetPath + "err.txt")
			return res
		end
		
		function Assoc moveToDone(String src)
			return moveTo(src, "done")
		end
		
		function Assoc moveToSkipped(String src)
			return moveTo(src, "skipped")
		end
		
		function assoc moveTo(String src, String target)
			List pathElements = List.SetRemove(Str.Elements(src, "\\"), "")
			// check wether the dir exists
			if !File.Exists( Str.Format("%1\%2\", Str.Join(pathElements[:-3]), target) )
				File.Create( Str.Format("%1\%2\", Str.Join(pathElements[:-3]), target) )
			end
			String targetPath = Str.Format("%1\%2\%3\", Str.Join(pathElements[:-3], "\"), target, pathElements[-1])
			if File.Exists( targetPath )
				$Kernel.FileUtils.DeleteRecursive(targetPath)
			end
			assoc retVal = $Kernel.FileUtils.MoveRecursive( src, targetPath)
			retVal.targetPath = targetPath
			return retVal
		end
		
		function void fillAttrs(Object prgCtx, Dynamic resultNode, assoc attrsForUpdate)
			
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem(resultNode.pSubType)
			assoc nodeData = llnode.NodeCategoriesGet(resultNode)
			if (nodeData.ok)
				
				assoc	attrData = nodeData.AttrData.fData,
						attrsDefData = nodeData.AttrData.fDefinitions
				list	cats = Assoc.Keys(attrData),
						updatingCategories = Assoc.keys(attrsForUpdate)
				boolean needUpdate = false;
				dynamic _value
				List cat
				for cat in cats
					
					if (cat[1] in updatingCategories)
						
						list keyAttrs = Assoc.keys(attrsForUpdate.(cat[1]))
						dynamic aID
						for aID in keyAttrs
							
							dynamic vv = attrData.(cat).Values[1].(aID).Values[1]
							list defs = attrsDefData.(cat).children
							integer aType
							dynamic def
							for def in defs
								
								if (def.ID == aID)
									aType = def.Type
									break
								end
							end
							switch aType
								
								case 620
									$KPODICTIONARIES.MultyUtils.updateValue(prgCtx, vv, attrsForUpdate.(cat[1]).(aID))
								end
								
								default
									_value = attrsForUpdate.(cat[1]).(aID)[1]
									nodeData.AttrData.fData.(cat).Values[1].(aID).Values = {_value}
									needUpdate = true
								end
							end
						end
					end
				end
				
				if (needUpdate)
					llnode.NodeCategoriesUpdate (resultNode, nodeData.AttrData)
				end
			end
		end
		
		function assoc checkStructureAndGetSettings(Object prgCtx)
			
			// get FTP storage settings
			dynamic FTPsettings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpohr', 'FTPStorage')
			
			assoc checkFTPFolder = .checkFolderStructure(prgCtx, FTPsettings, "IN")
			if (!checkFTPFolder.ok)
				return assoc{"ok":false, "errMsg": checkFTPFolder.errMsg}
			end
			list needFolders2Level = checkFTPFolder.needFolders2Level
			string inFile = FTPsettings.inFile
			
			assoc	attrsMapSettings = $KPOHR.SettingsUtils.getEmployeeAttrsMapSettings(prgCtx)
			if (!attrsMapSettings.ok)
				return assoc{"ok":false, "errMsg": attrsMapSettings.errMsg}
			end
			
			assoc checkedAttrsMapSettings = .checkAttrsMapSettings(attrsMapSettings)
			if (!checkedAttrsMapSettings.ok)
				return assoc{"ok":false, "errMsg": checkedAttrsMapSettings.errMsg}
			end
			
			list uniqueKeyData = checkedAttrsMapSettings.uniqueKeyData
			return assoc{"ok":true,
				"needFolders2Level":needFolders2Level,
				"inFile":inFile,
				"uniqueKeyData":uniqueKeyData,
				"attrsMapSettings":attrsMapSettings
				}
		end
		
		function assoc addToHistoryTable(object prgCtx, string fullname, string birthdate, String lastModifyDate, String cvid)
			
			string sqlStm = "insert into [KPO_HR_CV_Exported_History]([FullName], [BirthDate], [LastModifyDate], [CVID]) values (N'%1', N'%2', N'%3', N'%4')"
			sqlStm = str.format(sqlStm, fullname, birthdate, lastModifyDate, cvid)
			return $SSCommon.Utils.execSQL(prgCtx, this, sqlStm)
		end
		
		function boolean checkHistoryTable(object prgCtx, string fullname, string birthdate, String lastModifyDate)
			
			string sqlStm = "select [Id] from [KPO_HR_CV_Exported_History] where [FullName] = N'%1' and [BirthDate]=N'%2' and CONVERT(date, ExpDate) >= '%3'"
			sqlStm = str.format(sqlStm, fullname, birthdate, lastModifyDate)
			assoc res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStm)
			if (res.ok && Length(res.data) > 0)
				return true
			end
			
			return false
		end
		
		function assoc prepareAttrsDataForModify(object prgCtx, assoc parseObj, assoc attrsMapSettings, string attrFilePath)
			
			integer ii
			dynamic el
			string errMsg
			assoc attrsForUpdate = Assoc.CreateAssoc()
			for(ii = 1; ii <= length(attrsMapSettings.data.map); ii+=1)
				
				el = attrsMapSettings.data.map[ii]
				if (el.CatID > 0 && el.AttrID > 0)
					list parsedItemValues = {}
					dynamic _tv
					if (isFeature(parseObj, el.XMLTag))
						_tv = parseObj.(el.XMLTag)
					else
						errMsg = str.format("File:[%1], Error: XMLTag is missing for settings [%2].", attrFilePath, el.XMLTag)
						//.warnLog(errMsg)
						continue
					end
					dynamic _type = type(_tv)
					switch _type
						case listtype
							parsedItemValues = _tv
						end
						case Assoc.AssocType
							if (isFeature(_tv, el.XMLValueTag))
								if (type(_tv.(el.XMLValueTag)) == listtype)
									parsedItemValues = _tv.(el.XMLValueTag) 
								elseif (type(_tv.(el.XMLValueTag)) == Assoc.AssocType) 
									parsedItemValues = _tv.(el.XMLValueTag).(el.XMLValueTag) 
								else
									parsedItemValues = {}
								end
							else
								errMsg = str.format("File:[%1], Error: XMLValueTag is missing for settings [%2].", attrFilePath, el.XMLValueTag)
								//.warnLog(errMsg)
								continue
							end
						end
					end
					if (!isFeature(attrsForUpdate, el.CatID))
						attrsForUpdate.(el.CatID) = Assoc.CreateAssoc()
					end
					assoc head, resData, _fields
					string _tName, _tPk, getDataSql
					integer kk, vContentFieldID
					list refValues
					dynamic vContentField
					switch el.AttrType
						
						case 600
							
							head = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, el.dictId)
							if (!head.ok)
								errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData]-%2", attrFilePath, head.errMsg)
								.errLog(errMsg)
								continue
							end
							_fields = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, el.dictId)
							if (!_fields.ok)
								errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.GetDictionaryFields]-%2", attrFilePath, _fields.errMsg)
								.errLog(errMsg)
								continue
							end
							_tName = head.DictHeader.('_en_US').TableName
							_tPk = head.DictHeader.('_en_US').pK
							vContentFieldID = el.DictFieldID
							vContentField = ""
							for(kk = 1; kk <= Length(_fields.value); kk+=1)
								if (_fields.value[kk].ID == vContentFieldID)
									vContentField = _fields.value[kk]
									break
								end
							end
							if (vContentField.InternalDataType == "DictRef" && vContentField.refDictId)
								
								head = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, vContentField.refDictId)
								if (!head.ok)
									errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData]-%2", attrFilePath, head.errMsg)
									.errLog(errMsg)
									continue
								end
								_fields = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, vContentField.refDictId)
								if (!_fields.ok)
									errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.GetDictionaryFields]-%2", attrFilePath, _fields.errMsg)
									.errLog(errMsg)
									continue
								end
								_tName = head.DictHeader.('_en_US').TableName
								_tPk = head.DictHeader.('_en_US').pK
							end
							
							getDataSql = str.format(
								" select [%1] from [%2] where [%3] in ('%4') ",
								_tPk, _tName, vContentField.InternalAttrName, Str.Join(parsedItemValues, ''','''))
							resData = $SSCommon.Utils.execSQL(prgCtx, this, getDataSql)
							refValues = {}
							if (resData.ok)
								if (Length(resData.data) > 0)
									for(kk = 1; kk <= Length( resData.data); kk+=1)
										integer __v =  resData.data[kk].(_tPk)
										refValues = list.setAdd(refValues, __v)
									end
									attrsForUpdate.(el.CatID).(el.AttrID) = refValues
								end
							else
								continue
							end
						end
						case 620
							head = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, el.dictId)
							if (!head.ok)
								errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData]-%2", attrFilePath, head.errMsg)
								.errLog(errMsg)
								continue
							end
							if (!_fields.ok)
								_fields = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, el.dictId)
							else
								errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.GetDictionaryFields]-%2", attrFilePath, _fields.errMsg)
								.errLog(errMsg)
								continue
							end
							_tName = head.DictHeader.('_en_US').TableName
							_tPk = head.DictHeader.('_en_US').pK
							vContentFieldID = el.DictFieldID
							vContentField = ""
							for(kk = 1; kk <= Length(_fields.value); kk+=1)
								if (_fields.value[kk].ID == vContentFieldID)
									vContentField = _fields.value[kk].InternalAttrName
									break
								end
							end
							getDataSql = str.format(
								" select [%1] from [%2] where [%3] in ('%4') ",
								_tPk, _tName, vContentField, Str.Join(parsedItemValues, ''','''))
							resData = $SSCommon.Utils.execSQL(prgCtx, this, getDataSql)
							refValues = {}
							if (resData.ok)
								if (Length(resData.data) > 0)
									for(kk = 1; kk <= Length( resData.data); kk+=1)
										
										integer _vv = resData.data[kk].(_tPk)
										refValues = list.setAdd(refValues, _vv)
									end
									attrsForUpdate.(el.CatID).(el.AttrID) = refValues
								end
							else
								continue
							end
						end
						case  10058, 630, -7, 13 //Date
							
							if (parsedItemValues[1])
								parsedItemValues[1] = Date.StringToDate(parsedItemValues[1], '%d/%m/%Y')
							end
							attrsForUpdate.(el.CatID).(el.AttrID) = parsedItemValues
						end
						default
							attrsForUpdate.(el.CatID).(el.AttrID) = parsedItemValues
						end
					end
				end
			end
			if (length(assoc.keys(attrsForUpdate)) > 0)
				return assoc{"ok":true, "data":attrsForUpdate}
			else
				return assoc{"ok":false, "errMsg":"Wrong XML file. Could not match tags values."}
			end
		end
		
		function assoc getPreparedDataForModifyMainDictionary(object prgCtx, recarray insData, assoc attrsMapSettings, assoc parseObj, string attrFilePath)
			integer j, k
			string errMsg
			assoc res
			for(j = 1; j<=Length(insData); j+=1)
				if (insData[j].IsAPrimaryKey == 1)
					RecArray.DropRecord(insData, j)
					break
				end
			end
			
			RecArray.AddField(insData, 'attrDisplayValue')
			RecArray.AddField(insData, 'attrValue')
			
			for(j = 1; j<=Length(insData); j+=1)
				for(k = 1; k <= length(attrsMapSettings.data.map); k+=1)
					dynamic mapItem = attrsMapSettings.data.map[k]
					if (attrsMapSettings.data.map[k].DictID == insData[j].DictID && 
						 attrsMapSettings.data.map[k].DictFieldID == insData[j].ID
					)
						switch insData[j].InternalDataType
							case "String"
								dynamic xmlT = mapItem.XMLTag
								if (!isFeature(parseObj, xmlT))
									continue
								end
								string _sv = parseObj.(xmlT)[1]
								insData[j].attrValue = (_sv) ? _sv :'undefined'
							end
							case "Integer"
								if (!isFeature(parseObj, attrsMapSettings.data.map[k].XMLTag))
									continue
								end
								dynamic _iv = parseObj.(attrsMapSettings.data.map[k].XMLTag)[1] 
								insData[j].attrValue = (_iv) ? _iv :'undefined'
							end
							case "Date" 
								if (!isFeature(parseObj, attrsMapSettings.data.map[k].XMLTag))
									continue
								end
								string _dIniV = parseObj.(attrsMapSettings.data.map[k].XMLTag)[1]
								string _dv = Date.DateToString(Date.StringToDate(_dIniV, '%d/%m/%Y'), '%Y-%m-%d')
								insData[j].attrValue = (_dv) ? _dv :'undefined'
							end
							case "DictRef"
								if (!isFeature(parseObj, attrsMapSettings.data.map[k].XMLTag))
									continue
								end
								dynamic _insItem = insData[j]
								integer refDictID = _insItem.refDictID
								dynamic _refV = parseObj.(attrsMapSettings.data.map[k].XMLTag)[1]
								
								if (type(_refV) == ListType)
									dynamic _rV = undefined
									if (length(_refV) > 0 && isDefined(_refV[1]))
										_refV = _refV[1]
									else
										_refV = _rV
									end
								end
								
								assoc ref_headData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, refDictID)
								string ref_pk, ref_TableName
								if (ref_headData.ok)
									ref_TableName = ref_headData.DictHeader.('_en_US').TableName
									ref_pk = ref_headData.DictHeader.('_en_US').pK
								else
									errMsg = str.format("File:[%1], Error: Ref-[$KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData]-%2", attrFilePath, ref_headData.errMsg)
									.errLog(errMsg)
								end
								string refSql = str.format("select [%1] ref_pk from [%2] where [%3]=N'%4'", ref_pk, ref_TableName, _insItem.InternalAttrName, _refV)
								//string refSql = str.format("select [%1] ref_pk from [%2] where [%1]=N'%3'", ref_pk, ref_TableName, _refV)
								
								res = $SSCommon.Utils.execSQL(prgCtx, this, refSql)
								if (res.ok)
									if (length(res.data) > 0)
										insData[j].attrValue = str.string(res.data[1].ref_pk)
									else
										insData[j].attrValue = 'undefined'
									end
								else
									errMsg = str.format("File:[%1], SQL Error: %2", attrFilePath, res.errMsg)
									.errLog(errMsg)
									continue
								end
							end
							default
								insData[j].attrValue = 'undefined'
							end
						end
					end
				end
				if (isUndefined(insData[j].attrValue))
					insData[j].attrValue = 'undefined'
				end
			end
			return assoc{"insData":insData}
		end
		
		function assoc getMainDictionaryRecordForUpdate(object prgCtx, list uniqueKeyData, assoc parseObj, string attrFilePath)
			
			integer j
			integer dictId = uniqueKeyData[1].DictID
			string	errMsg, dTableName = ""
			assoc fieldsData = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, dictId)
			if (!fieldsData.ok)
				errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.GetDictionaryFields]-%2", attrFilePath, fieldsData.errMsg)
				.errLog(errMsg)
				return assoc{"ok":false, "errMsg": errMsg}
			end
			assoc headData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, dictId)
			string pk 
			if (headData.ok)
				dTableName = headData.DictHeader.('_en_US').TableName
				pk = headData.DictHeader.('_en_US').pK
			else
				errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData]-%2", attrFilePath, headData.errMsg)
				.errLog(errMsg)
				return assoc{"ok":false, "errMsg": errMsg}
			end
			integer k = 1
			string innerStr = "", whereStr = "where 1 = 1 ", sqlStm = str.format("select cast(t0.Attr_RecordID as nvarchar(16)) as Attr_StrRecordID, * from [%1] t0 ", dTableName)
			for(j = 1; j <= length(uniqueKeyData); j+=1)
				dynamic itm = uniqueKeyData[j]
				dynamic df 
				for(k = 1; k <= length(fieldsData.value); k+=1)
					df = fieldsData.value[k]
					if (itm.DictFieldID == df.ID)
						break
					end
				end
				if (!isFeature(parseObj, itm.XMLTag))
					errMsg = str.format("File:[%1], XML Error: %2", attrFilePath, "File not contain required tags.")
					.errLog(errMsg)
					return assoc{"ok":false, "errMsg": errMsg}
				end
				switch df.InternalDataType
					case "String"
						string sv =  parseObj.(itm.XMLTag)[1]
						if (sv && sv != '?')
							whereStr += str.format(" and t0.[%1] = N'%2' ", df.InternalAttrName, sv)
						else
							whereStr += str.format(" and (t0.[%1] is null or t0.[%1] = '' or t0.[%1] = N'NULL') ", df.InternalAttrName)
						end
					end
					case "Integer"
						dynamic iv =  parseObj.(itm.XMLTag)[1]
						if (iv)
							whereStr += str.format(" and t0.[%1] = %2 ", df.InternalAttrName, iv)
						else
							whereStr += str.format(" and t0.[%1] is null ", df.InternalAttrName)
						end
					end
					case "Date" 
						string dIniV = parseObj.(itm.XMLTag)[1]
						string dv = Date.DateToString(Date.StringToDate(dIniV, '%d/%m/%Y'), '%Y-%m-%d')
						if (dv)
							whereStr += str.format(" and t0.[%1] = '%2' ", df.InternalAttrName, dv)
						else
							whereStr += str.format(" and t0.[%1] is null ", df.InternalAttrName)
						end
					end
					case "DictRef"
						echo(111)
					end
				end
			end
			sqlStm = sqlStm + innerStr + whereStr
			Assoc res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStm)	
			boolean recordIsFind = false
			integer pkValue
			if (res.ok)
				if (length(res.data) > 0)
					recordIsFind = true
					pkValue = res.data[1].(pk)
				end
			else
				errMsg = str.format("File:[%1], SQL Error: %2", attrFilePath, res.errMsg)
				.errLog(errMsg)
				return assoc{"ok":false, "errMsg": errMsg}
			end
			return assoc{"ok":true, "errMsg":"", "recordIsFind":recordIsFind, "pkValue":pkValue, "pk":pk, "fieldsData":fieldsData.value, "sqlStm": sqlStm}
		end
		
		function assoc parse(string path)
			SAXParser	parser = SAXParser.New()
			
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
			
			parser.parse(path)
			
			Dynamic root = sax.fNodeStack.Top()
			
			Assoc  data
			
			data = $KPOHR.XMLUtils.XMLToAssoc(root, data, 1)
			
			return data
		end
		
		function assoc copyCv(Object prgCtx, Dynamic resultNode, list CVFiles, String attrFilePath, Dynamic attrsMapSettings)
			
			//if (IsDefined(resultNode) && IsNotError(resultNode)/* && nodeIsFind == false*/)
					
				assoc cv
				for cv in CVFiles
					
					string pFiletype = ''
					integer ind = Str.Rchr(cv.file, '.')
					if (ind > 0)
						pFiletype = Str.Upper((cv.file)[ind + 1 :])
					else
						pFiletype = ''
					end
					list _fileNameParts = str.elements(cv.file, '\\')
					string _fileName = _fileNameParts[length(_fileNameParts)]
					assoc addAttachRes = $KPOHR.FileUtils.createNewNode (
						prgCtx.Dsession().fSession,
						resultNode, 
						144, 
						(_fileName) ? _fileName : 'undefinedAttachment',
						cv.file,
						pFiletype, 
						attrsMapSettings)
					if (!addAttachRes.ok)
						
						.errLog(str.format("File:[%1], Error: adding attach of path [%2]", attrFilePath, cv.file))
						return addAttachRes
					end
				end
			//end
			return assoc{"ok":true, "errMsg":Undefined}
		end
	endscript
	
	script ExportAttibutesOfXMLMap
		function assoc ExportAttibutesOfXMLMap(object prgCtx)
			
			string	errMsg
			assoc	ret = assoc{"ok": true, "errMsg":""}
			integer i = 1
			
			// get FTP storage settings
			dynamic FTPsettings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpohr', 'FTPStorage')
			
			assoc checkFTPFolder = .checkFolderStructure(prgCtx, FTPsettings, "IN")
			if (!checkFTPFolder.ok)
				return assoc{"ok":false, "errMsg": checkFTPFolder.errMsg}
			end
			list needFolders2Level = checkFTPFolder.needFolders2Level
			string inFile = FTPsettings.inFile
			
			assoc	attrsMapSettings = $KPOHR.SettingsUtils.getAttrsMapSettings(prgCtx)
			if (!attrsMapSettings.ok)
				return assoc{"ok":false, "errMsg": attrsMapSettings.errMsg}
			end
			
			assoc checkedAttrsMapSettings = .checkAttrsMapSettings(attrsMapSettings)
			if (!checkedAttrsMapSettings.ok)
				return assoc{"ok":false, "errMsg": checkedAttrsMapSettings.errMsg}
			end
			
			list uniqueKeyData = checkedAttrsMapSettings.uniqueKeyData
			assoc parseObj
			dynamic el
			
			for(i = 1; i <= length(needFolders2Level); i+=1)
				
				list CVFiles = .getCVFiles(needFolders2Level[i], inFile)
				string attrFilePath = needFolders2Level[i] + inFile
				
				parseObj = parse(attrFilePath)
				
				if (length(assoc.keys(parseObj)) == 0) // if parse error
					errMsg = str.format("File:[%1], Error: File is incorrect.", attrFilePath)
					.errLog(errMsg)
					continue
				end
				
				integer ii
				assoc attrsForAfterAdd = Assoc.CreateAssoc()
				for(ii = 1; ii <= length(attrsMapSettings.data.map); ii+=1)
					el = attrsMapSettings.data.map[ii]
					if (el.IsMainDict != 1 && el.CatID > 0 && el.AttrID > 0)
						list parsedItemValues = {}
						dynamic _tv
						if (isFeature(parseObj, el.XMLTag))
							_tv = parseObj.(el.XMLTag)
						else
							errMsg = str.format("File:[%1], Error: XMLTag is missing for settings [%2].", attrFilePath, el.XMLTag)
							//.warnLog(errMsg)
							continue
						end
						dynamic _type = type(_tv)
						switch _type
							case listtype
								parsedItemValues = _tv
							end
							case Assoc.AssocType
								if (isFeature(_tv, el.XMLValueTag))
									if (type(_tv.(el.XMLValueTag)) == listtype)
										parsedItemValues = _tv.(el.XMLValueTag)
									elseif (type(_tv.(el.XMLValueTag)) == Assoc.AssocType)
										parsedItemValues = _tv.(el.XMLValueTag).(el.XMLValueTag)
									else
										parsedItemValues ={}
									end
								else
									errMsg = str.format("File:[%1], Error: XMLValueTag is missing for settings [%2].", attrFilePath, el.XMLValueTag)
									//.warnLog(errMsg)
									continue
								end
							end
						end
						if (!isFeature(attrsForAfterAdd, el.CatID))
							attrsForAfterAdd.(el.CatID) = Assoc.CreateAssoc()
						end
						switch el.AttrType
							case 620
								assoc head
								if (!head.ok)
									head = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, el.dictId)
								else
									errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData]-%2", attrFilePath, head.errMsg)
									//.warnLog(errMsg)
									continue
								end
								assoc _fields
								if (!_fields.ok)
									_fields = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, el.dictId)
								else
									errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.GetDictionaryFields]-%2", attrFilePath, _fields.errMsg)
									//.warnLog(errMsg)
									continue
								end
								string _tName = head.DictHeader.('_en_US').TableName
								string _tPk = head.DictHeader.('_en_US').pK
								integer kk, vContentFieldID = el.DictFieldID
								string vContentField = ""
								for(kk = 1; kk <= Length(_fields.value); kk+=1)
									if (_fields.value[kk].ID == vContentFieldID)
										vContentField = _fields.value[kk].InternalAttrName
										break
									end
								end
								string getDataSql = str.format(
									" select [%1] from [%2] where [%3] in ('%4') ",
									_tPk, _tName, vContentField, Str.Join(parsedItemValues, ''','''))
								Assoc resData = $SSCommon.Utils.execSQL(prgCtx, this, getDataSql)
								list refValues
								if (resData.ok)
									if (Length(resData.data) > 0)
										for(kk = 1; kk <= Length( resData.data); kk+=1)
											refValues = list.setAdd(refValues, resData.data[kk].(_tPk))
										end
									end
								else
									continue
								end
								attrsForAfterAdd.(el.CatID).(el.AttrID) = refValues
							end
							default
								attrsForAfterAdd.(el.CatID).(el.AttrID) = parsedItemValues
							end
						end
					end
				end
				
				// start exporting
				// 1) Find record from "main dictionary" by unique key fields -- begin
				integer j
				integer dictId = uniqueKeyData[1].DictID
				string	dTableName = ""
				assoc fieldsData = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, dictId)
				if (!fieldsData.ok)
					errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.GetDictionaryFields]-%2", attrFilePath, fieldsData.errMsg)
					.errLog(errMsg)
					continue
				end
				assoc headData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, dictId)
				string pk 
				if (headData.ok)
					dTableName = headData.DictHeader.('_en_US').TableName
					pk = headData.DictHeader.('_en_US').pK
				else
					errMsg = str.format("File:[%1], Error: [$KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData]-%2", attrFilePath, headData.errMsg)
					.errLog(errMsg)
					continue
				end
				integer k = 1
				string innerStr = "", whereStr = "where 1 = 1 ", sqlStm = str.format("select cast(t0.Attr_RecordID as nvarchar(16)) as Attr_StrRecordID, * from [%1] t0 ", dTableName)
				for(j = 1; j <= length(uniqueKeyData); j+=1)
					dynamic itm = uniqueKeyData[j]
					dynamic df 
					for(k = 1; k <= length(fieldsData.value); k+=1)
						df = fieldsData.value[k]
						if (itm.DictFieldID == df.ID)
							break
						end
					end
					switch df.InternalDataType
						case "String"
							string sv =  parseObj.(itm.XMLTag)[1]
							whereStr += str.format(" and t0.[%1] = N'%2' ", df.InternalAttrName, sv) 
						end
						case "Integer"
							dynamic iv =  parseObj.(itm.XMLTag)[1]
							whereStr += str.format(" and t0.[%1] = %2 ", df.InternalAttrName, iv) 
						end
						case "Date" 
							string dIniV = parseObj.(itm.XMLTag)[1]
							string dv = Date.DateToString(Date.StringToDate(dIniV, '%d/%m/%Y'), '%Y-%m-%d')
							whereStr += str.format(" and t0.[%1] = '%2' ", df.InternalAttrName, dv) 
						end
						case "DictRef"
							echo(111)
						end
					end
				end
				sqlStm = sqlStm + innerStr + whereStr
				Assoc res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStm)	
				boolean recordIsFind = false
				integer pkValue
				if (res.ok)
					if (length(res.data) > 0)
						recordIsFind = true 
						pkValue = res.data[1].(pk)
					end
				else
					errMsg = str.format("File:[%1], SQL Error: %2", attrFilePath, res.errMsg)
					.errLog(errMsg)
					continue
				end
				// 1) Find record from "main dictionary" by unique key fields -- end
				
				// first we preparing data for (insert/update) -- begin
				recArray insData = fieldsData.value
				for(j = 1; j<=Length(insData); j+=1)
					if (insData[j].IsAPrimaryKey == 1)
						RecArray.DropRecord(insData, j)
						break
					end
				end
				
				RecArray.AddField(insData, 'attrDisplayValue')
				RecArray.AddField(insData, 'attrValue')
				
				for(j = 1; j<=Length(insData); j+=1)
					for(k = 1; k <= length(attrsMapSettings.data.map); k+=1)
						dynamic mapItem = attrsMapSettings.data.map[k]
						if (attrsMapSettings.data.map[k].DictID == insData[j].DictID && 
							 attrsMapSettings.data.map[k].DictFieldID == insData[j].ID
						)
							switch insData[j].InternalDataType
								case "String"
									dynamic xmlT = mapItem.XMLTag
									if (!isFeature(parseObj, xmlT))
										continue
									end
									string _sv = parseObj.(xmlT)[1]
									insData[j].attrValue = (_sv) ? _sv :'undefined'
								end
								case "Integer"
									if (!isFeature(parseObj, attrsMapSettings.data.map[k].XMLTag))
										continue
									end
									dynamic _iv = parseObj.(attrsMapSettings.data.map[k].XMLTag)[1] 
									insData[j].attrValue = (_iv) ? _iv :'undefined'
								end
								case "Date" 
									if (!isFeature(parseObj, attrsMapSettings.data.map[k].XMLTag))
										continue
									end
									string _dIniV = parseObj.(attrsMapSettings.data.map[k].XMLTag)[1]
									string _dv = Date.DateToString(Date.StringToDate(_dIniV, '%d/%m/%Y'), '%Y-%m-%d')
									insData[j].attrValue = (_dv) ? _dv :'undefined'
								end
								case "DictRef"
									if (!isFeature(parseObj, attrsMapSettings.data.map[k].XMLTag))
										continue
									end
									dynamic _insItem = insData[j]
									integer refDictID = _insItem.refDictID
									dynamic _refV = parseObj.(attrsMapSettings.data.map[k].XMLTag)[1]
									
									assoc ref_headData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, refDictID) 
									string ref_pk, ref_TableName
									if (ref_headData.ok)
										ref_TableName = ref_headData.DictHeader.('_en_US').TableName
										ref_pk = ref_headData.DictHeader.('_en_US').pK
									else
										errMsg = str.format("File:[%1], Error: Ref-[$KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData]-%2", attrFilePath, ref_headData.errMsg)
										.errLog(errMsg)
									end
									string refSql = str.format("select [%1] ref_pk from [%2] where [%3]=N'%4'", ref_pk, ref_TableName, _insItem.InternalAttrName, _refV)
									res = $SSCommon.Utils.execSQL(prgCtx, this, refSql)
									if (res.ok)
										if (length(res.data) > 0)
											insData[j].attrValue = str.string(res.data[1].ref_pk)
										else
											insData[j].attrValue = 'undefined'
										end
									else
										errMsg = str.format("File:[%1], SQL Error: %2", attrFilePath, res.errMsg)
										.errLog(errMsg)
										continue
									end
								end
								default
									insData[j].attrValue = 'undefined'
								end
							end
						end
					end
					if (isUndefined(insData[j].attrValue))
						insData[j].attrValue = 'undefined'
					end
				end
				
				DAPINODE resultNode
				// first we preparing data for (insert/update) -- end
				switch recordIsFind
					case true // was found
						list dataParam = {assoc{"DictID" : str.string(dictId), "AttrsData" : insData, "ShowRecordInAttr":"1", "ShowRecordInSearch":"1" }}
						res = $KPODICTIONARIES.Utils.SaveValueToDictionary(prgCtx, dataParam, pk, pkValue)
						dynamic oldBinderData = $KPOHR.Utils.GetBinderByPersonID(prgCtx, pkValue)
						integer oldBinderID
						if (oldBinderData.ok && Length(oldBinderData.value) > 0)
							oldBinderID = oldBinderData.value[1].DataID
							resultNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, oldBinderID)
						else
							recordIsFind = false
						end
					end
					case false // wasn't found
						// add new record to dictionary
						list dataParam = {assoc{"DictID" : str.string(dictId), "AttrsData" : insData, "ShowRecordInAttr":"1", "ShowRecordInSearch":"1" }}
						res = $KPODICTIONARIES.Utils.SaveValueToDictionary(prgCtx, dataParam)
						if (!res.ok)
							errMsg = str.format("File:[%1], $KPODICTIONARIES.Utils.SaveValueToDictionary, Error: %2", attrFilePath, res.errMsg)
							.errLog(errMsg)
							continue
						end
					end
				end
				
				switch recordIsFind
					case false // wasn't found
						// ctrate new binder
						res = $SSCommon.Utils.execSQL(prgCtx, this, sqlStm)
						if (res.ok && length(res.data) > 0)
							Dynamic 	commonSettings = $KPOHR.Utils.GetPersonnelRegisterSettings(prgCtx)
							// agent settings
							Dynamic		settings	=	CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpohr', 'SynchronizationAgentSettings')
							res = $KPOHR.Utils.createBinderByRecord(prgCtx, res.data[1], commonSettings, settings)
							if (res.ok)
								resultNode = res.node
							else
								errMsg = str.format("File:[%1], $KPOHR.Utils.createBinderByRecord, Error: %2", attrFilePath, res.errMsg)
								.errLog(errMsg)
								continue
							end
						end
					end
				end
				if (!isDefined(resultNode) || !isNotError(resultNode))
					errMsg = str.format("File:[%1], Error: incorrect result node", attrFilePath)
					.errLog(errMsg)
					continue
				end
				// add attributes values
				object llnode = $LLIAPI.LLNodeSubsystem.GetItem(resultNode.pSubType)
				assoc nodeData = llnode.NodeCategoriesGet(resultNode)
				if (nodeData.ok)
					assoc attrData = nodeData.AttrData.fData
					assoc attrsDefData = nodeData.AttrData.fDefinitions
					list cats = Assoc.Keys(attrData)
					
					boolean needUpdate = false;
					list updatingCategories = Assoc.keys(attrsForAfterAdd)
					for(ii = 1; ii <= Length(cats); ii+=1)
						if (cats[ii][1] in updatingCategories)
							list keyAttrs = Assoc.keys(attrsForAfterAdd.(cats[ii][1]))
							integer jj
							for(jj = 1; jj <= Length(keyAttrs); jj+=1)
								dynamic aID = keyAttrs[jj]
								dynamic vv = attrData.(cats[ii]).Values[1].(aID).Values[1]
								list defs = attrsDefData.(cats[ii]).children 
								integer kk, aType
								for (kk = 1; kk<=Length(defs); kk+=1)
									if (defs[kk].ID == aID)
										aType = defs[kk].Type
										break
									end
								end
								switch aType
									case 620
										$KPODICTIONARIES.MultyUtils.updateValue(prgCtx, vv, attrsForAfterAdd.(cats[ii][1]).(aID))
									end
									
									default
										//attrData.(cats[ii]).Values[1].(aID).Values = vv
										//needUpdate = true
									end
								end
							end
						end
					end
					if (needUpdate)
						llnode.NodeCategoriesUpdate (resultNode, attrData)
					end
				end 
				if (Isdefined(resultNode) && IsNotError(resultNode))
					for(ii = 1; ii <= Length(CVFiles); ii+=1)
						string pFiletype = ''
						integer ind = Str.Rchr(CVFiles[ii], '.')
						if (ind > 0)
							pFiletype = Str.Upper(CVFiles[ii][ind + 1 :])
						else
							pFiletype = ''
						end
						assoc addAttachRes = $KPOHR.FileUtils.createNewNode (
							prgCtx.Dsession().fSession,
							resultNode,
							144,
							'newAttachment',
							CVFiles[ii], 
							pFiletype)
						if (!addAttachRes.ok)
							errMsg = str.format("File:[%1], Error: adding attach of path [%2]", attrFilePath, CVFiles[ii])
							.errLog(errMsg)
						end
					end
				end
			end
			return ret
		end
		
		function assoc parse(string path)
			SAXParser	parser = SAXParser.New()
			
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
			
			parser.parse(path)
			
			Dynamic root = sax.fNodeStack.Top()
		
			Assoc  data
			
			data = $KPOHR.XMLUtils.XMLToAssoc(root, data, 1)
			
			return data
		end
	endscript
		
	function assoc checkAttrsMapSettings(assoc attrsMapSettings)
		string errMsg
		if (attrsMapSettings.ok && !attrsMapSettings.data.csObjectType)
			errMsg = "Parameter 'CS Object type' is not specified in settings"
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end
		
		if (attrsMapSettings.ok && !attrsMapSettings.data.rootFolder_ID)
			errMsg = "Parameter 'Root folder' is not specified in settings"
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end
		
		if (attrsMapSettings.ok && (!attrsMapSettings.data.map || Length(attrsMapSettings.data.map) == 0))
			errMsg = "Map of attributes is not specified in settings"
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end 
		
		list uniqueKeyData
		dynamic el
		integer i = 1
		for(i = 1; i <= length(attrsMapSettings.data.map); i+=1)
			el = attrsMapSettings.data.map[i]
			if (el.Iskey == 1 && el.IsMainDict == 1)
				uniqueKeyData = list.setAdd(uniqueKeyData, el)
			end
		end
		
		if (Length(uniqueKeyData) == 0)
			errMsg = "Parameter 'unique key' is not specified in settings"
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end 	
		return assoc{"ok":true, "uniqueKeyData":uniqueKeyData, "errMsg":""}
	end
	
	function assoc checkFolderStructure(object prgCtx, dynamic FTPsettings, String folder)
		string	errMsg
		
		if (!isdefined(FTPsettings) || !isNotError(FTPsettings))
			errMsg = "Settings for FTP storage is not saved."
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end
		
		if (!isFeature(FTPsettings, Str.Lower(folder)) || !!!FTPsettings.out)
			
			errMsg = str.format("Settings for FTP ""%1"" folder is not saved.", Str.Upper(folder))
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end
		
		if (!isFeature(FTPsettings, 'outFile') || !!!FTPsettings.inFile)
			errMsg = str.format("Settings for FTP ""%1"" folder is not saved.", Str.Upper(folder))
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end
		string inFile = FTPsettings.inFile
		string inPath = FTPsettings.(Str.Lower(folder))
		inPath = Str.ReplaceAll(inPath,'/','\')
		list f = Str.elements(inPath, file.Separator())
		
		if (length(f) < 2)
			errMsg = str.format("Settings for FTP ""%1"" folder is not valid.", Str.Upper(folder))
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end
		
		integer i = 1
		string p = ""
		for(i = 1; i <= length(f); i+=1)
			p = p + f[i] + file.Separator()
			if (!file.Exists(p))
				file.create(p)
			end
		end
		if (!file.Exists(p))
			errMsg = str.format("FTP ""%1"" folder is not exist.", Str.Upper(folder))
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end
		list subObjects2level = File.FileList(p)
		list needFolders2Level = {}
		for(i = 1; i <= length(subObjects2level); i+=1)
			string o = subObjects2level[i]
			if (File.IsDir(o) && File.Exists(o + inFile))
				needFolders2Level = list.setAdd(needFolders2Level, o)
			end
		end 
		if (length(needFolders2Level) == 0)
			errMsg = "No attribute import folders were found."
			.errLog(errMsg)
			return assoc{"ok":false, "errMsg": errMsg}
		end
		
		return assoc{"ok": true, "needFolders2Level":needFolders2Level,"errMsg":""}
	end
	
	function assoc CreateXMLDictionariesFile(object prgCtx)
		Assoc		ret = assoc{"ok": true, "errMsg":""}
		string		space = "    "
		// get FTP storage settings
		dynamic FTPsettings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'kpohr', 'FTPStorage')
		if (!isdefined(FTPsettings) || !isNotError(FTPsettings))
			return assoc{"ok":false, "errMsg": "Settings for FTP storage is not saved."}
		end
		
		if (!isFeature(FTPsettings, 'out') || !!!FTPsettings.out)
			return assoc{"ok":false, "errMsg": "Settings for FTP ""OUT"" folder is not saved."}
		end
		
		if (!isFeature(FTPsettings, 'outFile') || !!!FTPsettings.outFile)
			return assoc{"ok":false, "errMsg": "Settings for FTP ""OUT"" file is not saved."}
		end
		string outFile = FTPsettings.outFile
		string outPath = FTPsettings.out
		outPath = Str.ReplaceAll(outPath,'/','\')
		list f = Str.elements(outPath, file.Separator())
		
		if (length(f) < 2)
			return assoc{"ok":false, "errMsg": "Settings for FTP ""OUT"" folder is not valid."}
		end
		
		integer i = 1
		string p = ""
		for(i = 1; i <= length(f); i+=1)
			p = p + f[i] + file.Separator()
			if (!file.Exists(p))
				file.create(p)
			end
		end
		if (!file.Exists(p))
			return assoc{"ok":false, "errMsg": "FTP ""OUT"" folder is not exist."}
		end
		
		string outFileFullPath = p + outFile
		if (file.Exists(outFileFullPath))
			boolean ch = File.Delete(outFileFullPath)
			if (!ch)
				return assoc{"ok":false, "errMsg": "Output file can not be deleted."}
			end
			File.Create(outFileFullPath)
		else
			File.Create(outFileFullPath)
		end
		
		if (!file.Exists(outFileFullPath))
			return assoc{"ok":false, "errMsg": "FTP ""OUT"" file is not exist."}
		end
		
		assoc dictionariesMapSettings = $KPOHR.SettingsUtils.getDictionariesMapSettings(prgCtx)
		if (!dictionariesMapSettings.ok)
			return assoc{"ok":false, "errMsg": dictionariesMapSettings.errMsg}
		end
		
		if (!isFeature(dictionariesMapSettings, 'data') ||
			!isfeature(dictionariesMapSettings.data, 'map') ||
			!(length(dictionariesMapSettings.data.map) > 0))
			return assoc{"ok":false, "errMsg": "No one of dictionaries was not specified in settings."}
		end
		
		if (!isFeature(dictionariesMapSettings, 'data') ||
			!isfeature(dictionariesMapSettings.data, 'tags'))
			return assoc{"ok":false, "errMsg": "Tags section was not specified in settings."}
		end
		
		if (!(isFeature(dictionariesMapSettings.data.tags, 'columnTag') && 
				isDefined(dictionariesMapSettings.data.tags.columnTag) && 
				dictionariesMapSettings.data.tags.columnTag != "") ||
			!(isFeature(dictionariesMapSettings.data.tags, 'dictionaryTag') && 
				isDefined(dictionariesMapSettings.data.tags.dictionaryTag) && 
				dictionariesMapSettings.data.tags.dictionaryTag != "") ||
			!(isFeature(dictionariesMapSettings.data.tags, 'recordTag') && 
				isDefined(dictionariesMapSettings.data.tags.recordTag) && 
				dictionariesMapSettings.data.tags.recordTag != "") ||
			!(isFeature(dictionariesMapSettings.data.tags, 'rootTag') && 
				isDefined(dictionariesMapSettings.data.tags.rootTag) && 
				dictionariesMapSettings.data.tags.rootTag != "")
		 )
			return assoc{"ok":false, "errMsg": "Some XML tags was not specified in settings."}
		end
		string	columnTag = dictionariesMapSettings.data.tags.columnTag,
				dictionaryTag = dictionariesMapSettings.data.tags.dictionaryTag,
				recordTag = dictionariesMapSettings.data.tags.recordTag,
				rootTag = dictionariesMapSettings.data.tags.rootTag
		list	dictsMap = dictionariesMapSettings.data.map
		// File has been created. Start fill content
		File	of
		of = file.Open(outFileFullPath, File.WriteMode)
		File.Write(of, "<?xml version=""1.0"" encoding=""utf-8""?>" + Str.EOL())
		File.Write(of, str.format("<%1>", rootTag) + Str.EOL())
		for(i = 1; i<=length(dictsMap); i+=1)
			assoc mapData = dictsMap[i]
			if (!(isFeature(mapData, "Enabled") && isDefined(mapData.Enabled) && mapData.Enabled == 1 && 
					isFeature(mapData, "DictID") && isDefined(mapData.DictID) && 
					isFeature(mapData, "DictName") && isDefined(mapData.DictName) && 
					isFeature(mapData, "KeyField") && isDefined(mapData.KeyField) &&
					isFeature(mapData, "fields") && isDefined(mapData.fields) && length(mapData.fields) > 0)
			)
				continue
			end
			assoc dictFieldsData = $KPODICTIONARIES.Utils.GetDictionaryFields(prgCtx, mapData.DictID)
			if (!dictFieldsData.ok)
				continue
			end
			integer j = 1
			dynamic field
			string	keyFieldName = ""
			for(j=1; j<=length(dictFieldsData.value); j+=1)
				field = dictFieldsData.value[j] 
				if (field.ID == mapData.KeyField)
					keyFieldName = field.DisplayAttrName
					break
				end
			end
			if (!(isDefined(keyFieldName) && keyFieldName != ""))
				continue
			end 
			
			assoc dictAssocData = $KPODICTIONARIES.Utils.getCurrentDictionaryData(prgCtx, mapData.DictID)
			if (!dictAssocData.ok || !dictAssocData.rawData.ok)
				continue
			end
			
			File.Write(of, str.format(space + "<%1 name=""%2"" key=""%3"">", dictionaryTag, mapData.DictName, keyFieldName) + Str.EOL())
			
			recArray dictData = dictAssocData.rawData.data
			for(j=1; j<=length(dictData); j+=1)
				record dictRecord = dictData[j]
				if (dictRecord.showInAttr != 1)
					continue
				end
				File.Write(of, str.format(space + space + "<%1>", recordTag) + Str.EOL())
				// Fill columns
				integer k = 1
				for(k = 1; k<=length(mapData.fields); k+=1)
					dynamic expField = mapData.fields[k]
					integer l = 1
					record fd
					string internalFieldName = ""
					for(l = 1; l<=length(dictFieldsData.value); l+=1)
						fd = dictFieldsData.value[l]
						if (fd.ID == expField.FieldID)
							internalFieldName = fd.InternalAttrName
							break
						end
					end
					if (internalFieldName != "")
						string val = str.string(dictRecord.(internalFieldName))
						val = str.replaceAll(val, '&', '&amp;')
						val = str.replaceAll(val, '<', '&lt;')
						val = str.replaceAll(val, '>', '&gt;')
						val = str.replaceAll(val, '"', '&quot;')
						val = str.replaceAll(val, "'", '&apos;')
						string colName = expField.FieldName 
						File.Write(of, str.format(space + space + space + "<%1 name=""%2"">", columnTag, colName) + Str.EOL())
						File.Write(of, str.format(space + space + space + space + "%1", val) + Str.EOL())
						File.Write(of, str.format(space + space + space + "</%1>", columnTag) + Str.EOL())
					end
				end
				File.Write(of, str.format(space + space + "</%1>", recordTag) + Str.EOL())
			end
			
			File.Write(of, str.format(space + "</%1>", dictionaryTag) + Str.EOL())
		end
		File.Write(of, str.format("</%1>", rootTag) + Str.EOL())
		file.Close(of)
		return ret
	end
	
	public function Dynamic XMLToAssoc(Object genericNode, Dynamic metaData, Integer i)
		
		Assoc		childDefinition, nodeDefinition
		Dynamic		childMetaData
		List		children
		Object		child
		
	
		if (IsDefined(genericNode))
		
			nodeDefinition = .DetermineNode(genericNode)
			
			if (nodeDefinition.fSimpleType)
				
				.AddValueToMetaData(metaData, nodeDefinition)
				
			else
				
				if nodeDefinition.TypeStr == "DocName"
					
					nodeDefinition.TypeStr = "String"
					nodeDefinition.Name = "DocName"
					.AddValueToMetaData(metaData, nodeDefinition)
					
					nodeDefinition.TypeStr = "String"
					nodeDefinition.Value = nodeDefinition.ValueStr
					nodeDefinition.Name = "DocType"	 
					.AddValueToMetaData(metaData, nodeDefinition)
					
					nodeDefinition.TypeStr = "Assoc"
				
				end
				
				children = genericNode.GetChildren()
				
				if (IsDefined(children))
					integer k = 1
					for child in children
						if (k == 5)
							echo("123") 
						end		
						childDefinition = .DetermineNode(child)
						childMetaData = .CreateMetaData(childDefinition.TypeStr)
						
						if (childDefinition.TypeStr == 'String')
							if (!isFeature(MetaData, childDefinition.Name))
								MetaData.(childDefinition.Name) = List.Allocate(0)
							end
							MetaData.(childDefinition.Name) = {@MetaData.(childDefinition.Name), childDefinition.ValueStr}
						else
							
							childMetaData = XMLToAssoc(child, childMetaData, i)
							metaData = .AddDataToMetaData(metaData, childMetaData, childDefinition.Name, i)
							i += 1
						end	
						k +=1
					end
				end
			end
		end
		
		return metaData
	end
	
	public function Assoc DetermineNode(Object node)
		
		Assoc nodeParam
		Assoc nodeAttr
		
		nodeParam.Name			= node.fName
		nodeParam.TypeStr		= ""
		nodeParam.ValueStr		= ""
		nodeParam.Value			= Undefined
		nodeParam.fSimpleType	= False
		
		nodeAttr = node.GetAttributesValues()
		
		String tmpValue = ""
		
		if Type(node.fValue) == StringType && Str.Trim(node.fValue) 
			tmpValue = Str.Trim(node.fValue)
		end	
		
		if IsDefined(nodeAttr) && length(nodeAttr)>0
			if IsFeature(nodeAttr, 'type')
				nodeParam.TypeStr = "DocName"
				nodeParam.Value = nodeAttr.name
				nodeParam.ValueStr = nodeAttr.type
			end
			if IsFeature(nodeAttr, 'actual')
				nodeParam.ValueStr = nodeAttr.actual
			end
		elseif tmpValue <> ""
			nodeParam.TypeStr = 'String'
			nodeParam.ValueStr = tmpValue
			nodeParam.Value = tmpValue
			nodeParam.fSimpleType	= True
		else
			nodeParam.TypeStr = "Assoc"	
		end
		
		return nodeParam
	end
	
	public function void AddValueToMetaData(Dynamic MetaData, Assoc ValueData)
		
		Switch Type(MetaData)
			case RecArray.RecordType
				
				List fieldNames = RecArray.FieldNames(MetaData)
				fieldNames = {@fieldNames, ValueData.Name}
				RecArray newMetaData = RecArray.Create(fieldNames)
				RecArray.InsertRecordAt(newMetaData, MetaData, 1)
				MetaData = Str.StringToValue(Str.ValueToString(newMetaData[1]))
				MetaData.(ValueData.Name) = ValueData.Value
				
			end
			case Assoc.AssocType
				MetaData.(ValueData.Name) = ValueData.Value
			end
			case StringType
				MetaData.(ValueData.Name) = ValueData.Value
			end
		end
	end
	
	public function Dynamic AddDataToMetaData(Dynamic MetaData, Dynamic Data, String newName, Integer i = 0)
		
		Switch Type(MetaData)
			case RecArray.RecArrayType
				if RecArray.FieldNames(MetaData) == RecArray.FieldNames(Data)
					RecArray.InsertRecordAt(MetaData, Data, Length(MetaData)+1)
					return MetaData
				else
					RecArray newMetaData = RecArray.Create(RecArray.FieldNames(Data))
					RecArray.InsertRecordAt(newMetaData, Data, 1)
					return newMetaData
				end
			end
			case Assoc.AssocType
				if Assoc.IsKey(MetaData, newName)
					newName = newName + Str.ValueToString(i)
				end
			
				MetaData.(newName) = Data
				return MetaData
			end
			case RecArray.RecordType
				
				List fieldNames = RecArray.FieldNames(MetaData)
				fieldNames = {@fieldNames, newName}
				RecArray newMetaData = RecArray.Create(fieldNames)
				RecArray.InsertRecordAt(newMetaData, MetaData, 1)
				MetaData = Str.StringToValue(Str.ValueToString(newMetaData[1]))
				MetaData.(newName) = Data.(newName)
				return MetaData
			end
		end
		return undefined
	end
	
	public function Dynamic CreateMetaData(String nodeType)
		
		switch (nodeType)
			case "Record"
				return RecArray.CreateRecord()
			end
			case "RecArray"
				return RecArray.Create()
			end
			case "Assoc"
				return Assoc.CreateAssoc()
			end
			case "String"
				return ""
			end
			default
				return Assoc.CreateAssoc()
			end
		end
		
		return Undefined
	end
	
	private function list getCVFiles(dynamic needFolders2LevelItem, string inFile)
			string cv
			list CVFiles, CVFilesBuf = File.FileList(needFolders2LevelItem)
			for cv in CVFilesBuf
				string chFile = needFolders2LevelItem + inFile
				assoc lmd = File.Stat(cv)
				if (cv != chFile)
					CVFiles = list.setAdd(CVFiles, assoc{"file":cv, "modifyDate": lmd.st_mtime})
				end
			end
			return CVFiles
	end
	
end
