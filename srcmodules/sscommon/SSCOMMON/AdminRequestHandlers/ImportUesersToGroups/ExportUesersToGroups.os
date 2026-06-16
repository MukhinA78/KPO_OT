package SSCOMMON::AdminRequestHandlers::ImportUesersToGroups

public object ExportUesersToGroups inherits SSCOMMON::SSCommonAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'ExportUesersToGroups/index.html'
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		//Object		prgCtx	 = .PrgSession()
		
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "Import users to groups" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'SSCOMMON' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Import users to groups" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
