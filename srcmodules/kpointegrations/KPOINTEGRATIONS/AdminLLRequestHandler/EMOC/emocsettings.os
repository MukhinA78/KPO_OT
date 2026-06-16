package KPOINTEGRATIONS::AdminLLRequestHandler::EMOC

public object emocsettings inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'emoc/emocsettings.html'
	public		Dynamic		fSettings
	public		Dynamic		fExistsCategories
	public		Dynamic		fExistsClassifications
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EmocSynchronizationAgentSettings' )
		.fSettings = ( settings )?settings:Assoc.CreateAssoc()
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPOINTEGRATIONS_HTML_LABEL.EmocSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOINTEGRATIONS_HTML_LABEL.EmocSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
