package KPOINTEGRATIONS::AdminLLRequestHandler::JOC

public object JOCMultiReportSetup inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'jocreports/JOCMultiReportSetup.html'
				String	fData
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx		 = .PrgSession()
		Dynamic inputParams = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'JOCMultiReport', Undefined)
		if IsUndefined(inputParams)
			.fData = ""
		else
			.fData = Str.String(inputParams)
		end
		return undefined
	end
	override function SubclassExecuteComponents()		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPOINTEGRATIONS.JOCMultiReportSetup] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOINTEGRATIONS.JOCMultiReportSetup] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
