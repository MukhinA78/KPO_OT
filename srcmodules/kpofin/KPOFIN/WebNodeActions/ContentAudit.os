package KPOFIN::WebNodeActions

public object ContentAudit inherits WEBNODE::WebNodeAction
	
	override	Boolean	fEnabled = true
	override	string		fWebScript = "ContentAudit/index.html"
	
	override function List _Nodetypes()
		return	{136}
	end
	
	override function Assoc _SubclassExecute(\
			Object	webNode,\
			Record	request)
		
		Dynamic		prgCtx = request.prgctx
		Assoc		response = ._NewResponse()
		Assoc 		data = Assoc.CreateAssoc()
		DAPINODE	node = request.node
		
		data.nodeRec = $WebNode.WebNodeUtils.NodeToWebNode(node)
		data.auditData = $Kpofin.AuditUtils.getCompaundContentAudit(prgCtx, node.pID)
		
		response.data = data
		
		// Add location data
		webNode._Location(prgCtx, request, response)
		
		return response
	end
	
	override function Assoc _SubclassExecuteComponents(\
			Dynamic	request,\
			Dynamic	response)
		
		Assoc	guiComponents = request.guiComponents
		Object	pageManager = request.pageManager
		
		Object	livelink = guiComponents.livelink
		
		Object	webNode			= request.WebNode
		Assoc	status			= $LLIApi.NodeUtil.GetNodeTypeName(request.node, true)
		guiComponents.LocationDisplay.SetIsEnabled(true)
		guiComponents.title.SetPictogram(webNode.GifProperty())
		guiComponents.title.SetPictogramAlt(Str.Format([WebNode_AltTextLabel.Properties1], status.name))
		guiComponents.title.SetBGImage(webNode.BGImage())
		guiComponents.title.SetTitle1(Str.Format([WebNode_HTMLLabel.Properties1_], status.name))
		guiComponents.title.SetTitle2(request.node.pName)
		
		livelink.SetContentHTMLFile (.WebScriptPrefix(.Module()), .fWebscript)
		
		pageManager.SetTitleString(Str.Format([WebNode_HTMLLabel.Properties12_], status.name, request.node.pName)) 
		pageManager.SetContentComponents({ livelink })
		
		// Don't overwrite [legacy] work done by _SubclassExecute
		if (IsFeature(response, 'data'))
			if (!IsFeature(response.data, 'guiComponents'))
				response.data.guiComponents = guiComponents
			else
				guiComponents = response.data.guiComponents
			end
			
			if (!IsFeature(response.data, 'pageManager'))
				response.data.pageManager = pageManager
			end
		end
		
		return guiComponents
	end
end
