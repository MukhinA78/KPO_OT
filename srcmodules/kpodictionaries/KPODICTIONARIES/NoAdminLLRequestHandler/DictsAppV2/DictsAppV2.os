package KPODICTIONARIES::NoAdminLLRequestHandler::DictsAppV2

public object DictsAppV2 inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'dictsAppV2\index.html'
	public		String	fCurrentLocale
	public		List	fLocalesList
	public		boolean	fIsAdmin
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object pageManager = .GetPageManager()
		Object guiComponents = .fGUIComponents
		String webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()
		
		guiComponents.LocationDisplay.SetIsEnabled(false)
		guiComponents.Title.SetIsEnabled(false)
		guiComponents.Title.SetIsEnabled(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)
		guiComponents.livelink.SetContentHTMLFile(.Module('KPODICTIONARIES').HTMLPrefix(), .fHTMLFile)
		pageManager.SetContentComponents({guiComponents.livelink})
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end