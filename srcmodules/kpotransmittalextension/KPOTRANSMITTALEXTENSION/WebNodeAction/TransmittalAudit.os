package KPOTRANSMITTALEXTENSION::WebNodeAction

public object TransmittalAudit inherits WEBNODE::WebNodeAction
	
	override	Boolean	fEnabled = true
	override	string		fWebScript = "TransmittalAudit/index.html"
	
	override function List _Nodetypes()
		return	{ 31401 }
	end
	
	override function Assoc _SubclassExecute(\
			Object	webNode,\
			Record	request )
		
		Dynamic		prgCtx = request.prgctx
		Assoc		response = ._NewResponse()
		Assoc 		data = Assoc.CreateAssoc()
		DAPINODE	node = request.node
		
		data.nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( node )
		
		response.data = data
		string	sqlStr	= "select * from [KPO_EDPM_Transmittal_Audit] where [NodeID]=%1"
		sqlStr	= str.format( sqlStr, node.pID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		data.auditData = res
		// Add location data
		webNode._Location(prgCtx, request, response)
		
		return response
	end
	
	override function Assoc _SubclassExecuteComponents(\
			Dynamic	request,\
			Dynamic	response )
		
		Assoc	guiComponents = request.guiComponents
		Object	pageManager = request.pageManager
		//Object	prgCtx = request.prgCtx
		Object	livelink = guiComponents.livelink
		//String	supportPrefix	= .Module().SupportPrefix()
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