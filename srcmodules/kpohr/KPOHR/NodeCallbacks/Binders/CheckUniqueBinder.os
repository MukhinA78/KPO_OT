package KPOHR::NodeCallbacks::Binders

public object CheckUniqueBinder inherits KPOHR::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {31066} //Binder
	
	/**
		* Callback which is executed before a node is created.
		* 
		* This can be used to do error checking or set flags in createInfo. CBCreatePre cannot be used for the latter purpose as
		* it is invoked after the call to DAPI.CreateNode.
		*
		* @param {Object} dapiCtx
		* @param {Assoc} createInfo
		* @param {Dynamic} context
		*
		* @return {Assoc}
		* @returnFeature {Boolean} ok
		* @returnFeature {String} errMsg
		* @returnFeature {Dynamic} apiError
		*/
	override function Assoc CBCreateInit( \
			Object		dapiCtx, \
			Assoc		createInfo, \
			Dynamic		context )
			
			Assoc		rtnVal
			Dynamic		apiError
			if dapiCtx.fSession.Login.UserID == 1000
				return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
			end
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			Dynamic res 
			
			res = $KPOHR.Utils.GetPersonnelRegisterSettings( prgCtx )
				
			if IsUndefined( res ) or IsError( res )
				rtnVal.ok = false
				rtnVal.errMsg = "Cannot read settings 'kpohr'"
				return rtnVal
			end			
						
			Assoc settings = Assoc.Copy(res)
			Assoc categoryValues
			if( isFeature( createInfo, 'request') && IsFeature(createInfo.request, "categoryFrame"))
				categoryValues = $SSCOMMON.Utils.GetAttrValues(createInfo.request.categoryFrame, settings.categoryID)
			elseif( isFeature( createInfo, 'AttrDataObj') ) 
				categoryValues = $SSCOMMON.Utils.GetAttrValues(createInfo.AttrDataObj, settings.categoryID)
			else
				rtnVal.ok = true
				rtnVal.errMsg = Undefined
				rtnVal.apiError = apiError
				return rtnVal
			end
			
			Integer PersonID = categoryValues.(settings.AttrPersonID)[1]
			
			Dynamic			dbResults
										
			res = $KPOHR.Utils.GetBinderByPersonID(prgCtx, PersonID)
			if (!res.ok)
				rtnVal.ok = FALSE
				rtnVal.errMsg = res.errMsg
				return rtnVal
			end
				
			dbResults  = res.Value
			
			if Length(dbResults) > 0
				rtnVal.ok = false
				rtnVal.errMsg = [KPOHR.NodeExists] + ": " + \
								"NodeID = " + Str.String(dbResults[1].DataID) + ", " + dbResults[1].Name
								
				rtnVal.apiError = apiError
			else
				rtnVal.ok = true
				rtnVal.errMsg = Undefined
				rtnVal.apiError = apiError
			end	
			
			return rtnVal
		end
		
		override function Assoc CBCategoriesUpdatePost( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		updateInfo, \
			Dynamic		context )
			
			Assoc		rtnVal
			Dynamic		apiError
			
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			Dynamic res 
			if dapiCtx.fSession.Login.UserID == 1000
				return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
			end
			res = $KPOHR.Utils.GetPersonnelRegisterSettings( prgCtx )
				
			if IsUndefined( res ) or IsError( res )
				rtnVal.ok = false
				rtnVal.errMsg = "Cannot read settings 'kpohr'"
				return rtnVal
			end			
						
			Assoc settings = Assoc.Copy(res)	
			
			Assoc categoryValues = $SSCOMMON.Utils.GetAttrValues(updateInfo.AttrData, settings.categoryID)
			
			Integer PersonID = categoryValues.(settings.AttrPersonID)[1]
			
			Dynamic			dbResults
										
			res = $KPOHR.Utils.GetBinderByPersonID(prgCtx, PersonID)
			if (!res.ok)
				rtnVal.ok = FALSE
				rtnVal.errMsg = res.errMsg
				return rtnVal
			end
				
			dbResults  = res.Value
			
			if Length(dbResults) > 0
				List ids =	RecArray.ColumnToList(dbResults, 'DataID')
				ids = List.SetRemove(ids, node.pID) //remove this hode from results
				if Length(ids) > 0
					rtnVal.ok = false
					rtnVal.errMsg = [KPOHR.NodeExists] + ": " + \
									"NodeID = " + Str.String(ids[1]) 
									
					rtnVal.apiError = apiError
					return rtnVal
				end
			end
			
			rtnVal.ok = true
			rtnVal.errMsg = Undefined
			rtnVal.apiError = apiError
				
			return rtnVal
		end

end
