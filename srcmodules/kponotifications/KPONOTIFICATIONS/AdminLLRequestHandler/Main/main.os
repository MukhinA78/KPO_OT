package KPONOTIFICATIONS::AdminLLRequestHandler::Main

public object main inherits KPONOTIFICATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'Main/index.html'
	public		String	fResourceID
	public		String	fOTDSWebService
	public		String	fUserName
	public		dynamic fExistsWFMaps
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		object	prgCtx = request.prgCtx
		Object dbConnect = prgCtx.fDbConnect
		CAPILOGIN login = dbConnect.fLogin
		Dynamic otdsConnectionInfo = CAPI.IniGet( login, 'OTDSIntegration', 'Settings', assoc{ 'webService':'', 'resourceID':'' } )
		
		.fResourceID = otdsConnectionInfo.resourceID
		.fOTDSWebService = otdsConnectionInfo.webService
		.fUserName = prgCtx.fUSession.fUserName
		.fExistsWFMaps = $KPONOTIFICATIONS.Utils.getAllWFMaps( prgCtx )
		
		if( $OTDSIntegration.IsEnabled( prgCtx ) )
			//$OTDSIntegration.ClientUtils.RequestTicketForUser(  Object prgCtx, String impersonatedUser, String resourceID, String oldTicket = Undefined )
		end
		
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPONOTIFICATIONS_XLATE.MainSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPONOTIFICATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPONOTIFICATIONS_XLATE.MainSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
