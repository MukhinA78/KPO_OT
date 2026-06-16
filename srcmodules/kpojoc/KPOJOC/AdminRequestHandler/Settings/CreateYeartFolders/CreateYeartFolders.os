package KPOJOC::AdminRequestHandler::Settings::CreateYeartFolders

public object CreateYeartFolders inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	override	String	fHTMLFile = 'settings\createyears\index.html'
	public		Dynamic	fSettings
	public		Dynamic	fExistsClassifications
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 	=	.PrgSession();
		assoc settings	=	$KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx )
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		.fSettings = settings;
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPOJOC.CreateYeartFoldersSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOJOC' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOJOC.CreateYeartFoldersSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
