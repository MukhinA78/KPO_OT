package KPODICTIONARIES::AdminRequestHandler::MultiDictRegionsSettings

public object MultiDictRegionsSettings inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'settings\multiDictRegionsSettings.html'
	public		Dynamic	fDictionariesData
	public		Dynamic	fActualLolcale
	public		Dynamic	fExistsCategories
	public		Dynamic	fSettings
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		Object	prgCtx	 = .PrgSession()
		Dynamic	dData = $KPODICTIONARIES.Utils.GetDictionarys(prgCtx)
		
		String	actualLolcale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		Dynamic	settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PMEDOCSDICTIONARYS', 'MultiDictRegionsSettings')
		.fActualLolcale = actualLolcale
		.fSettings = settings
		if (dData.ok)
			
			.fDictionariesData = dData.value
		end
		
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList(prgCtx)
		.fExistsCategories = (allCategories.ok) ? allCategories.value : {}
		
		return undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object	pageManager = .GetPageManager()
		Object	guiComponents = .fGUIComponents
		Dynamic	icon = .Img() + "style/images/admin_icon32.png"
		String	webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()
		guiComponents.title.SetPictogram(icon)
		guiComponents.title.SetPictogramAlt([WebDoc_HTMLLabel.SelectIcon])
		guiComponents.title.SetTitle1([KPODICTIONARIES.AdditionalMultiDictRegionsSettings])
		guiComponents.title.SetUserNameDisplay(false)
		guiComponents.title.SetChickletClickable(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)
		guiComponents.livelink.SetContentHTMLFile(.Module('KPODICTIONARIES').HTMLPrefix(), .fHTMLFile)
		pageManager.SetContentComponents({guiComponents.livelink})
		pageManager.SetTitleString([KPODICTIONARIES.AdditionalMultiDictRegionsSettings])
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end