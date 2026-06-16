package KPOJOC::LLRequestHandler::Resolutions

public object sendToAllParticipantsOfWF inherits KPOJOC::LLRequestHandler::KPOJOCLLRequestHandler
	
	override	Dynamic	fHTMLFile = "Resolutions\sendToAll.html"
	override	List fPrototype =\
		{\
			{ "objID", IntegerType, "Original ID", FALSE }, \
			{ "WF", StringType, "WF type", FALSE } \
		}
	
	integer fNodeID = 0
	String fNodeName = ""
	String fWF = ""
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		Integer nodeID
		DAPINODE node
		
		
		.fNodeID = .fArgs.objId
		.fWF = .fArgs.WF
		node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, .fNodeID)
				
		if IsError( node ) || !IsDefined( node )
			.fError = "Cannot get DAPINODE, nodeID = " + Str.String(nodeID)
			return Undefined
  		end 
		
		.fNodeName = node.pNAME
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		guiComponents.title.SetPictogram( .Img( 'db_ad_members.gif' ) )
		guiComponents.title.SetPictogramAlt( "Send to all participants of WF" )
		guiComponents.title.SetTitle1( "Send to all participants of WF" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true ) 
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOJOC' ).HTMLPrefix(), "Resolutions\sendToAll.html" )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Send to all participants of WF" )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		
	end
end
