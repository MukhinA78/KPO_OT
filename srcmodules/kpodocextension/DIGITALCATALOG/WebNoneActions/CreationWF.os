package DIGITALCATALOG::WebNoneActions

public Object CreationWF inherits DIGITALCATALOG::WebNoneActions::WebNodeAction
	
	override	Boolean		fEnabled = true
	override	string		fWebScript = "DigitalCatalog\CreationWF\index.html"
	
	override function List _Nodetypes()
		return	{ $TypeCompoundDoc }
	end
	
	override function Assoc _SubclassExecute(\
			Object	webNode,\
			Record	request )
		
		dynamic		prgCtx = request.prgctx
		assoc		response = ._NewResponse()
		dapinode	node = request.node
		boolean		isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		dynamic		res = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		
		if isFeature(res,"adminsGroupID") && isDefined(res.adminsGroupID)
			boolean	isDCAdmin = $DIGITALCATALOG.Utils.checkUserInGroup( prgCtx, prgCtx.fUserID, res.adminsGroupID )
			response.data.isDCAdmin = isDCAdmin
		end
		
		response.data.nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( node )
		response.data.cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		response.data.ms = $DIGITALCATALOG.DCUtils.getMappingSettings( prgCtx )
		response.data.isAdmin = isAdmin
		
		webNode._Location( prgCtx, request, response )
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
		guiComponents.title.SetPictogramAlt( Str.Format( [WebNode_AltTextLabel.Properties1], status.name ) )
		guiComponents.title.SetBGImage( webNode.BGImage() )
		guiComponents.title.SetTitle1( Str.Format( [WebNode_HTMLLabel.Properties1_], status.name ) )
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
