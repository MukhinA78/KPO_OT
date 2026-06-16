package KPOHR::NodeCallbacks::Binders

public object UpdatePersonInChildNodes inherits KPOHR::NodeCallbacks

	override	Boolean	fEnabled = true
	override	List	fSubTypes = {31066} //Binder
	
	override function Assoc CBCategoriesUpdatePost( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Assoc		updateInfo, \
			Dynamic		context )
			
			Assoc		retVal
			String		errMsg
			Dynamic		apiError
			
			if dapiCtx.fSession.Login.UserID == 1000
				return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
			end
			Dynamic res
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			
			//read settings
			res = $KPOHR.Utils.GetPersonnelRegisterSettings( prgCtx )
							
			if IsUndefined( res ) or IsError( res )
				retVal.ok = false
				retVal.errMsg = "Cannot read settings 'kpohr'"
				return retVal
			end			
			
			Assoc settings = Assoc.Copy(res)	
			
			List tmpCat
			Boolean catExists = false
			for tmpCat in Assoc.Keys(updateInfo.attrData.fData)
				if settings.categoryID in tmpCat
					catExists = TRUE
					break
				end
			end
			
			if (catExists)
				//do logic
				Dynamic row
				Integer newPerson = Undefined
				//find changed person
				for row in updateInfo.valueChanges
					if row.AttrID == settings.AttrPersonID
						if row.Old != row.New 
							newPerson = row.New
						end
						break
					end
				end
				Dynamic childAttrData
				if IsDefined(newPerson)
					List children = $KPOHR.Utils.GetListAllSubNodeIDs( prgCtx, node.pID)
					
					Integer childID
					for childID in children
						DAPINODE child = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, childID)
						if( isUndefined( child ) || isError( child )  )
							continue
						end
						// Get AttrData
						res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, child, TRUE )
						If !res.OK
							retVal.ok = false
							retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetNewnodeCategories] + " " + Str.String(res.errMsg)
							return retVal
						end
						childAttrData = res.AttrData
				
						//set value
						$SSCOMMON.Utils.SetAttrValue(childAttrData, settings.categoryID, settings.AttrPersonID, newPerson)//now not work for multiline attrs
												
						//update category
						Object newllNode = $LLIAPI.LLNodeSubSystem.getItem( child.pSubType )						
						res = newllnode.NodeCategoriesUpdate( child, childAttrData)
						
						if !res.OK
							retVal.ok = false
							retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.UpdateCategory] + " attachNodeID=" + Str.String(childID) + Str.String(res.errMsg)
							return retVal		
						end	
								
					end
				end
			end
			
			
			retVal.OK = true
			retVal.ErrMsg = errMsg
			retVal.ApiError = apiError
						
			return retVal
		end

end
