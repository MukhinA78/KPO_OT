package KPOINTEGRATIONS::AdminLLRequestHandler::Anaplan

public object AnaplanSetup inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'Anaplan/settings.html'
	public		Dynamic		fSettings
	public		Dynamic		fExistsCategories
	public		Dynamic		fExistsClassifications
	public		Dynamic		fExistsDepartments
	public 		Dynamic     fExistsDictionaries
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		Dynamic		settings	=	$KPOINTEGRATIONS.AnaplanUtils.getSettings( prgCtx )
		.fSettings = ( settings )?settings:Assoc.CreateAssoc()
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		assoc dData = $KPOINTEGRATIONS.AnaplanUtils.getDepartments( prgCtx )
		.fExistsDepartments = ( dData.ok ) ? dData.data : {}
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
		guiComponents.title.SetTitle1( [KPOINTEGRATIONS.AnaplanSetup] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOINTEGRATIONS.AnaplanSetup] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
