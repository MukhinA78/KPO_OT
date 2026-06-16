package PMEDOCSNOTIFICATIONS::AdminRequestHandlers::settings

public object nofifysettings inherits PMEDOCSNOTIFICATIONS::#'PMEDocsNotifications ADminRequestHandlers'#
	override	String	fHTMLFile = 'SETTINGS\nofifysettings.html'
	public		List	fExistsCategories
	public		Dynamic	fEmailTemplatesData;
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
										
		Object		prgCtx	 = .PrgSession()
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx );
		
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {};
		if( $ssemailsupport )
			String query = 	"SELECT ID, TemplateID, Name, Subject, Message  FROM SSEmailTemplates order by Name asc";			
			.fEmailTemplatesData = $SSCommon.Utils.execSQL(prgCtx, this, query);			
		end
		return undefined
	end
	
	override function SubclassExecuteComponents()		
		Object		pageManager = .GetPageManager();
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png";
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix();
		guiComponents.title.SetPictogram( icon );
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] );
		guiComponents.title.SetTitle1( [PMEDOCSNOTIFICATIONS_LABEL.AgentSettingsDescr] );
		guiComponents.title.SetUserNameDisplay( false );
		guiComponents.title.SetChickletClickable( false );		
		guiComponents.Search.SetIsEnabled( false );
		guiComponents.Menu.SetIsEnabled( true );				
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PMEDOCSNOTIFICATIONS' ).HTMLPrefix(), .fHTMLFile );
		pageManager.SetContentComponents( { guiComponents.livelink } );
		pageManager.SetTitleString( [PMEDOCSNOTIFICATIONS_LABEL.AgentSettingsDescr] );
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html";
	end
end
