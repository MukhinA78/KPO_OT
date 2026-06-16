package KPOFIN::WebNodeActions

public object UnionMemoWithInvoice inherits WEBNODE::WebNodeAction
	
	override	Boolean	fEnabled = true
	string		fHTML = "unionMemoWithInvoice.html"
	
	override function List _Nodetypes()
		return	{136}
	end
	
	override function Assoc _SubclassExecute(\
			Object	webNode,\
			Record	request )
		
		Assoc	response = ._NewResponse()
		response.srcNodeID = request.node.pID
		return response
	end
	
	override function Assoc _SubclassExecuteComponents(\
			Dynamic	request,\
			Dynamic	response )
		
		Assoc	guiComponents	= request.guiComponents
		Object	pageManager		= request.pageManager
		Object	livelink		= guiComponents.livelink
		Object	webNode			= request.WebNode
		Assoc	status			= $LLIApi.NodeUtil.GetNodeTypeName( request.node, true )
		guiComponents.LocationDisplay.SetIsEnabled( true )
		guiComponents.title.SetPictogram( webNode.GifProperty() )
		guiComponents.title.SetPictogramAlt( Str.Format( "Union Memo : %1 with invoice.", status.name ) )
		guiComponents.title.SetBGImage( webNode.BGImage() )
		guiComponents.title.SetTitle2( Str.Format( "Union Memo : %1 with invoice.", request.node.pName ) )
		
		livelink.SetContentHTMLFile ( .WebScriptPrefix( .Module() ), .fHTML )
		
		pageManager.SetContentComponents( { livelink } )
		
		if ( IsFeature( response, 'data' ) )
			if ( ! IsFeature( response.data, 'guiComponents') )
				response.data.guiComponents = guiComponents
			else
				guiComponents = response.data.guiComponents
			end
			
			if ( ! IsFeature( response.data, 'pageManager' ) )
				response.data.pageManager = pageManager
			end
		end
		return guiComponents
	end
	
	function void _DestroyPageManager( Object pageManager )
		
		if ( IsDefined( pageManager ) )
			
			if ( OS.IsObject( pageManager ) && OS.IsTemp( pageManager ) )
				
				OS.Delete( pageManager )
			end
		end
	end
end