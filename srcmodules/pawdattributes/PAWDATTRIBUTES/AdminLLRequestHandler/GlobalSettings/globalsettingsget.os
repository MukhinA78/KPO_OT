package PAWDATTRIBUTES::AdminLLRequestHandler::GlobalSettings

public object globalsettingsget inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
				Dynamic	settings
				Dynamic fExistsClassifications
	override	Dynamic	fHTMLFile = 'globalsettings\globalsettings.html'
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )//$Classification.ClassificationUtils.GetClassificationNodes( prgCtx )
		Dynamic		settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		Assoc		defaultData = Assoc{	'classMain':undefined,
											'classCOC':undefined,
											'classPOC':undefined,
											'classCON':undefined }
		if IsNotError( settings )
			.settings = settings
		else
			.settings = defaultData
		end
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWDATTRIBUTES_HTML_LABEL.globalsettingsdescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDATTRIBUTES_HTML_LABEL.globalsettingsdescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
