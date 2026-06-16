package KPODICTIONARIES

public object CompoundDoc inherits LLIAPI::LLNode::CompoundDoc
	
	override	Boolean	fEnabled = true
	
	override function Assoc NodeCreateAttributes(DAPINODE node, Dynamic createInfo, Dynamic context)
		
		Assoc		result
		Assoc		rtnval
		DAPINODE	inheritNode
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = TRUE
		Dynamic		attrData
		Integer		cacheID = 0
		Integer		id = 0
		Integer		verNum = 0
		Object		dapiCtx = createInfo.DapiCtx
		
		result = .CheckCreateAttributes(node, createInfo, context)
		
		if (!result.ok)
			
			ok = FALSE
			rtnVal = result
			
		elseif (result.ProcessAttributes)
			
			//	Set up information to retrieve attribute data.
			
			if IsFeature(createInfo, "AttrDataObj") && IsDefined(createInfo.AttrDataObj)
			
				attrData = createInfo.AttrDataObj
			else
				
				if IsFeature(createInfo, "AttrCacheID") && (createInfo.AttrCacheID != 0)
					cacheID = createInfo.AttrCacheID
				end
				
				if IsFeature(createInfo, "InheritNode") && IsDefined(createInfo.InheritNode)
					
					inheritNode = createInfo.InheritNode
					
					result = $LLIApi.LLNodeSubsystem.GetItem(inheritNode.pSubType).NodeAssociatedInheritOriginalGet(inheritNode)
					
					if !result.OK
						ok = FALSE
						rtnval = result
					else
						inheritNode = result.Node
						
						id = inheritNode.pID
						
						//	See whether to inherit from a specified version or the current version of the inheritance node.
						
						if IsDefined(createInfo.VersionNum)
							
							verNum = createInfo.VersionNum
						else
							verNum = inheritNode.pVersionNum
						end
					end
				end
				
				//	If getting attribute data and storing it is necessary.
				
				if ok && ((cacheID != 0) || IsDefined(inheritNode))
					
					//	Retrieve the attribute data.
					
					result = $LLIApi.AttrUtil.GetAttrDataWithSourceOption(\
																dapiCtx.fPrgCtx, \
																cacheID, \
																id, \
																verNum, \
																TRUE, \
																$LLIApi.AttrSourceOriginal, \
																0, \
																0, \
																FALSE, \
																TRUE, \
																TRUE)
					
					if !result.OK
						ok = FALSE
						rtnval = result
					else
						//	Store the attributes in the database.
						
						attrData = result.AttrData
					end
				end
			end
			
			// If there is attrData, store it
			
			// ------------------------ OVERRIDE ------------------------
			
			if ok && IsDefined(attrData)
				
				String sqlExist = "SELECT * FROM [PMEDocs_CreatedCompaundDocs] WHERE [NodeID] = " + Str.ValueToString(node.pID)
				Dynamic				prgCtx		= dapiCtx.fPrgCtx, dbResults
				Object				dbConnect	=	prgCtx.fDbConnect
				CAPICONNECT			LLConnect	=	dbConnect.fConnection
				if (dbConnect.StartTrans())
					
					dbResults = CAPI.Exec(LLConnect, sqlExist)
					dbConnect.EndTrans(IsNotError(dbResults))
				end
				/*
				if(IsDefined(dbResults) && IsDefined(dbResults) && Length(dbResults) <= 0)
				
					Dynamic		WebNode = $WebNode.WebNodes.GetItem(node.pSubType), llnode, dNodeData
	
					if(IsNotError(WebNode))
					
						llnode = WebNode.LLNode()
						if(IsNotError(llnode))		
							
							dNodeData = llnode.NodeCategoriesGet(node)
				
							if(dNodeData.OK)
				
								go = true
							end			
						end
					end
				end
				*/
			end
			
			// ------------------------ OVERRIDE ------------------------
			
			if ok && IsDefined(attrData)
				
				attrData.fID = node.pID
				attrData.fVerNum = node.pVersionNum
				attrData.fIsMajorVersion = !createInfo.AdvVersionControl 
				
				result = attrData.DbPut(.IsAttrValueRequired())
				
				if !result.OK
					
					ok = FALSE
					rtnval = result
				else
					
					createInfo.AddedCategories = result.AddedCategories
					createInfo.DeletedCategories = result.DeletedCategories
					createInfo.ValueChanges = result.ValueChanges
					
					if IsFeature(createInfo, "attrChanges") && IsDefined(createInfo.attrChanges) && Length(createInfo.attrChanges) > 0
						createInfo.ValueChanges = $LLIApi.RecArrayPkg.MergeSimilarRecArrays(createInfo.ValueChanges, createInfo.attrChanges)
					end
				end
			end
		end
		
		if IsUndefined(rtnval.OK)
			
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end