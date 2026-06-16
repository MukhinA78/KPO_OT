package PAWDPERMTEMPLATES::AdminLLRequestHandler::permissionsDFSettings

public object permissionsDFSettings inherits PAWDPERMTEMPLATES::AdminLLRequestHandler::AdminLLRequestHandler
	Assoc		fPermConst;
	public		List fExistsClassifications
	public		List fExistsCategories
	public		Dynamic fSettings
	override	Dynamic	fHTMLFile = 'permissionsDFSettings/permissionsDFSettings.html'
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx );
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx );
		if( allClass.ok && Length( allClass.value ) > 0 )
			RecArray.DropRecord( allClass.value, 1 )
		end
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {};
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {};
		
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDPERMTEMPLATES', 'DFSettingsData');
		.fSettings = ( IsNotError( settings ) && settings )? settings:Undefined
		return undefined
	end
	override function SubclassExecuteComponents()		
		Object		pageManager = .GetPageManager();
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png";
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix();
		guiComponents.title.SetPictogram( icon );
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] );
		guiComponents.title.SetTitle1( [PAWDPERMTEMPLATES_HTML_LABEL.permissionsDFSettingsDescr] );
		guiComponents.title.SetUserNameDisplay( false );
		guiComponents.title.SetChickletClickable( false );		
		guiComponents.Search.SetIsEnabled( false );
		guiComponents.Menu.SetIsEnabled( true );				
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDPERMTEMPLATES' ).HTMLPrefix(), .fHTMLFile );
		pageManager.SetContentComponents( { guiComponents.livelink } );
		pageManager.SetTitleString( [PAWDPERMTEMPLATES_HTML_LABEL.permissionsDFSettingsDescr] );
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html";
	end
end
