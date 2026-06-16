package KPOPOSTPREAWARD::AdminLLRequestHandler::Settings

public object settings inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
	override	String		fHTMLFile = 'Settings/index.html'
	override	String		fError = ''
	public		String		fRequireSettings
	public		Dynamic		fExistsCategories
	public		Dynamic		fCommonSettings
	public		Dynamic		fNegativeSettings
	public		Dynamic		fExistsClassifications
	public		Dynamic		fScoreTypes
	public		Dynamic		fExistsWFMaps
	public		Dynamic		fSAPSettings
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		object	prgCtx = request.prgCtx
		dynamic requireSettings = $KPOPostPreAward.Utils.getRequiredSettings( prgCtx )
		if( !requireSettings.ok )
			.fError = requireSettings.errMsg
			return undefined
		end
		dynamic negativeSettings = $KPOPostPreAward.Utils.getNegativeSettings( prgCtx )
		if( !negativeSettings.ok )
			.fError = negativeSettings.errMsg
			return undefined
		end
		
		.fExistsWFMaps = $kpowfextention.WFUtils.getAllWFMaps( prgCtx )
		.fRequireSettings = requireSettings.data
		.fNegativeSettings = negativeSettings.data
		
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		Dynamic		commonSettings	=	$KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		.fCommonSettings = ( commonSettings ) ? commonSettings : Assoc.CreateAssoc()
		Dynamic		scoreTypes	=	$KPOPostPreAward.Utils.getScoresMap( prgCtx ).data
		.fScoreTypes = ( scoreTypes ) ? scoreTypes : Assoc.CreateAssoc()
		Dynamic		SAPSettings	=	$KPOPostPreAward.Utils.getSAPSettings( prgCtx )
		.fSAPSettings = ( SAPSettings )?SAPSettings:Assoc.CreateAssoc()
		return undefined
	end
	override function SubclassExecuteComponents() 
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "Settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'kpopostpreaward' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Settings" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
