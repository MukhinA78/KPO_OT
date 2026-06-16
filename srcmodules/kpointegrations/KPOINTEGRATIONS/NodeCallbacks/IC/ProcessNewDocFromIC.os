package KPOINTEGRATIONS::NodeCallbacks::IC

public object ProcessNewDocFromIC inherits KPOINTEGRATIONS::NodeCallbacks

	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144}
	
	override function Assoc CBCreate(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		createInfo,\
			Dynamic		context )
					
		Object 	prgCtx = dapiCtx.fPrgCtx
		Assoc retVal
		string errPrefix = str.format( "KPOINTEGRATIONS::NodeCallbacks::IC->CBCreate::( nodeid = %1 ) errDeail: ", node.pID )
		Assoc res = $KPOINTEGRATIONS.ICUtils.getICSettings(prgCtx)
		if !res.ok
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end			
		Assoc settings = res
		
		//check path
		if !($KPOINTEGRATIONS.ICUtils.checkDocPath(prgCtx, node.pParentID, res))
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		Object llnode
		Assoc nodeData
		llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		nodeData = llnode.NodeCategoriesGet( node )
		dynamic defineDocCategories//, attrData, fAttrData
		
		if( nodeData.OK )
			//attrData = nodeData.AttrData
			//fAttrData = attrData.fData
			defineDocCategories  = nodeData.AttrData.AttrGroupList()
		else
			retVal.ok = false
			retVal.errMsg = errPrefix + Str.Format("(%1) %2 : Can't get attr data for node", node.pID, node.pName)
			return retVal
		end
		
		List categoryDefinition, categoryDefinitionWithoutVers = {}
		for categoryDefinition in defineDocCategories
			categoryDefinitionWithoutVers = {@categoryDefinitionWithoutVers, categoryDefinition[1]}
		end		
		
		//check buffer category
		Integer bufferCat = settings.data[1].Attr_FromCategory
		if !(bufferCat in categoryDefinitionWithoutVers)
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		// Hide node before process under admin context
		// $KPOINTEGRATIONS.ICUtils.HideAndRename(dapiCtx, node, attrData, bufferCat )
		object admPrgCtx = $sscommon.Utils.getAdminPrgCtx()
		res = $SAPDMUTILS.AccessUtils.PermissionsClearAll( admPrgCtx, node, { prgCtx.fUserID } )
				
		//logic
		// Option 1: Execute logic now, but errors ignoring
		// res = $KPOINTEGRATIONS.ICUtils.ProcessNewDocFromIC(prgCtx, node, "create", settings)
		// echo("KPOINTEGRATIONS Callback ProcessNewDocFromIC: ")
		// echo(res)
		//  return assoc{"ok":true, "errMsg":Undefined}
		
		// Option 2: Execute logic now, errors returnigs
		//return $KPOINTEGRATIONS.ICUtils.ProcessNewDocFromIC(prgCtx, node, "create", settings)
		
		// Option 3: Execute logic in background
	 	return $DistributedAgent.MapReducePkg.Map( prgCtx, "KPOINTEGRATIONS_FillWarehouseCategory", Assoc{"DataID" : node.pID, "mode": "create" } )
	end
	
	override function Assoc CBPurgePre(\
			DAPINODE 	node,\
			Dynamic		deleteInfo = UNDEFINED,\
			Dynamic		context = UNDEFINED )
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		
		Integer		status = DAPI.OK
		Boolean		ok = TRUE
		
		Object 	prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		Assoc res = $KPOINTEGRATIONS.ICUtils.getICSettings(prgCtx)
		if !res.ok
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		//check path
		if !($KPOINTEGRATIONS.ICUtils.checkDocPath(prgCtx, node.pParentID, res))
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		$KPOINTEGRATIONS.ICUtils.ClearICError(prgCtx, node.pID)
		
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.ApiError = apiError
		rtnVal.Status = status
		
		return rtnVal
		
	end

end
