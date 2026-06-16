package KPOFIN::LLRequestHandlers::MergeDocuments

public object mergeDocuments inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fHTMLFile = "mergeDocuments.html"
	override	Dynamic	fPrototype = {\
					{ 'nodeID', IntegerType, 'nodeID', false, Undefined }, \
					{ 'nodeID_list',IntegerType,'List of node IDs',false,{},true}}
	public		Dynamic fItems
	public 		String 	fNewName
	public 		Integer fParentID
	
	/*
	 * This is the method subclasses implement to provide their functionality.
	 * 
	 * @param {Dynamic} ctxIn
	 * @param {Dynamic} ctxOut
	 * @param {Record} request
	 * 
	 * @return {Dynamic} Undefined
	 */
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )

		Object		prgCtx = .PrgSession()
		Integer		nodeID
		DAPINODE	node
		Object		wNode
		Record		nodeRec
		String		subtypeImage
		Boolean processable = true
		
		.fItems = RecArray.Create({"subtypeImage", "node", "processable", "ordering"})
		for nodeID in request.nodeID_list
			processable = true
			node = DAPI.GetNodeById( prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID )
			
			if ( IsNotError( node ) )
				
				wNode = $WebNode.WebNodes.GetItem( node.pSubType )
				nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( node )
				subtypeImage = wNode.BrowseIMG( PrgCtx, nodeRec, TRUE )
				
				DAPIVERSION	version = DAPI.GetVersion( node, node.pVersionNum  )
				if IsError(version)
					processable = false
				end
				if version.pMIMETYPE != 'application/pdf'
					processable = false
				end
				
				RecArray.AddRecord(.fItems, {subtypeImage, nodeRec, processable, nodeRec.Ordering})
			else
				.fError = Str.String(node) + " ID = " + Str.String(nodeID) 
			end

		end
		
		if length(.fItems) > 1
			.fItems = RecArray.Sort(.fItems, "ordering")
			.fNewName = .fItems[1].node.Name
			.fParentID = .fItems[1].node.ParentID
		end
		
		return Undefined

	end


	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		string		titleStr =[KPOFIN.MergeDocuments]
		title.SetPictogram( .ModStylesPrefix() + 'img\merge32.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( titleStr )
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( titleStr )
		pageManager.SetContentComponents( { livelink } )
	end

end
