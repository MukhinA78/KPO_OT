package KPOHR::NodeCallbacks::Binders

public object CreateRenameNode inherits KPOHR::NodeCallbacks

	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144, 31066} // Document, Binder
	
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		if( IsFeature( createInfo, 'request' ) && IsFeature( createInfo.request, 'categoryFrame' ) )
			Assoc 		actionInfo = Assoc.CreateAssoc()
			actionInfo.attrData =  Assoc.CreateAssoc()
			actionInfo.attrData.fData = createInfo.request.categoryFrame.fData
			actionInfo.attrData.fDefinitions = createInfo.request.categoryFrame.fDefinitions
			integer	tepmlateID = createInfo.request.Document1Create.templateid
			
			return $KPOHR.Utils.doRename( node, actionInfo.attrData, tepmlateID )
		else
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError		
			Boolean		ok = TRUE
			
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			return rtnVal
		end
	end
	
	override function Assoc CBMovePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		moveInfo, \
		Dynamic		context )
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError		
		Boolean		ok = TRUE
		
		//Object		llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
		
		//if( isNotError( llNode ) )
		//	Assoc	nodeData = llnode.NodeCategoriesGet( node )
		//	if( nodeData.ok )
		 		//return $KPOHR.Utils.doRename( node, nodeData.attrData )
		// 	end
		//end
		
		if IsUndefined( rtnVal.OK )	
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
end