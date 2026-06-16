package CATEGORYEDITOR::WebNodeActions

public object EditReleaseCategories inherits WEBNODE::WebNodeAction
	
	override	Boolean	fEnabled = true
	override	string	fWebScript = "CategoryEditor/EditCategoriesAction/index.html"
	
	override function List _Nodetypes()
		return	{136}
	end
	
	override function Assoc _SubclassExecute(\
			Object	webNode,\
			Record	request )
		
		Assoc		response = ._NewResponse()
		Assoc 		data = Assoc.CreateAssoc()
		DAPINODE	node = request.node
		
		data.nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( node )
			
		Object	prgCtx	= request.prgctx
		assoc rule, group, cs = $CATEGORYEDITOR.Utils.getCommonSettings( prgCtx )
		boolean ep = false
		for rule in cs.rules
			
			for group in rule.groups
				
				if ($SSCommon.Utils.IsUserInGroup(prgCtx, prgCtx.fUserID, group.GroupID).found)
					
					ep = true
					break
				end
				if (ep)
					
					break
				end
			end
		end
		response.fEnoughPermissions = ep
		response.fNodeID = node.pID
		assoc	categoriesData = $CATEGORYEDITOR.Utils.getCategories(prgCtx, response.fNodeID)
		response.fCategories =  assoc{}
		if (categoriesData.ok && categoriesData.data.found)
			response.fCategories = categoriesData.data.categories
		end
		return response
	end
	
	override function Assoc _SubclassExecuteComponents(\
			Dynamic	request,\
			Dynamic	response )
		
		Assoc	guiComponents = request.guiComponents
		Object	pageManager = request.pageManager
		Object	livelink = guiComponents.livelink
		Object	webNode			= request.WebNode
		Assoc	status			= $LLIApi.NodeUtil.GetNodeTypeName( request.node, true )
		guiComponents.LocationDisplay.SetIsEnabled( true )
		guiComponents.title.SetPictogram( webNode.GifProperty() )
		guiComponents.title.SetPictogramAlt( Str.Format( str.format("Edit categories for document: %1"), status.name ) )
		guiComponents.title.SetBGImage( webNode.BGImage() )
		guiComponents.title.SetTitle1( Str.Format( str.format("Edit categories for document: %1"), status.name ) )
		guiComponents.title.SetTitle2( request.node.pName )
		
		livelink.SetContentHTMLFile ( .WebScriptPrefix( .Module() ), .fWebscript )
		
		pageManager.SetTitleString( Str.Format( [WebNode_HTMLLabel.Properties12_], status.name, request.node.pName ) ) 
		pageManager.SetContentComponents( { livelink } )
		
		// Don't overwrite [legacy] work done by _SubclassExecute
		if ( IsFeature( response, 'data' ) )
			if ( ! IsFeature( response.data, 'guiComponents') )
				response.data.guiComponents = guiComponents
			else
				guiComponents = response.data.guiComponents
			end
			
			if ( ! IsFeature( response.data, 'pageManager') )
				response.data.pageManager = pageManager
			end
		end
		
		return guiComponents
	end
end
