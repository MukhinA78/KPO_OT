package PAWDNOTIFICATIONS::AdminRequestHandler::NOTIFICATIONSETTINGS

public object constantssettings inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	override	String	fHTMLFile = 'NOTIFICATIONSETTINGS/constantsettings.html'
	public		Dynamic	fClassifications
	public		Dynamic	fCategoriesList
	public		Assoc	fSettings
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		
		.fCategoriesList = $PAWDNOTIFICATIONS.Utils.GetCategoriesList( prgCtx )
		if( .fCategoriesList.ok )
			.fCategoriesList = .fCategoriesList.value
		end
		
		if( $SSCOMMON )
			.fClassifications = $SSCOMMON.Utils.getClassificationsList( prgCtx )
			if( .fClassifications.ok )
				.fClassifications = .fClassifications.value
			end
		end
		.fSettings = $PAWDNOTIFICATIONS.Utils.getSettings( prgCtx )
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWD_NOTIFICATIONS.constantssettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDNOTIFICATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWD_NOTIFICATIONS.constantssettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
