package KPODOCEXTENSION::NodeCallbacks

public object WorkpackProcessing inherits KPODOCEXTENSION::NodeCallbacks::NodeCallbacks
	
	override boolean fEnabled = false
	override list fSubTypes = {136}
	
	override function assoc CBCreate(object dapiCtx, DAPINODE node, assoc createInfo, dynamic context)
	
		assoc rtnVal
		string errMsg
		dynamic apiError
		dynamic prgCtx = dapiCtx.fPrgCtx
		
		if not IsFeature(createInfo, 'request')
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		if not IsFeature(createInfo.request, 'Document1Create')
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		if not IsFeature(createInfo.request.Document1Create, 'classid')
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		integer classid = createInfo.request.Document1Create.classid
		if IsUndefined(classid)
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		if not IsFeature(createInfo, 'parent') or IsUndefined(createInfo.parent) or (createInfo.parent.pSubType != $TypeCompoundDoc)
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		// 1. Create workpack single document
		assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledByClass(prgCtx, classid, {"WP"})
		if res.ok and res.value
			string singleTitle = node.pName
			string singleNum = node.pName
			if IsFeature(createInfo, 'parent') and IsDefined(createInfo.parent) and (createInfo.parent.pSubType == $TypeCompoundDoc)
				res = KPODOCEXTENSION::Utils::DocUtils.getAttr_CompleteNumber(prgCtx, createInfo.parent)
				if !res.ok and IsUndefined(res.value)
					rtnVal.ok = false
					rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
					return rtnVal
				end
				singleNum = res.value
			end
			res = KPODOCEXTENSION::Utils::DocUtils.getDocInfoByDocCode(prgCtx, "CON3", false, false)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			assoc docTypeInfo = res
			res = $Nickname.NicknameUtils.FindNode(prgCtx, "CON3")
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			integer siClassID = res.Node.pID
			integer siTemplateID = docTypeInfo.templateInfo.Attr_TemplateID
			integer siRootID = docTypeInfo.templateInfo.Attr_RootID
			if !IsFeature(docTypeInfo, 'docTypeAttrMap') or !IsFeature(docTypeInfo.docTypeAttrMap, 'Complete Number')
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			integer siAttrRegnumID = docTypeInfo.docTypeAttrMap.('Complete Number').ID
			dynamic status = DAPI.getNodeByID(dapiCtx.fSession, siRootID)
			if IsError(status)
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			dapinode parentNode = status
			
			// a. Create single document (CON3 document)
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem($TypeCompoundDoc)
			res = llnode.NodeAlloc(parentNode, singleTitle)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			dapinode singleNode = res.node
			assoc createInfoSingle = Assoc.CreateAssoc()
			dapinode templateNode = DAPI.getNodeByID(dapiCtx.fSession, siTemplateID)
			assoc document1CreateAssoc = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._SubclassGetDocument1CreateAssoc(
				prgCtx, 
				parentNode, 
				templateNode, 
				siClassID, 
				singleNode.pName
			)
			createInfoSingle.request = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._NewRequestAssoc(
				prgCtx, 
				parentNode, 
				templateNode, 
				siClassID, 
				singleNode.pName,
				""
			)
			createInfoSingle.request.document1Create = document1CreateAssoc
			createInfoSingle.request.class_ID_List = Str.Format('%1', {siClassID})
			assoc templateAttrData = llnode.NodeCategoriesGet(templateNode)
			if !templateAttrData.OK
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			frame attrData = templateAttrData.attrData
			dynamic key, attr
			for key in assoc.Keys(attrData.fData)
				if IsFeature(createInfo.request.categoryFrame.fData, key)
					for attr in attrData.fData.(key).Values[1]
						// Set attributes from workpack to single document
						if IsUndefined(attr.Values[1])
							attr.Values[1] = createInfo.request.categoryFrame.fData.(key).Values[1].(attr.ID).Values[1]
						end
						// Set complete number attribute to single document
						if attr.ID == siAttrRegnumID
							attr.Values[1] = singleNum
						end
					end
				end
			end
			createInfoSingle.request.categoryFrame = attrData
			createInfoSingle.AttrDataObj = attrData
			assoc extendedData
			if IsUndefined(singleNode.pExtendedData)
				extendedData = Assoc.CreateAssoc()
				extendedData.isWorkpackSingleDocument = true
				singleNode.pExtendedData = extendedData
			elseif Type(singleNode.pExtendedData) == Assoc.AssocType
				extendedData = singleNode.pExtendedData
				extendedData.isWorkpackSingleDocument = true
				singleNode.pExtendedData = extendedData
			end
			res = llnode.NodeCreate(singleNode, parentNode, createInfoSingle)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			/*
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem($TypeCompoundDoc)
			assoc allocOpts = Assoc.CreateAssoc()
			allocOpts.InheritNode = node
			res = llnode.NodeAlloc(parentNode, singleTitle, allocOpts, UNDEFINED)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			dapinode singleNode = res.node
			assoc createInfoSingle = Assoc.CreateAssoc()
			dapinode templateNode = DAPI.getNodeByID(dapiCtx.fSession, siTemplateID)
			assoc document1CreateAssoc = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._SubclassGetDocument1CreateAssoc(
				prgCtx, 
				parentNode, 
				templateNode, 
				siClassID, 
				singleNode.pName //"singledoc"
			)
			createInfoSingle.request = DOCTEMPLATES::doctemplatesSubsystemsHandlers::TemplateInstanceCreationHandler._NewRequestAssoc(
				prgCtx, 
				parentNode, 
				templateNode, 
				siClassID, 
				singleNode.pName, //"singledoc",
				""
			)
			createInfoSingle.request.document1Create = document1CreateAssoc
			createInfoSingle.request.class_ID_List = Str.Format('%1', {siClassID})
			assoc templateAttrData = llnode.NodeCategoriesGet(templateNode)
			if !templateAttrData.OK
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			frame attrData = $LLIApi.AttrData.New(prgCtx, parentNode.pID, 0)
			list key
			for key in Assoc.Keys(templateAttrData.AttrData.fData)
				res = attrData.AttrGroupAddByAssoc(key, templateAttrData.AttrData.fDefinitions.(key), templateAttrData.AttrData.fData.(key))
				if !res.ok
					rtnVal.ok = false
					rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
					return rtnVal
				end
				if IsFeature(createInfo.request.categoryFrame.fData, key)
					dynamic attr
					for attr in attrData.fData.(key).Values[1]
						// Set attributes from workpack to single document
						if IsUndefined(attr.Values[1])
							attr.Values[1] = createInfo.request.categoryFrame.fData.(key).Values[1].(attr.ID).Values[1]
						end
						// Set complete number attribute to single document
						if attr.ID == siAttrRegnumID
							attr.Values[1] = singleNum
						end
					end
				end
			end
			createInfoSingle.request.categoryFrame = attrData
			createInfoSingle.AttrDataObj = attrData
			createInfoSingle.InheritNode = node
			assoc extendedData
			if IsUndefined(singleNode.pExtendedData)
				extendedData = Assoc.CreateAssoc()
				extendedData.isWorkpackSingleDocument = true
				singleNode.pExtendedData = extendedData
			elseif Type(singleNode.pExtendedData) == Assoc.AssocType
				extendedData = singleNode.pExtendedData
				extendedData.isWorkpackSingleDocument = true
				singleNode.pExtendedData = extendedData
			end
			res = llnode.NodeCreate(singleNode, parentNode, createInfoSingle)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end */
			
			//b. Create single document revision
			res = KPODOCEXTENSION::Utils::DocUtils.getAttr_Revision(prgCtx, undefined, attrData.fDefinitions, attrData.fData)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			string siRevisionCode = (res.ok and IsDefined(res.value)) ? res.value : '-1'
			res = $LLIAPI.ReleasePkg.ReleaseCreate(singleNode, $TypeRelease, siRevisionCode)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			dapinode singleRevision = res.ReleaseNode
			
			// c. Create generation for workbook to single document revision
			res = $CMBASE.Utils.CreateGeneration(prgCtx, singleNode, singleRevision, node)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			dapinode singleGener = res.generation
			$LLIAPI.LLNodeSubsystem.GetItem(singleGener.pSubType).NodeRename(singleGener, node.pName)
			
			// d. Create alias for workbook to single document
			/*
			res = $CMBASE.Utils.CreateAlias(prgCtx, singleNode, node)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end */
			
			// e. Create reference from workpack to single document
			assoc xRefInfo
			xRefInfo.Node = node
			xRefInfo.xNode = singleNode
			xRefInfo.xComments = "" 
			xRefInfo.DocXRefTyp = "EDPM_WORKPACK_TO_SINGLEDOC"
			res = $RecMan.RIMSUtils.CreateXReference(prgCtx, xRefInfo)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed workpack single document creating: %1', res.errMsg)
				return rtnVal
			end
			
		end
		
		rtnVal.ok = true
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		return rtnVal
	end
	
end

