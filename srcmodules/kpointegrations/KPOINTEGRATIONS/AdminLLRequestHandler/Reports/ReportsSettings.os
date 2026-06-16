package KPOINTEGRATIONS::AdminLLRequestHandler::Reports

public object ReportsSettings inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'Reports/AdditionalSettings/index.html'
	public		Dynamic	fResponse
	public		Dynamic	fData

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		Object		prgCtx	 = .PrgSession()
		.fData = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'AdditionalReportsParameters' )
		if( isError( .fData ) || isUndefined( .fData ) )
			.fData = {}
		end
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "Reports additional parameters" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Reports additional parameters" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
