package KPODICTIONARIES::AdminRequestHandler::DictSetup

public object DictionaryGlobalFuncSetup inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	public		String	fCurrentLocale
	public		Dynamic	fDictionariesList
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'settings\dictionaryGlobalFuncSetup.html'
	public		List	fLocalesList
	public		Dynamic	fSavedGlobalFuncsStructure
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		List		locales
		Assoc		installed
		String		actualLocale = '_en_US'
		Dynamic 	item
		
		installed = $Kernel.LangPkgUtils.GetInstalledLanguages()
		for item in installed.installedLanguages
			
			locales = List.SetAdd(locales, item.langCode)
		end
		
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		
		.fCurrentLocale = actualLocale
		.fLocalesList = locales
		.fDictionariesList = Web.ToJSON($KPODICTIONARIES.Utils.GetDictionarys(prgCtx))
		.fSavedGlobalFuncsStructure = $KPODICTIONARIES.Utils.GetSavedGlobalFuncsStructure(prgCtx)
		return Undefined
	end
end
