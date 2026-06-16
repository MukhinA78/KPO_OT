package KPOCORRESPONDENCE::NodeCallbacks

public object ChangePermissionsAFE inherits KPOCORRESPONDENCE::NodeCallbacks

	override	Boolean	fEnabled = true // Before installing the base modules must be able to "false"
	override	List	fSubTypes = {144}
	
	override function Assoc CBCategoriesUpdatePost( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		updateInfo, \
			Dynamic		context )
			
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			
			Boolean		ok = TRUE
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			Dynamic res
			
			res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'AFESettings' )
				
			if IsUndefined( res ) or IsError( res )
				rtnVal.ok = false
				rtnVal.errMsg = "Cannot read settings 'kpocorrespondence'"
				return rtnVal
			end			
			
			Assoc settings = Assoc.Copy(res)	
			Integer categoryID 	= settings.categoryID
			Integer attrID 		= settings.attrID
			Integer AFEFundValue = Undefined
			
			//check category exists
			List itemCat
			Boolean isExistCat  = false
			for itemCat in Assoc.Keys(updateInfo.AttrData.fData)
				if categoryID in itemCat
					isExistCat  = true
					
					Assoc catValues = $KPOCORRESPONDENCE.Utils.GetAttrValues(updateInfo.AttrData, categoryID)
					AFEFundValue = catValues.(attrID)[1]
					
					break
				end
			end
			If (isExistCat)
				res = $KPOCORRESPONDENCE.AFEUtils.ChangePermissionsAFE(prgCtx, node.pID, AFEFundValue)
				if !res.ok
					rtnVal.ok = false
					rtnVal.errMsg = "Cannot change permissions, nodeID = " + Str.String(node.pID)
					return rtnVal
				end
			end		
			if IsUndefined( rtnVal.OK )	
				rtnVal.OK = ok
				rtnVal.ErrMsg = errMsg
				rtnVal.ApiError = apiError
			end
			
			return rtnVal
		end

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
			
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			
			Boolean		ok = TRUE
			
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			Dynamic res
			
			res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'AFESettings' )
				
			if IsUndefined( res ) or IsError( res )
				rtnVal.ok = false
				rtnVal.errMsg = "Cannot read settings 'kpocorrespondence'"
				return rtnVal
			end			
			
			Assoc settings = Assoc.Copy(res)	
			Integer categoryID 	= settings.categoryID
			Integer attrID 		= settings.attrID
			
			//check category exists
			Boolean isExistCat  = false
			Dynamic itemCat
			Integer AFEFundValue = Undefined
			//without wizard
			for itemCat in createInfo.AddedCategories
				if categoryID == itemCat.Key
					isExistCat  = true
					break
				end
			end
			
			//if node created by wizard
			if !(isExistCat)
				if IsFeature(createInfo, "request") &&
					IsFeature(createInfo.request, "categoryFrame") &&
						IsFeature(createInfo.request.categoryFrame, "fData")
					
					for itemCat in Assoc.Keys(createInfo.request.categoryFrame.fData)
						if categoryID in itemCat
						
							isExistCat  = true
							
							Assoc catValues = $KPOCORRESPONDENCE.Utils.GetAttrValues(createInfo.request.categoryFrame, categoryID)
							AFEFundValue = catValues.(attrID)[1]
							
							break
						end
					end	
					
				end
			end
			
			
			If (isExistCat)
				res = $KPOCORRESPONDENCE.AFEUtils.ChangePermissionsAFE(prgCtx, node.pID, AFEFundValue)
				if !res.ok
					rtnVal.ok = false
					rtnVal.errMsg = "Cannot change permissions, nodeID = " + Str.String(node.pID)
					return rtnVal
				end
			end				
		
			rtnVal.ok = ok
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
		
			return rtnVal
		end

end
