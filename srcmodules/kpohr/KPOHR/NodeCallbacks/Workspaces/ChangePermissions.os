package KPOHR::NodeCallbacks::Workspaces

public object ChangePermissions inherits KPOHR::NodeCallbacks
	override	Boolean	fEnabled = false
	override	List	fSubTypes = {144,848} //Document, Workspace
	
	/*
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		retVal
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		Dynamic res
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		if( isFeature( createInfo, 'request' ) && isFeature( createInfo.request, 'Document1Create' ) )
		
			Assoc Document1Create = createInfo.request.Document1Create
			List ClassificationsNodes = $doctemplates.Util.CalcClassifications (prgCtx, 
											Document1Create.parentid, 
											createInfo.request.objType, 
											Document1Create.templateid, 
											Document1Create.classid, 
											undefined)
			
			// The condition makes sense in case of creating a node through the REST API
			if( IsFeature( createInfo, 'request' ) && IsFeature( createInfo.request, 'categoryFrame' ) && IsDefined( createInfo.request.categoryFrame ) )
				res = $KPOHR.Utils.ChangePermissions(node, createInfo.request.categoryFrame, ClassificationsNodes)
				if !res.ok
					retVal.ok = false
					retVal.errMsg = res.errMsg
					return retVal
				end
			end
		end
		retVal.ok = ok
		retVal.errMsg = errMsg
		retVal.apiError = apiError
	
		return retVal
	end
	*/
end
