package KPODICTIONARIES::AdminRequestHandler::DictSetup

public object IntegrationSettings inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = true
	override	String	fHTMLFile = 'settings\integration\index.html'
	public		Dynamic	fResponse
	public		Dynamic	fExistsClassifications

	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request)
		
		Dynamic		res
		.fResponse = Assoc.CreateAssoc()
		.fResponse.data = Assoc.CreateAssoc()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		res = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'KPODICTIONARIES', 'IntegrationSettings')
		
		if IsDefined(res)
			.fResponse.data = res
		end
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()
		guiComponents.title.SetPictogram(icon)
		guiComponents.title.SetPictogramAlt([WebDoc_HTMLLabel.SelectIcon])
		guiComponents.title.SetTitle1([KPOINTEGRATIONS.EDSSettings])
		guiComponents.title.SetUserNameDisplay(false)
		guiComponents.title.SetChickletClickable(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)
		guiComponents.livelink.SetContentHTMLFile(.Module('KPODICTIONARIES').HTMLPrefix(), .fHTMLFile)
		pageManager.SetContentComponents({guiComponents.livelink})
		pageManager.SetTitleString([KPOINTEGRATIONS.EDSSettings])
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
