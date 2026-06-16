package KPODOCEXTENSION::NodeCallbacks

public object AutomaticSynchronize inherits KPODOCEXTENSION::NodeCallbacks::NodeCallbacks
	
	override boolean fEnabled = true
	override list fSubTypes = {144}
	
	override function assoc CBAddVersionPost(object dapiCtx, DAPINODE node, dynamic addVerInfo, dynamic context = UNDEFINED)
		
		assoc rtnVal
		dynamic apiError
		string errMsg
		boolean ok = true
		
		dynamic prgCtx = dapiCtx.fPrgCtx
		dapisession dSession = dapiCtx.fSession
		dynamic status
		
		dapinode dParentNode = DAPI.getNodeByID(dSession, node.pParentID)
		if IsNotError(dParentNode) and (dParentNode.pSubType == 136)
			assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledDocument(prgCtx, dParentNode.pID)
			if res.ok and res.value
				//begin temporrary decision to fix mimetype while saving brava merged document 
				if IsDefined(addVerInfo.version) and Str.Lower(addVerInfo.version.pFileType) == '' and Str.Lower(addVerInfo.version.pMimeType) == 'application/octet-stream'
					addVerInfo.version.pMimeType = 'application/pdf'
					DAPI.UpdateVersion(addVerInfo.version)
				end 
				//end
				if addVerInfo.isFirstVersion and DAPI.NumSubNodes(dParentNode) == 1 //(dParentNode.pChildCount == 0)
					$LLIAPI.LLNodeSubsystem.GetItem(node.pSubType).NodeReposition(node, 0)
				end
				boolean isWorkpackSingleDocument = KPODOCEXTENSION::Utils::SysUtils.isWorkpackSingleDocument(dParentNode)
				if isWorkpackSingleDocument or node.pOrdering == 0
					res = KPODOCEXTENSION::Utils::DocUtils.getCompoundRevisions(prgCtx, node.pParentID)
					if res.ok and Length(res.value) > 0
						status = DAPI.getNodeByID(dSession, res.value[1].DocID)
						if IsNotError(status)
							dynamic dTargetDoc = status
							res = KPODOCEXTENSION::Utils::DocUtils.addFileToRevision(prgCtx, dTargetDoc, node, false)
							if !res.ok
								ok = false
								errMsg = Str.Format("Failed EDPM callback automatic synchronize. %1", res.errMsg)
							end
						end
					end
				end
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		return rtnVal
	end
	
	override function assoc CBCreatePre(object dapiCtx, DAPINODE node, assoc createInfo, dynamic context)
		
		assoc rtnVal
		dynamic apiError
		string errMsg
		boolean ok = TRUE
		
		dynamic prgCtx = dapiCtx.fPrgCtx
		if IsFeature(createInfo, 'parent') and IsDefined(createInfo.parent) and createInfo.parent.pSubType == 136
			dapinode dParentNode = createInfo.parent
			assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledDocument(prgCtx, dParentNode.pID)
			if res.ok and res.value
				// Rename master document
				if DAPI.NumSubNodes(dParentNode) == 1
					res = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType).NodeRename(node, dParentNode.pName)
					if !res.ok
						ok = false
						errMsg = Str.Format("Failed EDPM callback automatic synchronize. %1", res.errMsg)
					end
				end
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		return rtnVal
	end
	
end


