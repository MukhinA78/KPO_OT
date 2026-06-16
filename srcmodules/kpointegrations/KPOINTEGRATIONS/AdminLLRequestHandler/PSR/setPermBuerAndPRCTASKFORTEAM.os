package KPOINTEGRATIONS::AdminLLRequestHandler::PSR

public object setPermBuerAndPRCTASKFORTEAM inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	
	override	String	fHTMLFile = 'PSR/PermBuerAndPRCTASKFORTEAM/index.html'
	public		Dynamic	fCategoriesList
	public		Dynamic	fExistsClassifications
	public		Dynamic	fSettings
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		
		.fCategoriesList = $PAWDNOTIFICATIONS.Utils.GetCategoriesList( prgCtx )
		Dynamic		res = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'setPermBuerAndPRCTASKFORTEAM' )
		if( IsNotError( res ) )
			.fSettings = Str.StringToValue( res )
		end
		
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		
		return undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWD_PATCHES.setPermBuerAndPRCTASKFORTEAMDescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWD_PATCHES.setPermBuerAndPRCTASKFORTEAMDescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
