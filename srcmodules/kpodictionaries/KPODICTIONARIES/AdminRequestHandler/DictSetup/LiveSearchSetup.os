package KPODICTIONARIES::AdminRequestHandler::DictSetup

public object LiveSearchSetup inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler

	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'settings\liveSearchSetup.html'
	public		Dynamic	fDictionariesData
	public		Dynamic	fCurrentLocale
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		Object	prgCtx	 = .PrgSession()
		Dynamic	dData = $KPODICTIONARIES.Utils.GetDictionarys(prgCtx)
		
		String		CurrentLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		.fCurrentLocale = CurrentLocale
		if (dData.ok)
			
			.fDictionariesData = dData.value;
		end 
		return undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object	pageManager = .GetPageManager()
		Object	guiComponents = .fGUIComponents
		Dynamic	icon = .Img() + "style/images/admin_icon32.png"
		String	webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()
		
		guiComponents.title.SetPictogram(icon)
		guiComponents.title.SetPictogramAlt([WebDoc_HTMLLabel.SelectIcon])
		guiComponents.title.SetTitle1([KPODICTIONARIES.MapDictionariesFieldForLiveSearchSetup])
		guiComponents.title.SetUserNameDisplay(false)
		guiComponents.title.SetChickletClickable(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)
		guiComponents.livelink.SetContentHTMLFile(.Module('KPODICTIONARIES').HTMLPrefix(), .fHTMLFile)
		pageManager.SetContentComponents({guiComponents.livelink})
		pageManager.SetTitleString([KPODICTIONARIES.MapDictionariesFieldForLiveSearchSetup])
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end