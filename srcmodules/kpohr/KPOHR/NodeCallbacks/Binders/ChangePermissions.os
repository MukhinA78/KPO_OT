package KPOHR::NodeCallbacks::Binders

public object ChangePermissions inherits KPOHR::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144,31066} //Document, Binder
	
	
	/**
		* Called after a node is created.  Allows for customized changes to occur. 
		* 
		* To access multilingual metadata you need to access node.pMultilingual which 
		* is a RecArray in the following format:
		* 	LanguageCode	- a string representing the Language code in the format xx_yyy (eg. en_US)
		* 	Name			- the name corresponding to the Language code
		* 	DComment		- the description corresponding to the Language code
		*
		* @param {Object} dapiCtx
		* @param {DAPINODE} node
		* @param {Assoc} createInfo
		* @param {Dynamic} context
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok
		* @returnFeature {String} errMsg
		* @returnFeature {Dynamic} apiError
		*
		*/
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
		
		if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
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

end
