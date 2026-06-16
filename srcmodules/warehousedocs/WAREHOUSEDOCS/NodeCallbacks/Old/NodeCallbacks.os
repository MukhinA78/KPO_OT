package WAREHOUSEDOCS::NodeCallbacks::Old

public object NodeCallbacks inherits LLIAPI::NodeCallbacks

	override	Boolean	fEnabled = true // Before installing the base modules must be able to "false"
	override	List	fSubTypes = { 144 }
	
	override function Assoc CBCategoriesUpdatePost( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		updateInfo, \
			Dynamic		context )
		
		Assoc settingsMRR = $Warehousedocs.SettingsUtils.getMRRSettings( dapiCtx.fPrgCtx )
		
		if( isUndefined( settingsMRR ) || isError( settingsMRR ) )
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		Assoc	ret
		dapinode parentNode = DAPI.GetNodeByID( dapiCtx.fprgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID )
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( dapiCtx.fPrgCtx, parentNode, true )
		//if ( !nodeClssifications.ok )
			//return assoc{ "ok":ret.ok, "errMsg":"node classification could not be verified" }
		//end
		
		// add check for Admin for massive upgrade categories without renaming
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		if (node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes)
			
			ret = $WAREHOUSEDOCS.Utils.UpdateCategories( \
				dapiCtx.fPrgCtx, \
				node.pID, \
				node.pName, \	
				node.pSubType, \
				node.pVersionNum, \
				node.pPARENTID, \
				updateInfo.attrData.fDefinitions, \
				updateInfo.attrData.fData )
			
			if ( ret.ok && ret.UpdateName )
				
				if ( node.pName != ret.NewNodeName )
					if (settingsMRR.FinanceMRRClassificationsID in nodeClssifications.classids) && isDefined(settingsMRR.MRRCompTmpDirID) && isDefined(nodeClssifications.classids)
						
					else
						ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, ret.NewNodeName )
						return ret
					end
				end
			else
				return assoc{ "ok":ret.ok, "errMsg":ret.errMsg }
			end
		end
		return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
	end
	
	override function Assoc CBCreate( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		createInfo, \
			Dynamic		context )
			
		Assoc 		settingsMRR = $Warehousedocs.SettingsUtils.getMRRSettings( dapiCtx.fPrgCtx )
		Assoc		ret, res
		DAPINODE 	compound, templateCompound, parentNode
		Dynamic		getDoctTypeID, getDoctTypeID2
		Integer		docTypeIDVal
		
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( dapiCtx.fPrgCtx, createInfo.parent, true )
		//if ( !nodeClssifications.ok )
			//return assoc{ "ok":"true", "errMsg":"node classification could not be verified" }
		//end
		
		if (node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes) 
			
			ret = $WAREHOUSEDOCS.Utils.UpdateCategories( \
				dapiCtx.fPrgCtx, \
				node.pID, \
				node.pName, \
				node.pSubType, \
				node.pVersionNum, \
				node.pPARENTID, \
				Undefined, \
				Undefined, \
				true )
			
			if ( ret.Ok && ret.UpdateName )
				
				if ( node.pName != ret.NewNodeName )
					if (settingsMRR.FinanceMRRClassificationsID in nodeClssifications.classids) && isDefined(settingsMRR.MRRCompTmpDirID) && isDefined(nodeClssifications.classids)
					
						if (createInfo.parent.pSUBTYPE != 136)
							templateCompound = DAPI.GetNodeByID( dapiCtx.fPrgCtx.DapiSess(), DAPI.BY_DATAID, settingsMRR.MRRCompTmpDirID )
							res = $SSCOMMON.Utils.CreateCompoundDoc(dapiCtx.fPrgCtx,settingsMRR.MRRCompTmpDirID,templateCompound.pID,ret.NewNodeName)
							if (res.ok)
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
									if isDefined(getDoctTypeID)
										for getDoctTypeID2 in getDoctTypeID.Values[1]
											if getDoctTypeID2.ID == settingsMRR.DocTypeID
												getDoctTypeID2.Values[1] = docTypeIDVal
											end
										end
									end
								end
								attrDataObj.DBPut()
							else
								return assoc{ "ok":true, "errMsg":ret.errMsg }
							end
						end
					else
						ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, ret.NewNodeName )
						return ret
					end
				end
			else
				return assoc{ "ok":ret.ok, "errMsg":ret.errMsg }
			end
		end
		
		return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
	end
	
	override function Assoc CBPurgePre(\
			DAPINODE 	node,\
			Dynamic		deleteInfo = UNDEFINED,\
			Dynamic		context = UNDEFINED )

		Object		dapiCtx
		dapiCtx = deleteInfo.DapiCtx
	
		$WAREHOUSEDOCS.Utils.PurgeSequence( \
			dapiCtx.fPrgCtx, \
			node.pID )
		
		return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
	end
	
	override function Assoc CBMovePost( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		moveInfo, \
			Dynamic		context )
			
		Assoc		ret
		
		Integer		destSubType = moveInfo.LLParent.fSubType
		if (node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes && destSubType != 3033) 
			
			ret = $WAREHOUSEDOCS.Utils.UpdateCategories( \
				dapiCtx.fPrgCtx, \
				node.pID, \
				node.pName, \	
				node.pSubType, \
				node.pVersionNum, \
				node.pPARENTID, \
				Undefined, \
				Undefined )
			
			if ( ret.Ok && ret.UpdateName )
				
				if ( node.pName != ret.NewNodeName )
					
					ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, ret.NewNodeName )
					return assoc{ "ok":ret.ok, "errMsg":ret.errMsg, "ApiError":"" }
				end
			end
		end
		return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
	end
end