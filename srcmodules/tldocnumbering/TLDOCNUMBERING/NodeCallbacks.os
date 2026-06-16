package TLDOCNUMBERING

public object NodeCallbacks inherits LLIAPI::NodeCallbacks

	override	Boolean	fEnabled = True
	override	List	fSubTypes = { 144, 749 }

	
	override function Assoc CBCategoriesUpdatePre(Object dapiCtx, DAPINODE node, Assoc updateInfo, Dynamic context )
		Assoc		ret, rtnVal
		String		errMsg
		Dynamic		apiError
		Boolean		ok = TRUE
		
		if (node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes) 
			rtnVal = $TLDOCNUMBERING.Utils.UpdateCompleteNumbers( \
						dapiCtx.fPrgCtx, \
						node.pID, \
						node.pName, \
						node.pSubType, \
						node.pVersionNum, \
						updateInfo,
						updateInfo.attrData.fDefinitions, \
						updateInfo.attrData.fData )	
			
			if ( rtnVal.Ok && rtnVal.ChangeNodeName && node.pName != rtnVal.NewNodeName )
				ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, rtnVal.NewNodeName )
				if ( !ret.Ok )
					rtnVal.Ok = False
					rtnVal.ErrMsg = ret.ErrMsg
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
	
	override function Assoc CBCopyPost( Object dapiCtx, DAPINODE node, Assoc copyInfo, Dynamic context )
		Assoc		ret, rtnVal
		String		errMsg
		Dynamic		apiError
		Boolean		ok = TRUE
		
		if (copyInfo.CopiedNode.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes)
			rtnVal = $TLDOCNUMBERING.Utils.UpdateCompleteNumbers( \
						dapiCtx.fPrgCtx, \
						copyInfo.CopiedNode.pID, \
						copyInfo.CopiedNode.pName, \
						copyInfo.CopiedNode.pSubType, \
						copyInfo.CopiedNode.pVersionNum, \
						copyInfo, \
						UNDEFINED, \
						UNDEFINED )
			
			if ( rtnVal.Ok && rtnVal.ChangeNodeName && node.pName != rtnVal.NewNodeName )
				ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, copyInfo.CopiedNode.pParentID, copyInfo.CopiedNode, rtnVal.NewNodeName )					
				if ( !ret.Ok )
					rtnVal.Ok = False
					rtnVal.ErrMsg = ret.ErrMsg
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
	
	override function Assoc CBCreate( Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context )
		Assoc		ret, rtnVal
		String		errMsg
		Dynamic		apiError
		Boolean		ok = True
		
		/* add 19.05.2017 by voropaevm */
		/* check 'creationType' like in PMEPATCHES::NodeCallbacks.GeneratePMETemplate(), but use when we not generate new document by world template manager */
		if !(IsDefined(createInfo.request) && // we have no request when we use API
				IsFeature( createInfo.request, "creationType" ) && 
				IsDefined( createInfo.request.creationType ) && 
				createInfo.request.creationType=="New") //New - when we use WordTemplateManager, Ex - when we create manually
			ret = $TLDOCNUMBERING.Utils.UpdateCompleteNumbersAndRenameNode(dapiCtx, node, createInfo, context)
			if ( !ret.Ok )
				rtnVal.Ok = False
				rtnVal.ErrMsg = ret.ErrMsg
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
	
	override function Assoc CBMovePost( Object dapiCtx, DAPINODE node, Assoc moveInfo, Dynamic context )
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		Boolean		ok = TRUE
		Integer		destSubType = moveInfo.LLParent.fSubType
		
		if (node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes && destSubType != 3033) 
			
			rtnVal = $TLDOCNUMBERING.Utils.UpdateCompleteNumbers( \
							dapiCtx.fPrgCtx, \
							node.pID, \
							node.pName, \
							node.pSubType, \
							node.pVersionNum, \
							moveInfo, \
							Undefined, \
							Undefined )	
			
			if ( rtnVal.Ok && rtnVal.ChangeNodeName && node.pName != rtnVal.NewNodeName )
			
				Assoc ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, rtnVal.NewNodeName )
				if ( !ret.Ok )
					rtnVal.Ok = False
					rtnVal.ErrMsg = ret.ErrMsg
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
	
	override function Assoc CBPurgePre( DAPINODE node, Dynamic deleteInfo = UNDEFINED, Dynamic context = UNDEFINED )
		Assoc		ret, rtnVal
		Object		dapiCtx
		Integer		status = DAPI.OK
		
		dapiCtx = deleteInfo.DapiCtx
		
		ret = $TLDOCNUMBERING.Utils.DeleteNodeSequenceSettings( dapiCtx.fPrgCtx, node.pID, node.pSubType, node.pVersionNum )
		if IsUndefined( ret.OK )
			rtnVal.OK = false  
			rtnVal.ErrMsg = ret.ErrMsg
			rtnVal.ApiError = ret.ApiError
			//rtnVal.Status = status  
		else
			rtnVal.Ok = true
			rtnVal.Status = status
		end
		return rtnVal
	end
end