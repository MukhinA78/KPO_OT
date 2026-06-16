package PAWDNOTIFICATIONS::AdminRequestHandler::NOTIFICATIONSETTINGS

// Main agents configure page

public object notificationsettings inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	override	String	fHTMLFile = 'NOTIFICATIONSETTINGS/notificationSettings.html'
	public		Assoc	fAgentsData
	public		Dynamic	fEmailTemplatesData
	public		Dynamic	fCategoriesList
	public		Dynamic	fClassificationsList
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		
		.fCategoriesList = $PAWDNOTIFICATIONS.Utils.GetCategoriesList( prgCtx )
		
		if( $SSCOMMON )
			.fClassificationsList = $SSCOMMON.Utils.getClassificationsList( prgCtx )
		end
		if( $ssemailsupport )
			String query = 	"SELECT ID, TemplateID, Name, Subject, Message  FROM SSEmailTemplates order by Name asc"
			.fEmailTemplatesData = $SSCommon.Utils.execSQL(prgCtx, this, query)
		end
		.fAgentsData = $PAWDNOTIFICATIONS.Utils.getAllAgentsData( prgCtx )
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWD_NOTIFICATIONS.notificationSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDNOTIFICATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWD_NOTIFICATIONS.notificationSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
