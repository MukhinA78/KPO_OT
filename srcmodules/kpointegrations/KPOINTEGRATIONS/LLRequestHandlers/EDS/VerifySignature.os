package KPOINTEGRATIONS::LLRequestHandlers::EDS

public Object VerifySignature inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "eds/verify.html"
				String 	fNodeName
				Dynamic fData
	override	Dynamic	fPrototype = {\
		{ "nodeID", IntegerType, "Node ID", TRUE, Undefined}
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= $sscommon.Utils.getAdminPrgCtx()
		
		dapinode node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, request.nodeID )
		if( isError( node ) )
			.fError = Str.Format("Can't get node ID = %1 : %2", request.nodeID, Str.String(node))
			return Undefined
		end
		
		.fNodeName = node.pName
		
		String query = "SELECT dt.DataID, dt.Name FROM RM_DocXRef x " + \
						" inner join DTreeCore dt on dt.DataID = x.XDataID " + \
						" where x.DocXRefTyp = 'SIGN_ORIGINAL' and x.DataID = " + Str.String(request.nodeID) + \
						" and dt.Deleted = 0 order by dt.Name desc"
		
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false) 
		if !res.ok
			.fError = Str.Format("Can't get xReference for node %1", request.nodeID)
			return Undefined
		end
		
		.fData = res.data
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .ModStylesPrefix() + 'img/verify.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1("Verify signature for document")
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString("Verify signature for document")
		pageManager.SetContentComponents( { livelink } )
	end
end
