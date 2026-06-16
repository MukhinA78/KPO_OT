package KPOINTEGRATIONS::LLRequestHandlers::EDS

public Object SignDocument inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "eds/index.html"
				String 	fBase64Data
				Integer fParentID
				Integer fOrigNodeID
				String 	fNodeName
				Integer fSignNodeID
				String	fWarning
	override	Dynamic	fPrototype = {\
					{ "nodeID", IntegerType, "Node ID", TRUE, Undefined}
				}
					
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= $sscommon.Utils.getAdminPrgCtx()//.PrgSession()
		Dynamic res
		dapinode node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, request.nodeID )
		if( isError( node ) )
			.fError = Str.Format("Can't get node ID = %1 : %2", request.nodeID, Str.String(node))
			return Undefined
		end
		.fParentID =  node.pParentID
		.fOrigNodeID = node.pID
		.fNodeName = node.pName
		
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		
		if IsUndefined( settings ) or IsError( settings )
			.fError = "Settings for EDS not set "  + Str.String( settings )
			return Undefined
		end
		
		dapinode rootSigNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, settings.rootfolder_ID )
		
		if IsError(rootSigNode)
			.fError = "Can`t get root signatures folder"
			return undefined
		end
		assoc pNodeRes = $KPOINTEGRATIONS.SignUtils.getParent( prgCtx, rootSigNode, node )
		
		if( !pNodeRes.ok )
			return pNodeRes
		end
		
		dapinode parentNode = pNodeRes.node
		dapinode sigNode = $KPOINTEGRATIONS.SignUtils.getSigNode( prgCtx, parentNode, .fOrigNodeID,  node.pVersionNum)
		
		// check new file or incorrect between last version of document and signatures
		String query = "SELECT dt.Name FROM RM_DocXRef x " + \
					" inner join DTreeCore dt on dt.DataID = x.XDataID" + \
					" where x.DocXRefTyp = 'SIGN_ORIGINAL' and x.DataID = " + Str.String(request.nodeID) + 
					" order by dt.Name desc"
	
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false) 
		if !res.ok
			.fError = Str.Format("Can't get xReference for node: %1", request.nodeID)
			return undefined	
		end
		
		List signNodes = RecArray.ColumnToList(res.Data, "Name")
		
		if!( isUndefined( sigNode) || isError( sigNode ) )
			if length(signNodes) == 0
				.fError = Str.Format("Signature node found, but xReference not created: %1", request.nodeID)
				return undefined
			end
			
			// get signature node data
			assoc versNodeData = $KPOINTEGRATIONS.Utils.getNodeBytes( sigNode )
			if( !versNodeData.ok )
				return versNodeData
			end
			.fBase64Data = Bytes.ToBase64( versNodeData.data.bytes )
			.fSignNodeID = sigNode.pID
			
			if Str.String(node.pVersionNum) <> Str.Elements(signNodes[1], "_")[1] // last version of document was deleted
				Assoc	options = Assoc{"type" : "Messages",
								"style" : "warning",
								"values" : { "The document has one or more signatures, but they were created for a different version of the document. " } }
		 
				.fWarning = .HTMLControl( options )
			end
			
		else
			// get original node data
			assoc bytesData = $KPOINTEGRATIONS.Utils.getNodeBytes( node )
			if( bytesData.ok )	
				.fBase64Data = Bytes.ToBase64( bytesData.data.bytes )
			end
			
			if length(signNodes) == 0
				// ok, document have not any signatures
				// do nothing
			else
				Assoc	options = Assoc{"type" : "Messages",
								"style" : "warning",
								"values" : { "The document has one or more signatures, but they were created for a different version of the document. ",
								"If you sign the document now, you will start a new chain of signing." } }
		 
				.fWarning = .HTMLControl( options )
			end
			
		end
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .ModStylesPrefix() + 'img/sign.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1("Signing the document")
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString("Signing the document")
		pageManager.SetContentComponents( { livelink } )
	end
end
