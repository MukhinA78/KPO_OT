package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object DictionarySetup inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	public		String	fCurrentLocale
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'settings\DictionarySetup.html'
	public		List	fLocalesList
	public		boolean	fIsAdmin
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		Object		prgCtx	 = .fPrgCtx
		List		locales
		Assoc		installed
		Dynamic		actualLocale = '_en_US'
		
		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		Dynamic item
		for item in installed.installedLanguages
			
			if (item.isEnabled)
				
				locales = List.SetAdd(locales, item.langCode)
			end
		end
		
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		.fCurrentLocale = actualLocale
		.fLocalesList = locales
		.fIsAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()
		guiComponents.title.SetPictogram(icon)
		guiComponents.title.SetPictogramAlt([WebDoc_HTMLLabel.SelectIcon])
		guiComponents.title.SetTitle1([KPODICTIONARIES.DictionarySetup])
		guiComponents.title.SetUserNameDisplay(false)
		guiComponents.title.SetChickletClickable(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)
		guiComponents.livelink.SetContentHTMLFile(.Module('KPODICTIONARIES').HTMLPrefix(), .fHTMLFile)
		pageManager.SetContentComponents({ guiComponents.livelink })
		pageManager.SetTitleString([KPODICTIONARIES.DictionarySetup])
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end