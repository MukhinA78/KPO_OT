package KPOINTEGRATIONS::NodeCallbacks::Anaplan

public object NodeMove inherits KPOINTEGRATIONS::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144, 749}	//Document, e-mail
	
	override function Assoc CBCreate(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		createInfo,\
			Dynamic		context )
			
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		object		prgCtx = dapiCtx.fPrgCtx
		Dynamic		settings	=	$KPOINTEGRATIONS.AnaplanUtils.getSettings( prgCtx )
		integer		anaplanCategoryID
		if( isNotError( settings )\
			&& isDefined( settings )\
			&& isFeature( settings, "Department")\
			&& isDefined( settings.Department )\
			&& isFeature( settings.Department, "CategoryID")\
			&& isDefined( settings.Department.CategoryID ) )
			
			anaplanCategoryID = settings.Department.CategoryID
		else
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		Dynamic attrData = .getCreatedAttrData(prgCtx, createInfo)
		
		if IsUndefined(attrData)
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		List tmpCat
		Boolean catExists = false
		for tmpCat in Assoc.Keys(attrData.fData)
			if anaplanCategoryID in tmpCat
				catExists = true
				break
			end
		end
		if( !catExists)
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		assoc bugetCategoryData =$KPOINTEGRATIONS.AnaplanUtils.getBugetCategoryValue( prgCtx, attrData, settings )
		if( !bugetCategoryData.ok )
			return bugetCategoryData
		end
		string bugetCategory = bugetCategoryData.data
		assoc depAbrData =$KPOINTEGRATIONS.AnaplanUtils.getDepartamentAbriveatureValue( prgCtx, attrData, settings )
		if( !depAbrData.ok )
			return depAbrData
		end
		string depAbr = depAbrData.data
		assoc titleData =$KPOINTEGRATIONS.AnaplanUtils.getTitleValue( prgCtx, attrData, settings )
		if( !titleData.ok )
			return titleData
		end
		string title = titleData.data
		
		assoc yearNodeData = $KPOINTEGRATIONS.AnaplanUtils.getYearNode( prgCtx, settings, attrData )
		if( !yearNodeData.ok )
			return yearNodeData
		end
		assoc revisionNodeData = $KPOINTEGRATIONS.AnaplanUtils.getRevisionNode( prgCtx, settings, attrData, yearNodeData.data )
		if( !revisionNodeData.ok )
			return revisionNodeData
		end
		assoc packageTypeNodeData = $KPOINTEGRATIONS.AnaplanUtils.getPackageTypeNode( prgCtx, settings, attrData, revisionNodeData.data )
		if( !packageTypeNodeData.ok )
			return packageTypeNodeData
		end
		assoc departmentNodeData = $KPOINTEGRATIONS.AnaplanUtils.getDepartmentNode( prgCtx, settings, attrData, packageTypeNodeData.data )
		if( !departmentNodeData.ok )
			return departmentNodeData
		end
		
		// move node to needed destination
		
		assoc res
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSUBTYPE )
		if( node.pParentID != departmentNodeData.data.pParentID )
			Assoc moveInfo
			moveInfo.ForcePermInherit = true
			res = llNode.NodeMove(node, departmentNodeData.data, node.pName, moveInfo)
			if ( IsError( res ) )
				return assoc{"ok":false,"errMsg":Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], node.pName, departmentNodeData.data.pName ),"apiError":""}
			end
		end
		
		// rename node
		
		string newNodeName = str.format("%1-%2-%3-%4-%5-%6", yearNodeData.data.pName, packageTypeNodeData.data.pName, bugetCategory, depAbr, title, revisionNodeData.data.pName)
		$KPOINTEGRATIONS.AnaplanUtils.renameNode( prgCtx, node, newNodeName )
		
		// set permissions
		
		dapinode parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pParentID )
		if( isNotError( parentNode ) )
			res = $KPOINTEGRATIONS.AnaplanUtils.setNodePermissions( prgCtx, parentNode, attrData, settings )
			if !res.ok
				return res
			end
		end
		$KPOINTEGRATIONS.AnaplanUtils.setNodePermissions( prgCtx, node, attrData, settings )
		if !res.ok
			return res
		end
		
		return assoc{"ok":true,"errMsg":"","apiError":""}
	end
	
	override function Assoc CBCategoriesUpdatePost(\
			Object		dapiCtx,\
			DAPINODE	node,\
			Assoc		updateInfo,\
			Dynamic		context )
			
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		object		prgCtx = dapiCtx.fPrgCtx
		Dynamic		settings	=	$KPOINTEGRATIONS.AnaplanUtils.getSettings( prgCtx )
		integer		anaplanCategoryID
		if( isNotError( settings )\
			&& isDefined( settings )\
			&& isFeature( settings, "Department")\
			&& isDefined( settings.Department )\
			&& isFeature( settings.Department, "CategoryID")\
			&& isDefined( settings.Department.CategoryID ) )
			
			anaplanCategoryID = settings.Department.CategoryID
		else
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		Dynamic attrData = updateInfo.attrData
		List tmpCat
		Boolean catExists = false
		for tmpCat in Assoc.Keys(attrData.fData)
			if anaplanCategoryID in tmpCat
				catExists = true
				break
			end
		end
		if( !catExists)
			return assoc{"ok":true,"errMsg":"","apiError":""}
		end
		
		assoc bugetCategoryData =$KPOINTEGRATIONS.AnaplanUtils.getBugetCategoryValue( prgCtx, attrData, settings )
		if( !bugetCategoryData.ok )
			return bugetCategoryData
		end
		string bugetCategory = bugetCategoryData.data
		assoc depAbrData =$KPOINTEGRATIONS.AnaplanUtils.getDepartamentAbriveatureValue( prgCtx, attrData, settings )
		if( !depAbrData.ok )
			return depAbrData
		end
		string depAbr = depAbrData.data
		assoc titleData =$KPOINTEGRATIONS.AnaplanUtils.getTitleValue( prgCtx, attrData, settings )
		if( !titleData.ok )
			return titleData
		end
		string title = titleData.data
		
		assoc yearNodeData = $KPOINTEGRATIONS.AnaplanUtils.getYearNode( prgCtx, settings, attrData )
		if( !yearNodeData.ok )
			return yearNodeData
		end
		assoc revisionNodeData = $KPOINTEGRATIONS.AnaplanUtils.getRevisionNode( prgCtx, settings, attrData, yearNodeData.data )
		if( !revisionNodeData.ok )
			return revisionNodeData
		end
		assoc packageTypeNodeData = $KPOINTEGRATIONS.AnaplanUtils.getPackageTypeNode( prgCtx, settings, attrData, revisionNodeData.data )
		if( !packageTypeNodeData.ok )
			return packageTypeNodeData
		end
		assoc departmentNodeData = $KPOINTEGRATIONS.AnaplanUtils.getDepartmentNode( prgCtx, settings, attrData, packageTypeNodeData.data )
		if( !departmentNodeData.ok )
			return departmentNodeData
		end
		
		// move node to needed destination
		
		assoc res
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSUBTYPE )
		if( node.pParentID != departmentNodeData.data.pParentID )
			Assoc moveInfo
			moveInfo.ForcePermInherit = true
			res = llNode.NodeMove(node, departmentNodeData.data, node.pName, moveInfo)
			if ( IsError( res ) )
				return assoc{"ok":false,"errMsg":Str.Format( [LLIAPI_ErrMsg.ErrorMoving1To2_], node.pName, departmentNodeData.data.pName ),"apiError":""}
			end
		end
		
		// rename node
		
		string newNodeName = str.format("%1-%2-%3-%4-%5-%6", yearNodeData.data.pName, packageTypeNodeData.data.pName, bugetCategory, depAbr, title, revisionNodeData.data.pName)
		$KPOINTEGRATIONS.AnaplanUtils.renameNode( prgCtx, node, newNodeName )
		
		// set permissions
		
		dapinode parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pParentID )
		if( isNotError( parentNode ) )
			res = $KPOINTEGRATIONS.AnaplanUtils.setNodePermissions( prgCtx, parentNode, attrData, settings )
			if !res.ok
				return res
			end
		end
		res = $KPOINTEGRATIONS.AnaplanUtils.setNodePermissions( prgCtx, node, attrData, settings )
		if !res.ok
			return res
		end
		
		return assoc{"ok":true,"errMsg":"","apiError":""}
	end
	
	function Dynamic getCreatedAttrData(Object prgCtx, Assoc createInfo)
		if( isFeature( createInfo, 'request') && IsFeature(createInfo.request, "categoryFrame"))
			return createInfo.request.categoryFrame	
		elseif( isFeature( createInfo, 'request') \
					&& createInfo.request.HTTP_USER_AGENT	== 'Enterprise Connect' \
					&& IsFeature(createInfo, 'attrCacheID'))
			Assoc	attrCache = $LLIApi.CacheUtil.Load( prgCtx, createInfo.attrCacheID )
			if (attrCache.ok)
					return attrCache.objectValue
			else
					return Undefined	
			end
		else
			return Undefined
		end
	end
end
