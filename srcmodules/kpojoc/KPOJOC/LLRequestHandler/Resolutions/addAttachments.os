package KPOJOC::LLRequestHandler::Resolutions

public object addAttachments inherits KPOJOC::LLRequestHandler::KPOJOCLLRequestHandler
	override	Dynamic	fHTMLFile = "Resolutions\addAttachment.html"
	override 	List fPrototype =\
				{\
					{ "objId", IntegerType, "Obj ID", false },\
					{ "type", StringType, "Type", false },\
					{ "nextUrl", StringType, "NextUrl", true, "/OTCS/cs.exe?func=llworkspace" }\
				}
	String fNodeName = ""
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		Integer nodeID
		DAPINODE node
		
		
		nodeID = .fArgs.objId
		node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, nodeID)
		
				
		if IsError( node ) || !IsDefined( node )  					
			.fError = "Cannot get DAPINODE, nodeID = " + Str.String(nodeID)
			return Undefined
  		end 
		
		.fNodeName = node.pNAME
		
		return Undefined
	end
		
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
	
	
		title.SetPictogram( .Img( 'icon_add-create.gif' ) )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( [WebDoc_HTMLLabel.Add_])
		title.SetTitle2( Str.Format([KPOJOC.TypeForName], .fArgs.Type, .fNodeName))
		
		.fGUIComponents.Search.SetIsEnabled( false )
		.fGUIComponents.Menu.SetIsEnabled( false )
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( [WebDoc_HTMLLabel.Add_] + .fArgs.Type)
		pageManager.SetContentComponents( { livelink } )
	end
end
