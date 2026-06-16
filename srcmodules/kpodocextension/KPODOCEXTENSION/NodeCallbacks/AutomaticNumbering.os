package KPODOCEXTENSION::NodeCallbacks

public object AutomaticNumbering inherits KPODOCEXTENSION::NodeCallbacks::NodeCallbacks
	
	override boolean fEnabled = true
	
	override list fSubTypes = {136}
	
	override function assoc CBCreate(object dapiCtx, DAPINODE node, assoc createInfo, dynamic context)
		
		assoc rtnVal
		string errMsg
		dynamic apiError
		dynamic prgCtx = dapiCtx.fPrgCtx
		dapisession dSession = prgCtx.DSession().fSession
		
		assoc checkVal = $CMBase.NodeUtils.GetVolumeNode(prgCtx, node)
		if not checkVal.ok
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		if checkVal.volumeNode.pSubtype == $ApplTypeDocumentTemplateVolume
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		
		dapinode parentNode = DAPI.getNodeByID(dSession, node.pPARENTID)
		if parentNode.pSUBTYPE == $TypeCompoundDoc
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		if not IsFeature(createInfo, 'request')
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		if not IsFeature(createInfo.request, 'Document1Create')
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		if not IsFeature(createInfo.request.Document1Create, 'classid')
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		integer classid = createInfo.request.Document1Create.classid
		if IsUndefined(classid)
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledClassification(prgCtx, classid)
		if res.ok and res.value
			// Generate edpm system name
			res = KPODOCEXTENSION::Utils::SysUtils.generateEdpmSystemNameByNode(prgCtx, node)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed kpo automatic numbering: %1', res.errMsg)
				return rtnVal
			end
		end
		
		rtnVal.ok = true
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		return rtnVal
	end
	
	override function assoc CBCategoriesUpdatePost(object dapiCtx, DAPINODE node, assoc updateInfo, dynamic context)
		
		assoc rtnVal
		string errMsg
		dynamic apiError
		dynamic prgCtx = dapiCtx.fPrgCtx
		dapisession dSession = prgCtx.DSession().fSession
		
		assoc checkVal = $CMBase.NodeUtils.GetVolumeNode(prgCtx, node)
		if not checkVal.ok
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		if checkVal.volumeNode.pSubtype == $ApplTypeDocumentTemplateVolume
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		
		dapinode parentNode = DAPI.getNodeByID(dSession, node.pPARENTID)
		if parentNode.pSUBTYPE == $TypeCompoundDoc
			rtnVal.ok = true
			rtnVal.errMsg = errMsg
			rtnVal.apiError = apiError
			return rtnVal
		end
		
		assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledDocument(prgCtx, node.pID)
		if res.ok and res.value
			res = KPODOCEXTENSION::Utils::SysUtils.generateEdpmSystemNameByNode(prgCtx, node)
			if !res.ok
				rtnVal.ok = false
				rtnVal.errMsg = Str.Format('Failed kpo automatic numbering: %1', res.errMsg)
				return rtnVal
			end
			string newName = res.value
			string oldName = node.pName
			if IsDefined(newName) and (oldName != newName) //and IsUndefined(Str.LocateI(oldName, newName))
				//if node has category CON3 and oldName contains automatic number (newName) it is not necessary to rename node
				Assoc catRes = KPODOCEXTENSION::Utils::SysUtils.isControlledByType(prgCtx, node.pID, {"CON3"}) 
				if !( isDefined( Str.LocateI(oldName, newName) ) ) //&& !( catRes.ok and catRes.value )
					boolean isWorkpackSingleDocument = KPODOCEXTENSION::Utils::SysUtils.isWorkpackSingleDocument(node)
					
					if not isWorkpackSingleDocument
						if IsUndefined(node.pEXATT1) or (IsDefined(node.pEXATT1) and node.pEXATT1 != 'R')
							dynamic status = DAPI.RenameNode(node, newName)
							if IsError(status)
								EchoError(Str.Format('Failed kpo automatically rename %1 to %2 by node id %3', 
									oldName,
									res.value,
									node.pID
								))
							end
						end
					end
				end
				/*
				res = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType).NodeRename(node, res.value)
				if !res.ok
					rtnVal.ok = false
					rtnVal.errMsg = Str.Format('Failed kpo automatic numbering: %1', res.errMsg)
					return rtnVal
				end*/
			end
		end
		
		rtnVal.ok = true
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		return rtnVal
	end
	
end
