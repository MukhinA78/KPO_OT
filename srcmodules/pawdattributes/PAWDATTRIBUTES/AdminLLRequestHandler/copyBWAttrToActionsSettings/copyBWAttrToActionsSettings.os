package PAWDATTRIBUTES::AdminLLRequestHandler::copyBWAttrToActionsSettings

public object copyBWAttrToActionsSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	
	override	String	fHTMLFile = 'copyBWAttrToActionsSettings/copyBWAttrToActionsSettings.html'
	public		Dynamic		fExistsCategories
	public		Dynamic		fSettings
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		
		Dynamic		settings =	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'copyBWAttrToActionsSettings' )
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		.fSettings = ( settings && IsNotError( settings ) ) ? settings : undefined
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWDATTRIBUTES_HTML_LABEL.copyBWAttrToActionsSettingsDescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDATTRIBUTES_HTML_LABEL.copyBWAttrToActionsSettingsDescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end