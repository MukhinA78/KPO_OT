package KPOEDPM::NodeCallbacks

public Object NodeCallbacks inherits LLIAPI::NodeCallbacks

	override	Boolean	fEnabled = TRUE
	override	List	fSubTypes = { 136 }
	
	override function Assoc CBCategoriesUpdatePre(Object dapiCtx, DAPINODE node, Assoc updateInfo, Dynamic context )
		Assoc		ret, rtnVal
		String		errMsg
		Dynamic		apiError
		Boolean		ok = TRUE
		Object		prgCtx = dapiCtx.fPrgCtx
		
		if /*dapiCtx.fSession.Login.UserID == 1000 ||*/ (node.pName == 'SQ Compound Template')
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		if $KPOEDPM.Utils.CheckNodeClass( dapiCtx, node.pID ) || $KPOEDPM.Utils.CheckNodeClass( dapiCtx, node.pPARENTID ) 
			
			//check if release
			if node.pVOLUMEID != -2000
			DAPINODE volNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.pVolumeID )
			if volNode.pSubType == 136
				return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
			end
			end
			
			rtnVal = $KPOEDPM.Utils.UpdateCompleteNumbers( \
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
		
		if $KPOEDPM.Utils.CheckNodeClass( dapiCtx, node.pPARENTID )
			rtnVal = $KPOEDPM.Utils.UpdateCompleteNumbers( \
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
		
		/*if dapiCtx.fSession.Login.UserID == 1000
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end*/

		if $KPOEDPM.Utils.CheckNodeClass( dapiCtx, node.pPARENTID )
			if !(IsDefined(createInfo.request) && // we have no request when we use API
					IsFeature( createInfo.request, "creationType" ) && 
					IsDefined( createInfo.request.creationType ) && 
					createInfo.request.creationType=="New") //New - when we use WordTemplateManager, Ex - when we create manually
				ret = $KPOEDPM.Utils.UpdateCompleteNumbersAndRenameNode(dapiCtx, node, createInfo, context)
				if ( !ret.Ok )
					rtnVal.Ok = False
					rtnVal.ErrMsg = ret.ErrMsg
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
	
	override function Assoc CBMovePost( Object dapiCtx, DAPINODE node, Assoc moveInfo, Dynamic context )
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		Boolean		ok = TRUE
		
		if $KPOEDPM.Utils.CheckNodeClass( dapiCtx, node.pID ) //(node.pSubType in $TLDOCNUMBERING.Constants.fSupportedObjectTypes && destSubType != 3033) 
			
			rtnVal = $KPOEDPM.Utils.UpdateCompleteNumbers( \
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

	override function Assoc CBDeletePre(\
		DAPINODE		node,\
		Dynamic			deleteInfo		= UNDEFINED,\
		Dynamic			context			= UNDEFINED )

		Assoc		ret, rtnVal
		Object		dapiCtx
		Integer		status = DAPI.OK
		Boolean		reallyDelete = TRUE
		
		dapiCtx = deleteInfo.DapiCtx
		
		if $KPOEDPM.Utils.CheckNodeClass( dapiCtx, node.pID )
			ret = $KPOEDPM.Utils.DeleteNodeSequenceSettings( dapiCtx.fPrgCtx, node.pID, node.pSubType, node.pVersionNum )
			if IsUndefined( ret.OK )
				rtnVal.ok = false  
				rtnVal.ErrMsg = ret.ErrMsg
				rtnVal.ApiError = ret.ApiError
				//rtnVal.Status = status  
			else
				rtnVal.ok = true
				rtnVal.Status = status
				rtnVal.ReallyDelete = reallyDelete	
			end
		
		else
			rtnVal.ok = true
			rtnVal.Status = status
			rtnVal.ReallyDelete = reallyDelete
		end
		
		return rtnVal

	end

end
