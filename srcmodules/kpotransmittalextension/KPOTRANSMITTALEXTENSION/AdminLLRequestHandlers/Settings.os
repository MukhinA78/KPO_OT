package KPOTRANSMITTALEXTENSION::AdminLLRequestHandlers

public object Settings inherits KPOTRANSMITTALEXTENSION::AdminLLRequestHandler
	
	override	Boolean		fEnabled = true
	override	String		fHTMLFile = 'Settings\index.html'
	public		Dynamic		fSettings
	public		Dynamic		fSettingsMRR
	public		Dynamic		fInvPermMapSettings
	public		Dynamic		fExistsCategories
	public		Dynamic		fExistsDictionaries
	public		Dynamic		fExistsInvoiceTypes
	public		Dynamic		fExistsClassifications
	public 		Dynamic 	fExistsEmailTemplates
	public		Dynamic		fAllInvoiceStatuses
	public		Dynamic		fAllAstInvoiceStatuses
	public		Dynamic		fLogicalParents
	public		Dynamic		fSAPSystemList
	public		Dynamic		fSAPSettings
	public		Dynamic		fAstanaInvoicesSettings
	public		Dynamic		fFCApprovalSettings
	public		Dynamic		fExistsWFMaps
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		.fSettings = ( settings )?settings:Assoc.CreateAssoc()
		
	
		dynamic	invPermMapSettings = $KPOFIN.Utils.getInvPermMapSettings( prgCtx )
		.fInvPermMapSettings = ( invPermMapSettings )? invPermMapSettings :Assoc.CreateAssoc()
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
	
		.fExistsEmailTemplates = .getExistEmailsTemplates()
		
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "EDPM settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOTRANSMITTALEXTENSION' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "EDPM settings" )//[KPOHR.PersonnelRegisterTitle]
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
		
	end
	
	function recarray getExistEmailsTemplates()
		RecArray retVal = RecArray.Create({"Name", "Path"})
		
		String folder = .Module( 'KPOTRANSMITTALEXTENSION' ).HTMLPrefix() + "emailTemplates"
		If !File.IsDir(folder)
			return retVal
		end
		List fileList = File.FileList(folder)
		String filePath
		for filePath in fileList
			RecArray.AddRecord(retVal, {File.GetName(filePath),filePath})
		end
		
		return retVal
	end
end
