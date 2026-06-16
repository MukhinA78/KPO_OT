package KPODOCEXTENSION::WebNodeAction

public object EdpmMarkAsArchived inherits KPODOCEXTENSION::WebNodeAction::WebNodeAction
	
	override boolean fEnabled = True
	
	override function list _Nodetypes() 
		
		return {$TypeCompoundDoc}
	end
	
	override function assoc _SubclassExecute(object webNode, record request)
		
		assoc response = ._NewResponse()
		object prgCtx = request.prgCtx
		dapinode node = request.node
		
		integer CatID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID(prgCtx, node.pID)
		if IsDefined(CatID)
			object attrData = $KPOTRANSMITTALEXTENSION.AttrData.New(prgCtx, node.pID, node.pVersionNum)
			attrData.DBGet()
			attrData.ValueSetByAttrName(CatID, 'Exists in archive', {true})
			attrData.DBPut()
		end
		
		// Generate cover sheet
		/*
		assoc res = KPODOCEXTENSION::UTILS::DocUtils.generateCoverSheet(prgCtx, node)
		if !res.OK
			response.error.message = res.errMsg
		end */
		
		if isFeature(request,'NextURL')
			response.location = request.NextURL
		else
			response.location = Str.format("%1?func=ll&objId=%2&objAction=browse", request.SCRIPT_NAME, node.pVolumeID)
		end
		
		return response
	end
	
end
