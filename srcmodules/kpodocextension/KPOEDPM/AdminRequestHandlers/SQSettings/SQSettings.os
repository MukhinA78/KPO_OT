package KPOEDPM::AdminRequestHandlers::SQSettings

public Object SQSettings inherits KPOEDPM::AdminRequestHandlers::KPOEDPMAdminRequestHandler

	override	Dynamic	fHTMLFile = 'KPOEDPM/AdminPanel/SQSettings.html'
	public		Dynamic	fClassification
	public		Dynamic	fSettings
	override	Boolean	fEnabled = TRUE


	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )

		Dynamic		settings = CAPI.IniGet( .fPrgCtx.fDbConnect.fLogin, 'KPOEDPM', 'SQSettings' )
		Assoc		ret
		Object		prgCtx = .PrgSession()
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		
		.fClassification = ( allClass.ok ) ? allClass.value : {}
		
		if IsUndefined( settings ) or IsError( settings )
			
			ret = Assoc{ 'classifications': {} }
		else
			
			ret = settings
		end
		
		.fSettings = ret
		
		return Undefined

	end


	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPOEDPM_HTML_LABEL.SQSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPODOCEXTENSION' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOEDPM_HTML_LABEL.SQSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"

	end

end
