package KPOINTEGRATIONS::AdminLLRequestHandler::DocProvider

public Object DocProviderSettings inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'DocProvider/settings.html'
	public		Dynamic	fData
	

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Dynamic		res
		.fData = Assoc.CreateAssoc()
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'DocProviderSettings' )
		
		if IsUndefined( res ) or IsError( res )
			//.fError = "Cannot read settings"
		end
		if IsDefined(res)
			.fData = res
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
		guiComponents.title.SetTitle1( "Document Provider Settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Document Provider Settings" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
