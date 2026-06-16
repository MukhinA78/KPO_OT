package PMEDOCATTACHMENTS::AdminRequestHandler::Request

public object settings inherits PMEDOCATTACHMENTS::AdminRequestHandler::AdminRequestHandler
	override	String	fHTMLFile = 'settings.html'
	public		Dynamic	fSettings
	public		Dynamic	fExistsClassifications
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 	=	.PrgSession()
		Dynamic		settings	=	$PMEDOCATTACHMENTS.Utils.getSettings( prgCtx )
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		.fSettings = settings
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PME_ATTACHMENTS_HTML_LABEL.AttachmentsModuleAdministration] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PMEDOCATTACHMENTS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PME_ATTACHMENTS_HTML_LABEL.AttachmentsModuleAdministration] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
