package PMEDOCATTACHMENTS::LLRequestHandler::Request

public object restoreAttachments inherits PMEDOCATTACHMENTS::LLRequestHandler::LLRequestHandler
	
	override	String	fHTMLFile = 'restoreAttachments.html'
	override	List	fPrototype = { { 'objID', IntegerType, 0, FALSE, 0 } }
	public		Dynamic	fContainerID
	public		String	fNextUrl
	public		String	fRestoredNodeName = ""
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	=	$sscommon.Utils.GetAdminPrgCtx()
		.fContainerID = r.objID;
		Dynamic	node = DAPI.GetNodeByID( prgCtx.DapiSess(), r.objID )
		if( IsNotError( node )  )
			.fRestoredNodeName = $PMEDOCATTACHMENTS.Utils.getNodeName( prgCtx, r.objID )
		end
		.fNextUrl = ( r.nexturl ) ? r.nexturl : "cs.exe?func=ll&objId=" + str.string( node.pParentID ) + "&objAction=browse&viewType=1"
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PMEDOCATTACHMENTS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PME_ATTACHMENTS_HTML_LABEL.RestoreAttachmentsXLATEMsg] )
	end
end
