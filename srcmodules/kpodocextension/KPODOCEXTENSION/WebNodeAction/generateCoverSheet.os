package KPODOCEXTENSION::WebNodeAction

public object generateCoverSheet inherits KPODOCEXTENSION::WebNodeAction::WebNodeAction
	
	override boolean fEnabled = True
	
	override function list _Nodetypes() 
		
		return { $TypeCompoundDoc }
	end
	
	override function assoc _SubclassExecute(object webNode, record request)
		
		assoc response = ._NewResponse()
		object prgCtx = request.prgCtx
		dapinode node = request.node
		
		
		assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledByType(prgCtx, node.pID, {"CON1", "VEN"})
		if res.ok and res.value
			// Generate cover sheet for supplier numbering (CON1, VEN)
			res = KPODOCEXTENSION::UTILS::DocUtils.generateCoverSheet(prgCtx, node)
			if !res.OK
				response.error.message = res.errMsg
			end
		elseif !res.value
			// Generate cover sheet for kpo numbering (CON3)
			res = KPODOCEXTENSION::UTILS::DocUtils.generateCoverSheetWord_KPO(prgCtx, node)
			if !res.OK
				response.error.message = res.errMsg
			end
		end
		
		if isFeature(request,'NextURL')
			response.location = request.NextURL
		else
			response.location = Str.format("%1?func=ll&objId=%2&objAction=browse", request.SCRIPT_NAME, node.pVolumeID)
		end
		
		return response
	end
	
end
