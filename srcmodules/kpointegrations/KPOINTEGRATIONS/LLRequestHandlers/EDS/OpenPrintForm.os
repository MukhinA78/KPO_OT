package KPOINTEGRATIONS::LLRequestHandlers::EDS

public Object OpenPrintForm inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List	fPrototype = { \
		{ 'nodeid', IntegerType, 'nodeid', false }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		String		url = .Url()
		
		dynamic	edsSettings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		
		if IsUnDefined( edsSettings ) || isError( edsSettings )
			.fError = "Can't get EDS settings."
			return undefined
		end
		
		assoc res = $KPOINTEGRATIONS.SignUtils.getPrintForm( prgCtx, r.nodeID )
		if( !res.ok )
			.fError = res.errMsg
			return undefined
		end
		
		Object admPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
		string formFilePath = res.data.body
		integer parentID = edsSettings.printFormsFolder_ID
		dynamic parentNode = DAPI.GetNodeByID( admPrgCtx.DapiSess(), DAPI.BY_DATAID, parentID )
		string newNodeName = Str.Format( "%1", admPrgCtx.fDbConnect.GenerateGUID() )
		
		if( isError( parentNode ) )
			.fError = Error.ErrorToString( parentNode )
			return Undefined
		end
		
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		Object WebNode = $WebNode.WebNodes.GetItem( 144 )
		Object llnode = WebNode.LLNode()
		
		res = llnode.NodeAlloc( parentNode, newNodeName, allocInfo, undefined )
		
		if ( !res.ok )
			.fError = "Allocation node error."
			return Undefined
		end
		
		dynamic newNode = res.node,
				inheritNode = res.inheritNode
		assoc	createInfo
				
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if ( !res.ok )
			.fError = str.format( "Node creation error: %1", res.errMsg )
			return Undefined
		end
		
		//Add version
		Assoc versionInfo  = Assoc.CreateAssoc()
		versionInfo.filename = newNodeName
		versionInfo.mimeType = "application/pdf"
		versionInfo.VersionFile = formFilePath
		versionInfo.platform = DAPI.PLATFORM_WINDOWS
		
		res = llNode.NodeAddVersion( newNode, versionInfo )
		if (!res.ok)
			DAPI.DeleteNode(newNode) 
			.fError = str.format( "Can not CreateVersion : %1", Str.String( res.errMsg ) )
			return Undefined
		end
		
		// add permissions for current user		
		Assoc		addEntry

		addEntry = Assoc.CreateAssoc()
					
		addEntry.Type = $LLIApi.UpdateRightAdd		//	Add ACL.
		addEntry.PermType = DAPI.PERMTYPE_USER
		addEntry.RightID = prgCtx.fUserID
		addEntry.Permissions = $PSeeContents
		
		res = llnode.NodeRightsUpdate( newNode, { addEntry } )
		if (!res.ok)
			DAPI.DeleteNode(newNode) 
			.fError = str.format( "Can not add perissions : %1", Str.String( res.errMsg ) )
			return Undefined
		end
				
		//res = llnode.NodeRightAdd(node, rightIDs[1], $PRemoveNode)
		echo(res)
		
		File fr = File.Open( formFilePath, File.ReadBinMode )
		File.Close( fr )
		File.Delete( fr )
		
		.fLocation = str.format( "%1?func=Edit.Edit&nodeid=%2&ReadOnly=True&uiType=1", url, newNode.pID )
		return Undefined
	end
end
