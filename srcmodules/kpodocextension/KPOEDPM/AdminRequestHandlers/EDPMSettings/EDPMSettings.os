package KPOEDPM::AdminRequestHandlers::EDPMSettings

public Object EDPMSettings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler

	override	Dynamic	fHTMLFile = 'KPOEDPM/AdminPanel/EDPMSettings.html'
	override	Boolean	fEnabled = TRUE
				Dynamic	fSettings


	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		result = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'DPGSettings' )

		if isNotError(result)
			.fSettings = result
			return Undefined
		else
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": Error.ErrorToString( result ) } ) )
		end

	end
	
	


	/*override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPOEDPM_HTML_LABEL.EDPMSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPODOCEXTENSION' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOEDPM_HTML_LABEL.EDPMSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"

	end*/

end
