package KPOCORRESPONDENCE::NodeCallbacks

public object UpdateAttachmentCategory inherits KPOCORRESPONDENCE::NodeCallbacks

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
			
			res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
				
			if IsUndefined( res ) or IsError( res )
				rtnVal.ok = false
				rtnVal.errMsg = "Cannot read settings 'kpocorrespondence'"
				return rtnVal
			end			
			
			Assoc settings = Assoc.Copy(res)	
			Integer categoryID 	= settings.categoryID
			List attrsForCopy 		= settings.AttrsForCopy
			
			List tmpCat
			Boolean catExists = false
			for tmpCat in Assoc.Keys(updateInfo.attrData.fData)
				if categoryID in tmpCat
					catExists = TRUE
					break
				end
			end
			
			if (catExists)
				Assoc origValues = $SSCOMMON.Utils.GetAttrValues(updateInfo.attrData, categoryID)
				if Length(Assoc.Keys(origValues)) == 0
					rtnVal.ok = false
					rtnVal.errMsg = "Cannot parse category"
					return rtnVal
				end
				
				res = $KPOCORRESPONDENCE.Utils.GetXReferenses(prgCtx, node.pID, 'CORRESP_ATTACHMENT')
				if (!res.ok)
					rtnVal.ok = false
					rtnVal.errMsg = "Cannot get XReferences 'CORRESP_ATTACHMENT' " + res.errMsg
					return rtnVal
				end	
				List attachNodeIDs = res.value
				
				Integer attachNodeID
				for attachNodeID in attachNodeIDs
					DAPINODE attachNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, attachNodeID)
					//check recycled
					//if ($recyclebin && $recyclebin.Recycle.IsRecycled(prgCtx, attachNode).recycled)
					if $SSCOMMON.Utils.IsRecycled(prgCtx, attachNodeID)
						continue
					end
					// Get AttrData
					res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, attachNode, TRUE )
					If !res.OK
						rtnVal.ok = false
						rtnVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetNewnodeCategories] + " " + Str.String(res.errMsg)
						return rtnVal
					end
					Dynamic attachAttrData = res.AttrData
					Integer attrID
					for attrID in attrsForCopy
						if Assoc.IsKey(origValues, attrID)
							//set values
							$SSCOMMON.Utils.SetAttrValue(attachAttrData, categoryID, attrID, origValues.(attrID)[1])//now not work for multiline attrs
						end
					end
					//update category
					Object newllNode = $LLIAPI.LLNodeSubSystem.getItem( attachNode.pSubType )						
					res = newllnode.NodeCategoriesUpdate( attachNode, attachAttrData )
					
					if !res.OK
						rtnVal.ok = false
						rtnVal.errMsg = [KPOCORRESPONDENCE_ERRORS.UpdateCategory] + " attachNodeID=" + Str.String(attachNodeID) + Str.String(res.errMsg)
						return rtnVal		
					end	
										
				end
			end
						
			if IsUndefined( rtnVal.OK )	
				rtnVal.OK = ok
				rtnVal.ErrMsg = errMsg
				rtnVal.ApiError = apiError
			end
			
			return rtnVal
		end

end
