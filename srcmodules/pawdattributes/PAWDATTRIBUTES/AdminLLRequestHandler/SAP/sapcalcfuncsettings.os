package PAWDATTRIBUTES::AdminLLRequestHandler::SAP

public object sapcalcfuncsettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
				Dynamic	settings
				Dynamic SAPSystemList
	override	Dynamic	fHTMLFile = 'sapcalcfuncsettings\sapcalcfuncsettings.html'
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		Assoc		retval
		
		.settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDSAPFUNCSETTINGS' )
		
		if IsError( .settings )
			
			.fError = 'Can not get settings'
			return Undefined
		end	
		
		if( !$SAP )
			.fError = 'SAP module not installed'
			return Undefined
		end
		
		retval = $SAP.SapSystems.GetSapSystems( prgCtx )
		
		if retval.OK
			.SAPSystemList = retval.sapsystems
		else
			.fError = 'Can not get sap systems list'
		end
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( 'SAP calculate values function settings' )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( 'SAP calculate values function settings' )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
