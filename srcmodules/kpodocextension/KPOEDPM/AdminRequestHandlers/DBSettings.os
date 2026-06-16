package KPOEDPM::AdminRequestHandlers

public Object DBSettings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler

	override	Boolean	fEnabled = True
	override	Dynamic	fHTMLFile = 'KPOEDPM\AdminPanel\DBSettings.html'

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx	= $sscommon.Utils.GetAdminPrgCtx()
		
		return Undefined

	end


	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPOEDPM_HTML_LABEL.DBSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPODOCEXTENSION' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOEDPM_HTML_LABEL.DBSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"

	end

end
