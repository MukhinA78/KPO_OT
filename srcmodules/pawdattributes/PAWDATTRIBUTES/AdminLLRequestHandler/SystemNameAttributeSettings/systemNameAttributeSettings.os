package PAWDATTRIBUTES::AdminLLRequestHandler::SystemNameAttributeSettings

public object systemNameAttributeSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	String	fHTMLFile = 'SystemNameAttributeSettings/systemNameAttributeSettings.html'
	public		Dynamic		fExistsClassifications;
	public		Dynamic		fPermDocNumberingSettings;
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		Dynamic		PermDocNumberingSettings = $PAWDATTRIBUTES.Utils.getSystemNameAttributeSettings( prgCtx )
		if( allClass.ok && Length( allClass.value ) > 0 )
			RecArray.DropRecord( allClass.value, 1 )
		end
		.fPermDocNumberingSettings = ( PermDocNumberingSettings && IsNotError( PermDocNumberingSettings ) ) ? PermDocNumberingSettings : undefined
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {};
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png";
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWDATTRIBUTES_HTML_LABEL.SystemNameAttributeSettingsDescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDATTRIBUTES_HTML_LABEL.SystemNameAttributeSettingsDescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
