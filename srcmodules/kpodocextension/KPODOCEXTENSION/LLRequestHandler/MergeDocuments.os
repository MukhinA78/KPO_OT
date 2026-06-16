package KPODOCEXTENSION::LLRequestHandler

public object MergeDocuments inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override boolean fEnabled = true
	override dynamic fHTMLFile = "MergeDocuments.html"
	override dynamic fPrototype = {
		{'masterID', IntegerType, 'masterID', true}, 
		{'coverID', IntegerType, 'coverID', true}, 
		{'errMsg', StringType, 'errMsg', true}
	}

	assoc fPageData
	override function dynamic Execute(dynamic ctxIn, dynamic ctxOut, record request)
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
	
		object prgCtx = this.fArgs.prgCtx
			
		DAPINODE masterNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, this.fArgs.masterID )
		DAPINODE coverNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, this.fArgs.coverID )
		
		title.SetPictogram( .Img( 'icon_add-create.gif' ) )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( "Merge : " )
		
		title.SetTitle2( Str.Format("%1 and %2", masterNode.pName, coverNode.pName ) )
		
		.fGUIComponents.Search.SetIsEnabled( false )
		.fGUIComponents.Menu.SetIsEnabled( false )
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( Str.Format("Merge %1 and %2", masterNode.pName, coverNode.pName ) )
		pageManager.SetContentComponents( { livelink } )
	end
end
