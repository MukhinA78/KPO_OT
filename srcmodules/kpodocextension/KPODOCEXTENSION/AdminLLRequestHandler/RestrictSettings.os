package KPODOCEXTENSION::AdminLLRequestHandler

public object RestrictSettings inherits KPODOCEXTENSION::AdminLLRequestHandler::AdminLLRequestHandler
	
	override boolean fEnabled = true
	public		Dynamic		fExistsClassifications
	public		dynamic		fSettings
	override dynamic fHTMLFile = 'RestrictAdministration.html'
	
	public assoc fResponse
	override function dynamic Execute(dynamic ctxIn, dynamic ctxOut, record request)
		
		object prgCtx = .PrgSession()
		
		dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		.fSettings = $Kpodocextension.RestrictUtils.getRestrictedSettings( prgCtx )
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "Restricted settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPODOCEXTENSION' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Restricted settings" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end