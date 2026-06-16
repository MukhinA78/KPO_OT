package KPODOCEXTENSION::NodeCallbacks

public object AutomaticPositioning inherits KPODOCEXTENSION::NodeCallbacks::NodeCallbacks
	
	override boolean fEnabled = true
	override list fSubTypes = {136}
	
	override function Assoc CBCreate(Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context)
		
		Assoc rtnVal
		String errMsg
		Dynamic apiError
		
		Dynamic prgCtx = dapiCtx.fPrgCtx
		Dynamic dbConnect = prgCtx.fDBConnect
		Dynamic LLConnect = dbConnect.fConnection
		Dynamic key, retConst, createAttrData
		Object LLNode
		String sqlConst
		
		Assoc checkVal, status
		Assoc docTypeAttrMap, templateInfo, recAssoc, docInfo
		String docType, docPathTemplate, docPath
		Dynamic retVal, recAt, dynamicVal, dParentNode
		Integer qwInt, classId = 0
		Date qwDate
		
		DAPISESSION dSession = prgCtx.DSession().fSession
		DAPINODE pNode = DAPI.getNodeByID(dSession, node.pPARENTID)
		if pNode.pSUBTYPE in {136}
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		checkVal = $CMBase.NodeUtils.GetVolumeNode(prgCtx, node)
		if not checkVal.ok
			rtnVal.ok = false
			rtnVal.errMsg = 'Failed kpo automatic positioning: Could not get the volume node. ' + checkVal.errMsg
			rtnVal.apiError = checkVal.apiError
			return rtnVal
		end
		
		if (checkVal.volumeNode.pSubtype == $ApplTypeDocumentTemplateVolume)
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		
		if not isFeature(createInfo.request, 'categoryFrame')
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		
		if not isFeature(createInfo.request, 'Document1Create')
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		
		dynamicVal = createInfo.request.Document1Create
		if isFeature(dynamicVal, 'classid') and isDefined(dynamicVal.classid) 
			if Type(dynamicVal.classid) == IntegerType
				classId = dynamicVal.classid
			end
		end
		
		sqlConst = Str.Format("select Nickname from Nickname where ID = %1", classId)
		retConst = CAPI.Exec(LLConnect, sqlConst)
		if IsError(retConst)
			rtnVal.ok = false
			rtnVal.errMsg = 'Failed kpo automatic positioning: Could not get classification nickname'
			rtnVal.apiError = undefined
			return rtnVal
		end
		if Length(retConst) == 0
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		
		docType = retConst[1].Nickname
		docInfo = KPODOCEXTENSION::Utils::DocUtils.getDocInfoByDocCode(prgCtx, docType, false, false)
		if (docInfo.Ok)
			
			docTypeAttrMap = docInfo.docTypeAttrMap
			templateInfo = docInfo.templateInfo
			if not isFeature(templateInfo, 'Attr_Path')
				rtnVal.ok = false
				rtnVal.errMsg = 'Failed kpo automatic positioning: Not found data in the cache by Attr_Path'
				rtnVal.apiError = undefined
				return rtnVal
			end
			docPathTemplate = templateInfo.Attr_Path
			if not isFeature(templateInfo, 'Attr_RootID')
				rtnVal.ok = false
				rtnVal.errMsg = 'Failed kpo automatic positioning: Not found data in the cache by Attr_RootID'
				rtnVal.apiError = undefined
				return rtnVal
			end
			dParentNode = DAPI.getNodeByID(dSession, templateInfo.Attr_RootID)
			if isError(dParentNode)
				rtnVal.ok = false
				rtnVal.errMsg = 'Failed kpo automatic positioning: Could not get the parent node dParentNode'
				rtnVal.apiError = dParentNode
				return rtnVal
			end
			
			// Формируем параметр recAssoc для функции replaceTags
			key = {docInfo.CatList[1].DEFID, docInfo.CatList[1].DEFVERN}
			if isFeature(createInfo.request.categoryFrame.fData, key)
				createAttrData = createInfo.request.categoryFrame.fData.(key).Values[1]
				retVal = KPODOCEXTENSION::Utils::SysUtils.getCatAttrs(LLConnect, docInfo.CatList[1].DEFID)
				if isNotError(retVal)
					for recAt in retVal
						if isUndefined(createAttrData.(recAt.ATTRID))
							continue
						end
						if recAt.ATTRTYPE in {-7, 13, 10058, $AttrTypeDate}
							// Type of Date
							qwDate = createAttrData.(recAt.ATTRID).Values[1]
							if isDefined(qwDate)
								recAssoc.(recAt.RAW_ATTRNAME) = Date.DateToString(qwDate, $Kernel.Systempreferences.GetPrefLocale('ShortDateFormat'))
							else
								recAssoc.(recAt.RAW_ATTRNAME) = ""
							end
						elseif recAt.ATTRTYPE in {2, 12, 10135, 14, 5, 305, $AttrTypeInteger, $AttrTypeUser}
							// Type of Integer
							qwInt = createAttrData.(recAt.ATTRID).Values[1]
							if isDefined(qwInt)
								recAssoc.(recAt.RAW_ATTRNAME) = Str.ValueToString(qwInt)
							else
								recAssoc.(recAt.RAW_ATTRNAME) = ""
							end
						elseif recAt.ATTRTYPE in {600, $AttrTypeReferenceAttr}
							// Type of Dictionary
							qwInt = createAttrData.(recAt.ATTRID).Values[1]
							if isDefined(qwInt)
								recAssoc.(recAt.RAW_ATTRNAME) = qwInt //Str.ValueToString(qwInt)
							else
								recAssoc.(recAt.RAW_ATTRNAME) = ""
							end
							/*
							if isUndefined(qwInt)
								recAssoc.(recAt.RAW_ATTRNAME) = ""
								continue
							end
							if not IsFeature(docTypeAttrMap, recAt.RAW_ATTRNAME)
								recAssoc.(recAt.RAW_ATTRNAME) = ""
								continue
							end 
							if not IsFeature(docTypeAttrMap.(recAt.RAW_ATTRNAME), 'AttrDef')
								recAssoc.(recAt.RAW_ATTRNAME) = ""
								continue
							end
							dynamic dictAttrDef = docTypeAttrMap.(recAt.RAW_ATTRNAME).AttrDef
							if isUndefined(dictAttrDef)
								recAssoc.(recAt.RAW_ATTRNAME) = ""
								continue
							end
							assoc res = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDisplayValue(
								prgCtx, 
								dictAttrDef.DictionaryID, 
								dictAttrDef.DictionaryTableName, 
								dictAttrDef.CurrentPrimaryKey, 
								qwInt
							)
							if res.ok
								recAssoc.(recAt.RAW_ATTRNAME) = res.value
							else
								recAssoc.(recAt.RAW_ATTRNAME) = ""
							end */
						else
							// Other Types
							dynamic qwVal = createAttrData.(recAt.ATTRID).Values[1]
							if isDefined(qwVal)
								recAssoc.(recAt.RAW_ATTRNAME) = (Type(qwVal) == StringType) ? qwVal : Str.ValueToString(qwVal)
							else
								recAssoc.(recAt.RAW_ATTRNAME) = ""
							end
						end
					end
				else
					rtnVal.ok = false
					rtnVal.errMsg = 'Failed kpo automatic positioning: Could not get attributes from category ' + Str.ValueToString(docInfo.CatList[1].DEFID)
					return rtnVal
				end
			else
				rtnVal.ok = false
				rtnVal.errMsg = Str.format('Category %1 not found on document. Please contact your system administrator to update docinfo cache.', key)
				rtnVal.apiError = retVal
				return rtnVal
			end
			
			// Получаем путь для размещения
			if isDefined(docPathTemplate)
				docPath = KPODOCEXTENSION::Utils::DocUtils.replaceTags(docPathTemplate, recAssoc, docTypeAttrMap, prgCtx)
				// Создаем путь для размещения
				if isDefined(docPath) and docPath != ''
					// Если создается синглдокумент воркпака
					boolean isWorkpackSingleDocument = KPODOCEXTENSION::Utils::SysUtils.isWorkpackSingleDocument(node)
					if isWorkpackSingleDocument
						string docName = node.pName
						integer separInd = Str.Chr(docName, ' ')
						docPath += ':' + (IsDefined(separInd) ? docName[:separInd-1] : docName)
					end
					status = KPODOCEXTENSION::Utils::DocUtils.createFoldersByPath(prgCtx, dParentNode, docPath)
					// Перемещаем документ в папку назначения
					if status.ok
						if status.leafNode.pID != node.pPARENTID
							Assoc moveInfo
							moveInfo.ForcePermInherit = TRUE
							LLNode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
							checkVal = LLNode.NodeMove(node, status.leafNode, '', moveInfo)
							if not checkVal.ok
								rtnVal.ok = false
								rtnVal.errMsg = 'Failed kpo automatic positioning: Could not move the node. ' + checkVal.errMsg
								rtnVal.apiError = checkVal.apiError
								return rtnVal
							end
						end
					else
						rtnVal.ok = false
						rtnVal.errMsg = 'Failed kpo automatic positioning: Could not create folder by Path. ' + status.errMsg
						return rtnVal
					end
				else
					rtnVal.ok = false
					rtnVal.errMsg = 'Failed kpo automatic positioning: Could not generate the docPath'
					return rtnVal
				end
			end
		end
		
		rtnVal.ok = true
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		return rtnVal
	end
	
	/*
	override function Assoc CBCategoriesUpdatePost(Object dapiCtx, DAPINODE node, Assoc updateInfo, Dynamic context)
		
		Assoc rtnVal
		Dynamic apiError
		String errMsg
		Boolean ok = TRUE
		
		if ( IsUndefined( rtnVal.OK ) )
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		return rtnVal
	end
	
	override function Assoc CBMovePost(Object dapiCtx, DAPINODE node, Assoc moveInfo, Dynamic context)

		Assoc rtnVal
		Dynamic apiError
		String errMsg
		Boolean ok = TRUE
		
		if ( IsUndefined( rtnVal.OK ) )
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		return rtnVal
	end
	
	override function Assoc CBUpdate(Object dapiCtx, DAPINODE node, Assoc updateInfo, Dynamic context)

		Assoc rtnVal
		Dynamic apiError
		String errMsg
		Boolean ok = TRUE
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		return rtnVal
	end
	
	override function Assoc CBCreateInit(Object dapiCtx, Assoc createInfo, Dynamic context)
		
		Assoc rtnVal
		Dynamic apiError
		String errMsg
		Boolean ok = TRUE
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		return rtnVal
	end
	
	override function Assoc CBCreatePre(Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context)
		
		Assoc rtnVal
		Dynamic apiError
		String errMsg
		Boolean ok = TRUE
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		return rtnVal
	end */
	
end

