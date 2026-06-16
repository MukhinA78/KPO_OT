package KPOCORRESPONDENCE::LLRequestHandlers

public object addAttachment inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE LLRequestHandler'#

	override	Dynamic	fHTMLFile = "addAttachment.html"
				String fOriginalName = ""
	override	List fPrototype =\
		{\
			{ "origId", IntegerType, "Original ID", FALSE },\
			{ "type", StringType, "Type", FALSE },\
			{ "nextUrl", StringType, "NextUrl", TRUE, "/OTCS/cs.exe?func=llworkspace" }\
		}
	/*
	* This is the method subclasses implement to provide their functionality.
	*
	* @param {Dynamic} ctxIn
	* @param {Dynamic} ctxOut
	* @param {Record} request
	*
	* @return {Dynamic} Undefined
	*/
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		Integer origID
		DAPINODE originalNode
		
		
		origID = .fArgs.origID
		originalNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, origID )
		
		if IsError( originalNode ) || !IsDefined( originalNode )
				.fError = "Cannot get DAPINODE, nodeID = " + Str.String(origID)
				return Undefined
		end
		
		.fOriginalName = originalNode.pNAME
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .Img( 'icon_add-create.gif' ) )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( [WebDoc_HTMLLabel.Add_])
		title.SetTitle2( Str.Format([KPOCORRESPONDENCE.TypeForName], .fArgs.Type, .fOriginalName))
		
		.fGUIComponents.Search.SetIsEnabled( false )
		.fGUIComponents.Menu.SetIsEnabled( false )
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( [WebDoc_HTMLLabel.Add_] + .fArgs.Type)
		pageManager.SetContentComponents( { livelink } )
	end
end