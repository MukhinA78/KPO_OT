package KPOJOC::LLRequestHandler::UsersProxy

public object ProxyConfigurator inherits KPOJOC::LLRequestHandler::KPOJOCLLRequestHandler
	override	Dynamic	fHTMLFile = "UsersProxy\index.html"
	list	fSettings
	public		Dynamic fExistsWFMaps
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		.fSettings = {}
		object		prgCtx	 = .PrgSession()
		.fExistsWFMaps = $kpowfextention.WFUtils.getAllWFMaps( prgCtx )
		return Undefined
	end
		
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		//String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "Configurator for proxy users" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )	
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )		
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOJOC' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Configurator for proxy users" )
		//guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html";
	end
end
