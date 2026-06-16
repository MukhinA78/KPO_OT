package PAWDATTRIBUTES::AdminLLRequestHandler::procurementContractsProfileCatSettings

public object procurementContractsProfileCatSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	String		fHTMLFile = 'procurementContractsProfileCatSettings/settings.html'
	public		Dynamic		fExistsClassifications
	public		Dynamic		fExistsCategories
	public		Dynamic		fProcurementContractsProfileCatSettings
	public		Dynamic		fEmailTemplatesData
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		Dynamic		ProcurementContractsProfileCatSettings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( prgCtx )
		if( allClass.ok && Length( allClass.value ) > 0 )
			RecArray.DropRecord( allClass.value, 1 )
		end
		if( $ssemailsupport )
			String query = 	"select ID, TemplateID, Name, Subject, Message  from SSEmailTemplates order by Name asc"
			.fEmailTemplatesData = $SSCommon.Utils.execSQL(prgCtx, this, query).data;
		end
		.fProcurementContractsProfileCatSettings = ( ProcurementContractsProfileCatSettings && IsNotError( ProcurementContractsProfileCatSettings ) ) ? ProcurementContractsProfileCatSettings : undefined;
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {};
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {};
		return undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWDATTRIBUTES_HTML_LABEL.ProcurementContractsProfileCatSettingsDescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDATTRIBUTES_HTML_LABEL.ProcurementContractsProfileCatSettingsDescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
