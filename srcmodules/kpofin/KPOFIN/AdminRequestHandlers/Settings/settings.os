package KPOFIN::AdminRequestHandlers::Settings

public object settings inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	
	override	Boolean		fEnabled = true
	override	String		fHTMLFile = 'Settings\index.html'
	public		Dynamic		fSettings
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
	public		Dynamic		fFCOrigDocTrackSettings
	public		Dynamic		fFinMNSettings
	public 		Dynamic 	fBTPIntegrationSettings
	public 		Dynamic		fUploadExternalInvoicesForUserSettings
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		
		.fExistsWFMaps = $kpowfextention.WFUtils.getAllWFMaps( prgCtx )
		
		dynamic		FCApprovalSettings	=	$KPOFIN.Utils.getFCApprovalSettings( prgCtx )
		.fFCApprovalSettings = ( FCApprovalSettings ) ? FCApprovalSettings : Assoc.CreateAssoc()
		
		dynamic		FCOrigDocTrackSettings	=	$KPOFIN.Utils.getFCOrigDocTrackSettings( prgCtx )
		.fFCOrigDocTrackSettings = ( FCOrigDocTrackSettings ) ? FCOrigDocTrackSettings : Assoc.CreateAssoc()
		
		dynamic		astanaInvoicesSettings	=	$KPOFIN.Utils.getAstanaInvoicesSettings( prgCtx )
		.fAstanaInvoicesSettings = ( astanaInvoicesSettings ) ? astanaInvoicesSettings : Assoc.CreateAssoc()
		
		dynamic		settings	=	$KPOFIN.Utils.getSettings( prgCtx )
		.fSettings = ( settings )?settings:Assoc.CreateAssoc()
		
		dynamic		SAPSettings	=	$KPOFIN.Utils.getSAPSettings( prgCtx )
		.fSAPSettings = ( SAPSettings )?SAPSettings:Assoc.CreateAssoc()
		
		dynamic		BTPIntegrationSettings	=	$KPOFIN.Utils.getBTPIntegrationSettings( prgCtx )
		.fBTPIntegrationSettings = ( BTPIntegrationSettings )? BTPIntegrationSettings : Assoc.CreateAssoc()
		
		dynamic		UploadExternalInvoicesForUserSettings	=	$KPOFIN.Utils.getUploadExternalInvoicesForUserSettings( prgCtx )
		.fUploadExternalInvoicesForUserSettings = ( UploadExternalInvoicesForUserSettings )? UploadExternalInvoicesForUserSettings : Assoc.CreateAssoc()
		
		dynamic	invPermMapSettings = $KPOFIN.Utils.getInvPermMapSettings( prgCtx )
		.fInvPermMapSettings = ( invPermMapSettings )? invPermMapSettings :Assoc.CreateAssoc()
		dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		String		actualLocale = "_en_US"
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale( prgCtx )
		dynamic		allDictionaries = $KPODICTIONARIES.Utils.GetDictionarys( prgCtx )
		if( allDictionaries.ok )
			RecArray.InsertRecordAt(allDictionaries.value, {undefined, "...", undefined, undefined, "..."},1)
		end
		.fExistsDictionaries =  ( allDictionaries.ok ) ? allDictionaries.value : RecArray.Create({})
		if( allDictionaries.ok )
			RecArray.RenameField( .fExistsDictionaries, "DisplayName_" + actualLocale, "Name" ) 
		end
		.fExistsInvoiceTypes = $KPOFIN.Utils.getInvoiceTypes( prgCtx )
		.fExistsInvoiceTypes =  ( .fExistsInvoiceTypes.ok ) ? .fExistsInvoiceTypes.data : RecArray.Create({})
		
		.fAllInvoiceStatuses = $KPOFIN.Utils.getAllInvoiceStatuses( prgCtx )
		.fAllInvoiceStatuses =  ( .fAllInvoiceStatuses.ok ) ? .fAllInvoiceStatuses.data : RecArray.Create({})
		
		.fAllAstInvoiceStatuses = $KPOFIN.Utils.getAllAstInvoiceStatuses( prgCtx )
		.fAllAstInvoiceStatuses =  ( .fAllAstInvoiceStatuses.ok ) ? .fAllAstInvoiceStatuses.data : RecArray.Create({}) 
		
		.fLogicalParents = { 
			assoc{'id': 'Accountant', 'name': 'Accountant'},
			assoc{'id': 'User', 'name': 'User'},
			assoc{'id': 'For posting', 'name': 'For posting'},
			assoc{'id': 'Registrator', 'name': 'Registrator'},
			assoc{'id': 'For Approval', 'name': 'For Approval'},
			assoc{'id': 'APM', 'name': 'APM'}
		}
		
		assoc SAPSystemData = $SAP.SapSystems.GetSapSystems( prgCtx )
	
		if SAPSystemData.ok
			list _keys = Assoc.Keys( SAPSystemData.sapsystems )
			integer i
			.fSAPSystemList = {}
			for( i = 1; i <= length( _keys ); i += 1 )
				.fSAPSystemList = { @.fSAPSystemList, SAPSystemData.sapsystems.( _keys[ i ] ) }
			end
		else
			.fSAPSystemList = {}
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
		guiComponents.title.SetTitle1( "FINANCE settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOFIN' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "FINANCE settings" )//[KPOHR.PersonnelRegisterTitle]
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
	
	function recarray getExistEmailsTemplates()
		RecArray retVal = RecArray.Create({"Name", "Path"})
		
		String folder = .Module( 'KPOFIN' ).HTMLPrefix() + "emailTemplates"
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
