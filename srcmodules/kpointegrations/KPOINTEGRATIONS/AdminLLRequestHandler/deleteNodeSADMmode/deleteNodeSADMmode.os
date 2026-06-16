package KPOINTEGRATIONS::AdminLLRequestHandler::deleteNodeSADMmode

public object deleteNodeSADMmode inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'DeleteNodedeInAdminMode\index.html'
	override	List	fPrototype = { \
							{ 'objID', IntegerType, 'objID', false }
						}
	integer		fObjID
	string		fNodeName
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		if ( !IsDefined( prgCtx ) || !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			.fError = "You have not permission for this content. Please request to administrator CS."
			return undefined
		end
		
		Dynamic node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.objId, FALSE )
		if ( !IsError( node ) )
			.fNodeName = node.pName
		else
			node = DAPI.GetRecycledNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.objID )
			if ( IsError( node ) )
				.fError = str.format("Node ID = %1 is't exist.", r.objID )
			else
				.fNodeName = node.pName
			end
		end
		
		.fObjID = r.objID
		return undefined
	end
	
	override function SubclassExecuteComponents()		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "Delete node in administrator mode" );
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )		
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )				
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Delete node in administrator mode" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
