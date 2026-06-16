package WAREHOUSEDOCS::AdminLLRequestHandler::Settings

public object settings inherits WAREHOUSEDOCS::AdminLLRequestHandler::AdminLLRequestHandler
	
	override	Boolean		fEnabled = true
	override	String		fHTMLFile = 'Settings\index.html'
	public		Dynamic		fSettingsMRR
	public		Dynamic		fExistsCategories
	public		Dynamic		fExistsDictionaries
	public		Dynamic		fExistsClassifications
	public 		Dynamic 	fExistsEmailTemplates
	public		Dynamic		fExistsWFMaps
	public		Dynamic		fConstantsSettings
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		
		.fExistsWFMaps = $kpowfextention.WFUtils.getAllWFMaps( prgCtx )
		
		.fConstantsSettings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings' )
		Dynamic		settingsMRR	=	$WAREHOUSEDOCS.SettingsUtils.getMRRSettings( prgCtx )
		.fSettingsMRR = ( settingsMRR )?settingsMRR:Assoc.CreateAssoc()
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		String		actualLocale = "_en_US"
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale( prgCtx )
		Dynamic		allDictionaries = $KPODICTIONARIES.Utils.GetDictionarys( prgCtx )
		if( allDictionaries.ok )
			RecArray.InsertRecordAt(allDictionaries.value, {undefined, "...", undefined, undefined, "..."},1)
		end
		.fExistsDictionaries =  ( allDictionaries.ok ) ? allDictionaries.value : RecArray.Create({})
		if( allDictionaries.ok )
			RecArray.RenameField( .fExistsDictionaries, "DisplayName_" + actualLocale, "Name" ) 
		end
		
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "WarehouseDocs  settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true ) 
		guiComponents.livelink.SetContentHTMLFile( .Module( 'WAREHOUSEDOCS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "WarehauseDocs settings" )//[KPOHR.PersonnelRegisterTitle]
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
	
end