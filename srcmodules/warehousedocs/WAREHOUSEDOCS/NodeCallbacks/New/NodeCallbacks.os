package WAREHOUSEDOCS::NodeCallbacks::New

public object NodeCallbacks inherits LLIAPI::NodeCallbacks
	
	override	Boolean	fEnabled = true // Before installing the base modules must be able to "false"
	override	List	fSubTypes = { 144 }
		
	override function Assoc CBCreate( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		createInfo, \
			Dynamic		context )
		
		Assoc		settingsMRR = $Warehousedocs.SettingsUtils.getMRRSettings( dapiCtx.fPrgCtx )
		Assoc		ret, res
		DAPINODE	compound, templateCompound, parentNode
		Dynamic		getDoctTypeID, getDoctTypeID2
		Integer		docTypeIDVal
		
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( dapiCtx.fPrgCtx, createInfo.parent, true )
		
		if !( node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes )
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
				
		ret = $WAREHOUSEDOCS.UtilsNew.UpdateCategories( \
			dapiCtx.fPrgCtx, \
			node.pID, \
			node.pName, \
			node.pSubType, \
			node.pVersionNum, \
			node.pPARENTID, \
			Undefined, \
			Undefined, \
			true )
		
		if !( ret.Ok && ret.UpdateName )
			return assoc{ "ok":ret.ok, "errMsg":ret.errMsg }
		end
		
		createInfo.fData = ret.attrData
		createInfo.fDefinitions = ret.attrDef
	
		if ( node.pName == ret.NewNodeName )
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		if !(	(settingsMRR.FinanceMRRClassificationsID in nodeClssifications.classids) && \
				isDefined(settingsMRR.MRRCompTmpDirID) && isDefined(nodeClssifications.classids) )
			
			ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, ret.NewNodeName )
			
			return ret
		end
		
		if (createInfo.parent.pSUBTYPE == 136)
			
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		templateCompound = DAPI.GetNodeByID( dapiCtx.fPrgCtx.DapiSess(), DAPI.BY_DATAID, settingsMRR.MRRCompTmpDirID )
		res = $SSCOMMON.Utils.CreateCompoundDoc( dapiCtx.fPrgCtx,settingsMRR.MRRCompTmpDirID,templateCompound.pID,ret.NewNodeName )
		
		if ( !res.ok )
			return assoc{ "ok":true, "errMsg":ret.errMsg }
		end
		
		Assoc moveInfo
		compound = res.node
		Object llNodeC = $LLIApi.LLNodeSubsystem.GetItem( compound.pSubtype )
		Object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
		moveInfo.ForcePermInherit = true
		parentNode = DAPI.GetNodeByID( dapiCtx.fPrgCtx.DapiSess(), DAPI.BY_DATAID, node.pPARENTID )
		
		res = llNode.NodeMove(node, compound, compound.pName, moveInfo)
		res = llNodeC.NodeMove(compound, parentNode, compound.pName, moveInfo)
		
		//get data from word doc
		Object attrDataObjChild = $LLIApi.AttrData.New( dapiCtx.fPrgCtx, node.pID, node.pVersionNum )
		Dynamic resultChild = attrDataObjChild.DBGet()
		echo( resultChild )
		//get data from compound doc
		Object attrDataObj = $LLIApi.AttrData.New( dapiCtx.fPrgCtx, compound.pID, compound.pVersionNum )
		Dynamic result = attrDataObj.DBGet()
		echo( result )
		//saving document type without sequence	
		for getDoctTypeID in attrDataObj.fData
			if isDefined(getDoctTypeID)
				for getDoctTypeID2 in getDoctTypeID.Values[1]
					if getDoctTypeID2.ID == settingsMRR.DocTypeID
						
						docTypeIDVal = getDoctTypeID2.Values[1]
					end
				end
			end
		end
		
		// copy from word to compound
		
		attrDataObj.fDefinitions = attrDataObjChild.fDefinitions
		attrDataObj.fData = $KPODICTIONARIES.MultyUtils.copyAttrData(dapiCtx.fPrgCtx, attrDataObjChild.fData, attrDataObjChild.fDefinitions).data
		
		//return documentType in compound
		for getDoctTypeID in attrDataObj.fData
			if !isDefined( getDoctTypeID )
				continue
			end
			for getDoctTypeID2 in getDoctTypeID.Values[1]
				if getDoctTypeID2.ID == settingsMRR.DocTypeID
					getDoctTypeID2.Values[1] = docTypeIDVal
				end
			end
		end
		attrDataObj.DBPut()
		return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
	end
	
	override function Assoc CBCategoriesUpdatePost( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		updateInfo, \
			Dynamic		context )
			
			
		Assoc settingsMRR = $Warehousedocs.SettingsUtils.getMRRSettings( dapiCtx.fPrgCtx )
		if( isUndefined( settingsMRR ) )
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		Assoc	ret
		dapinode parentNode = DAPI.GetNodeByID( dapiCtx.fprgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID )
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( dapiCtx.fPrgCtx, parentNode, true )
		
		// add check for Admin for massive upgrade categories without renaming
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		if !( node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes )
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		ret = $WAREHOUSEDOCS.UtilsNew.UpdateCategories( \
			dapiCtx.fPrgCtx, \
			node.pID, \
			node.pName, \	
			node.pSubType, \
			node.pVersionNum, \
			node.pPARENTID, \
			updateInfo.attrData.fDefinitions, \
			updateInfo.attrData.fData )
		
		if !( ret.ok && ret.UpdateName )
			return ret
		end
		
		if ( node.pName != ret.NewNodeName )
			if !(	settingsMRR.FinanceMRRClassificationsID in nodeClssifications.classids) && 
					isDefined(settingsMRR.MRRCompTmpDirID) && isDefined(nodeClssifications.classids )
				
				ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, ret.NewNodeName )
				return ret
			end
		end
		// ***************************
		// move node into compound
		if (parentNode.pSUBTYPE == 136)
			//already in
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		//finding compound for move
		List sequenceVal = $SSCOMMON.Utils.GetAttributeValueFromCategory(updateInfo.attrData, settingsMRR.FinanceMRRCategoryID, settingsMRR.SequenceNumberAttributeID)
		if length(sequenceVal) == 0 || IsUndefined(sequenceVal[1])
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		ret = $WAREHOUSEDOCS.UtilsNew.GetMRRCompoundBySequence(dapiCtx.fprgCtx, Str.String( sequenceVal[1] ) )
		if !ret.ok
			//return ret
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		if IsUndefined(ret.compound)
			// not good, but we ignore it now
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		Assoc moveInfo
		DAPINODE compound = ret.compound
		Object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
		moveInfo.ForcePermInherit = true
		
		ret = llNode.NodeMove(node, compound, node.pName, moveInfo)
		if !ret.ok
			// now it is not error if move failed
			//return ret
		end
		//*************************
		return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
	end
	
	override function Assoc CBMovePre( \
		DAPINODE	node, \
		Dynamic		moveInfo = UNDEFINED, \
		Dynamic		context = UNDEFINED )
		
		Assoc		rtnVal = $WAREHOUSEDOCS.UtilsNew.checkMMRDocCanBeDeleted( moveInfo.DapiCtx.fPrgCtx, node)
		
		return rtnVal
	end
	
	override function Assoc CBMovePost( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		moveInfo, \
			Dynamic		context )
			
		Assoc		ret
		Integer		destSubType = moveInfo.LLParent.fSubType
		if (node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes && destSubType != 3033 )
			ret = $WAREHOUSEDOCS.UtilsNew.UpdateCategories( \
				dapiCtx.fPrgCtx, \
				node.pID, \
				node.pName, \	
				node.pSubType, \
				node.pVersionNum, \
				node.pPARENTID, \
				Undefined, \
				Undefined )
			
			if !( ret.Ok && ret.UpdateName )
				return assoc{ "ok":ret.ok, "errMsg":ret.errMsg }
			end
			
			if ( node.pName != ret.NewNodeName)
				ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, ret.NewNodeName )
				return ret
			end
		end
		return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
	end
		
	override function Assoc CBDeletePre(\
		DAPINODE		node,\
		Dynamic			deleteInfo		= UNDEFINED,\
		Dynamic			context			= UNDEFINED )
		
		Assoc		rtnVal = $WAREHOUSEDOCS.UtilsNew.checkMMRDocCanBeDeleted( deleteInfo.DapiCtx.fPrgCtx, node)
				
		return rtnVal
	end
	
	override function Assoc CBPurgePre(\
			DAPINODE 	node,\
			Dynamic		deleteInfo = UNDEFINED,\
			Dynamic		context = UNDEFINED )
		
		Object		dapiCtx
		dapiCtx	= deleteInfo.DapiCtx
		
		$WAREHOUSEDOCS.UtilsNew.PurgeSequence( \
			dapiCtx.fPrgCtx, \
			node.pID )
		
		return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
	end

end