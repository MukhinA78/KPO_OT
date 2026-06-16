package KPOEDPM::AdminRequestHandlers::SQSettings

public Object Settings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler

	override	dynamic	fHTMLFile = 'KPOEDPM/AdminPanel/settings.html'
	public		dynamic		fExistsCategories
	public		dynamic		fExistsDictionaries
	public		dynamic		fExistsClassifications
	override	Boolean		fEnabled = true
	public		integer		fDocumentTemplateVolumeID
	public		dynamic		fContractors
	
	override function dynamic Execute(
		dynamic		ctxIn,
		dynamic		ctxOut,
		Record		request )

		Object		prgCtx = .PrgSession()
		
		assoc dtVdata = $Doctemplates.Util.GetDocumentTemplateVolID( prgCtx )
		.fDocumentTemplateVolumeID = ( dtVdata.ok ) ? dtVdata.docTemplateVolID : -1
		dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		
		String actualLocale = $KPODICTIONARIES.Utils.GetUserLocale( prgCtx )
		dynamic		allDictionaries = $KPODICTIONARIES.Utils.GetDictionarys( prgCtx )
		if( allDictionaries.ok )
			RecArray.InsertRecordAt( allDictionaries.value, { undefined, "...", undefined, undefined, "..." }, 1 )
		end
		.fExistsDictionaries =  ( allDictionaries.ok ) ? allDictionaries.value : RecArray.Create( {} )
		if( allDictionaries.ok )
			RecArray.RenameField( .fExistsDictionaries, "DisplayName_" + actualLocale, "Name" ) 
		end
		
		dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		
		string sqlStr = "SELECT Attr_RecordID id, Attr_Description name FROM [KPO_EDPM_SupplierNames]"
		assoc res = $sscommon.utils.execSQL( prgCtx, this, sqlStr, false )
		
		if( res.ok )
			.fContractors = res.data
		else
			.fContractors = {}
		end
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPOEDPM_HTML_LABEL.SQSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPODOCEXTENSION' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOEDPM_HTML_LABEL.SQSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"

	end

end
