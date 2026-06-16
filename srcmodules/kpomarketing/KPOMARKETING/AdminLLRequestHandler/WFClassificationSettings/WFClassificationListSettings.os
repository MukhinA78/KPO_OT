package KPOMARKETING::AdminLLRequestHandler::WFClassificationSettings

public Object WFClassificationListSettings inherits KPOMARKETING::AdminLLRequestHandler::KPOMarketingAdminRequestHandler
	
	override	Dynamic	fHTMLFile = 'WFClassification/settings.html'
	public		Dynamic	fClassification
	public		Dynamic	fSettings
	
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Dynamic settings = CAPI.IniGet( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', 'WFClassificationList' )
		Assoc   ret
		Object  prgCtx = .PrgSession()
		Dynamic allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		
		.fClassification = ( allClass.ok ) ? allClass.value : {}
		
		if IsUndefined( settings ) or IsError( settings )
			
			ret = Assoc{ 'classifications':{} }
		else
			
			ret = Str.StringToValue( settings )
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
		guiComponents.title.SetTitle1( [KPOMARKETING.WFClassificationSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOMARKETING' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOMARKETING.WFClassificationSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end