package KPOINTEGRATIONS::LLRequestHandlers::Unilink

public object Unilink inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#

	override	Boolean	fEnabled = True
	override	String	fFuncPrefix = 'pmeuni'
	override	Dynamic	fHTMLFile = 'Unilink\index.html'
	public		Boolean	fIsEditAttr = false; 
	public		Dynamic	fdata
	public		Integer	fLastVersion	=	1
	public		Integer	fLastMinorVer = 0
	public		Integer	fLastMajorVer = 1
	public		Integer	fLastIsMajorMinor = 0
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx	= .PrgSession()
		DAPISESSION	dSession = prgCtx.Dsession().fSession
		
		Assoc data
		List VersionList = {}, VersionList1 = {}
		Dynamic versions, item, llnode, isMajorMinorNode
		
		if !IsDefined( request.objId ) || IsError ( Str.StringToInteger(request.objId) )
			.fError = [PMEUNILINK_LABELS.UndefinedObjIDError]
		else
			Integer nodeid =  Str.StringToInteger(request.objId)
			DAPINode	node = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, nodeid )
			if ( IsUndefined( node ) || IsError( node ) )
				.fError = Str.Format([PMEUNILINK_LABELS.UnableToGetNodeIDError], nodeid)
			else			
				.fIsEditAttr = $LLIApi.NodeUtil.CheckPermissions( node,{ $PEditAtts } )
				llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSUBTYPE )
				isMajorMinorNode = llnode.IsMajorMinorNode( prgCtx, node )
				versions = DAPI.ListVersions( node )
				
				if IsNotError( versions )
					VersionList = { @VersionList, Assoc{ "VersionID":-1, "VersionMajor":-1, "VersionMinor":-1, "IsMajorMinor":-1, "Name":[PMEUNILINK_LABELS.Unpublished]} }				
					for item in versions
						if( item.pNumber > .fLastVersion )
							.fLastVersion = item.pNumber
							.fLastMinorVer = item.pVERMINOR
							.fLastMajorVer = item.pVERMAJOR
							.fLastIsMajorMinor = isMajorMinorNode
						end
						Assoc verInfo = Assoc.CreateAssoc()
						verInfo.VersionID = item.pNumber
						verInfo.VersionMajor = item.pVERMAJOR
						verInfo.VersionMinor = item.pVERMINOR
						verInfo.IsMajorMinor = isMajorMinorNode
						if( isMajorMinorNode )
							verInfo.Name = Str.Format("%1 (Ver. %2.%3)", item.pFileName, item.pVERMAJOR, item.pVERMINOR )
						else
							verInfo.Name = Str.Format("%1 (Ver. %2)", item.pFileName, item.pNumber)
						end
						VersionList = { @VersionList, verInfo }
						VersionList1 = { @VersionList1, verInfo }
					end
				else
					.fError = Str.Format([PMEUNILINK_LABELS.UnableToGetNodeIDError], nodeid)
				end
			end
			
			data.curVersionID = $KPOINTEGRATIONS.Unilink.GetPublishVersionID( prgCtx, nodeid )	
			data.nodeid =  nodeid
			data.minorVer =  node.pMINOR
			data.majorVer =  node.pMAJOR
			data.UnilinkRef = Str.Format("https://unilink.kio.kz/open/%1", nodeid)
		end
		
		data.VersionList = VersionList
		data.VersionList1 = VersionList1
		data.nextUrl = request.nextURL
		
		.fdata = data
		return Undefined
	end	
	
	// Function: SubclassExecuteComponents
	// Purpose:  SubclassExecuteComponents.
	// Parameters:  
	// Remark: 
	//
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		//String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix();
		
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PMEUNILINK_LABELS.ULinkTitle] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile ) 
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PMEUNILINK_LABELS.ULinkTitle] )
		
	end
end
