package CATEGORYEDITOR::AdminRequestHandlers::Settings

public Object settings inherits CATEGORYEDITOR::AdminRequestHandlers::AdminRequestHandler
	
	override	String		fHTMLFile = 'CategoryEditor\Settings\index.html'
	public		Dynamic		fExistsCategories
	public		Dynamic		fExistsDictionaries
	public		Dynamic		fExistsClassifications
	public		Dynamic		fExistsWFMaps
	public		Boolean		fIsAdmin
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		
		.fIsAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		.fExistsWFMaps = $kpowfextention.WFUtils.getAllWFMaps( prgCtx )
		
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		
		String actualLocale = $KPODICTIONARIES.Utils.GetUserLocale( prgCtx )
		Dynamic		allDictionaries = $KPODICTIONARIES.Utils.GetDictionarys( prgCtx )
		if( allDictionaries.ok )
			RecArray.InsertRecordAt( allDictionaries.value, { undefined, "...", undefined, undefined, "..." }, 1 )
		end
		.fExistsDictionaries =  ( allDictionaries.ok ) ? allDictionaries.value : RecArray.Create( {} )
		if( allDictionaries.ok )
			RecArray.RenameField( .fExistsDictionaries, "DisplayName_" + actualLocale, "Name" ) 
		end
		
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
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
		guiComponents.title.SetTitle1( "Category Editor Settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPODOCEXTENSION' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Category Editor Settings" )//[KPOHR.PersonnelRegisterTitle]
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
