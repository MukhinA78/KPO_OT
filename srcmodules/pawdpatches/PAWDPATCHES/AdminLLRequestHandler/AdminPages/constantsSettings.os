package PAWDPATCHES::AdminLLRequestHandler::AdminPages

public object constantsSettings inherits PAWDPATCHES::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'AdminPages/constantsSettings.html'
	public		Assoc	fSettings
	public		List	fClassifications
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		existsClassifications = $SSCommon.Utils.getClassificationsList( prgCtx )
		
		.fSettings = $PAWDPatches.Utils.getSettings( prgCtx )
		.fClassifications = ( existsClassifications.ok )?existsClassifications.value:{}
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWD_PATCHES.constantsSettingsDescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDPATCHES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWD_PATCHES.constantsSettingsDescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
